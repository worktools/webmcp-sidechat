import {
  inspect,
  empty,
  pretty,
  errorText,
  execute,
  parseInput,
  type Tool,
  type Page,
} from "./webmcp";
import { DocumentCache } from "./documents";
import {
  loadChat,
  loadPage,
  listChats,
  pageSize,
  recentLimit,
  saveChat,
  removeChat,
  renameChat,
  blank,
  restore,
  type Chat,
  type ChatInfo,
} from "./history";
import { session, limit } from "./context";
import { run, type Progress, type Provider, type Line } from "./agent";
import {
  providerLabel as getProviderLabel,
  resolveModel,
  normalizeBaseUrl,
  customDestination,
  type CustomModel,
} from "./models";
import { parseMarkdown, type BlockNode } from "./markdown";
import {
  getMessages,
  resolveLocale,
  sanitizeLocalePref,
  setCurrentLocale,
  type Locale,
  type LocalePref,
  type Messages,
} from "./i18n";

export type Config = Record<Provider, string> & {
  provider: Provider;
  customModel: CustomModel;
};

export type Permission = "ask" | "auto" | "off";

export type ApprovalState = {
  toolName: string;
  argsPretty: string;
};

export type DebugToolState = {
  input: string;
  output: string;
  waiting: boolean;
};

export type CachedDocView = {
  id: string;
  source: string;
  text: string;
  lengthLabel: string;
  offset: number;
  pageSize: number;
  slice: string;
  rangeLabel: string;
  hasPrev: boolean;
  hasNext: boolean;
};

export type TranscriptEntry = {
  key: string;
  role: Line["role"];
  content: string;
  streaming: boolean;
  blocks: BlockNode[];
};

export type HistoryRowView = {
  id: string;
  title: string;
  provider: Provider;
  providerLabel: string;
  updatedLabel: string;
  active: boolean;
};

export type AppSnapshot = {
  ready: boolean;
  locale: Locale;
  localePref: LocalePref;
  t: Messages;
  storageError: string;
  debug: boolean;
  busy: boolean;
  manual: boolean;
  connected: boolean;
  statusText: string;
  pageHost: string;
  pageApi: string;
  pageError: string;
  stamp: string;
  tools: {
    key: string;
    name: string;
    description: string;
    schemaPretty: string;
    input: string;
    output: string;
    waiting: boolean;
  }[];
  logs: string[];
  provider: Provider;
  providerLabel: string;
  providerShortLabel: string;
  modelName: string;
  hasKey: boolean;
  destinationChanged: boolean;
  title: string;
  linesCount: number;
  start: number;
  total: number;
  visibleCount: number;
  past: boolean;
  away: boolean;
  pageSize: number;
  transcript: TranscriptEntry[];
  hasAnswer: boolean;
  progressStatus: string;
  stats: Progress["stats"] | null;
  limit: number;
  approval: ApprovalState | null;
  draft: string;
  permission: Permission;
  showHint: boolean;
  // Dialogs
  settingsOpen: boolean;
  settingsClosing: boolean;
  settingsProvider: Provider;
  settingsBaseUrl: string;
  settingsModel: string;
  settingsToken: string;
  settingsBuiltInName: string;
  settingsBuiltInId: string;
  settingsBuiltInEndpoint: string;
  settingsError: string;
  historyOpen: boolean;
  historyClosing: boolean;
  historyQuery: string;
  historyCount: number;
  historyEditingId: string;
  historyEditDraft: string;
  historyDeletingId: string;
  historyFailed: boolean;
  historyRows: HistoryRowView[];
  historyTotalMatches: number;
  cacheOpen: boolean;
  cacheClosing: boolean;
  cachedDocs: CachedDocView[];
};

const initialConfig: Config = {
  provider: "official",
  official: "",
  custom: "",
  customModel: { baseUrl: "", model: "" },
};

function sanitizeProvider(value: unknown): Provider {
  return value === "custom" ? "custom" : "official";
}

function buildTemplate(schema: any): unknown {
  if (!schema || typeof schema !== "object") return {};
  if (schema.default !== undefined) return schema.default;
  if (Array.isArray(schema.enum) && schema.enum.length) return schema.enum[0];
  if (schema.type === "object" || schema.properties) {
    return Object.fromEntries(
      Object.entries(schema.properties ?? {})
        .filter(([k]) => !schema.required || schema.required.includes(k))
        .map(([k, v]) => [k, buildTemplate(v)]),
    );
  }
  return (
    (
      { number: 0, integer: 0, boolean: false, array: [] } as Record<
        string,
        unknown
      >
    )[schema.type] ?? ""
  );
}

function newChatFor(config: Config): Chat {
  return blank(
    config.provider,
    config.provider === "custom"
      ? customDestination(config.customModel)
      : undefined,
  );
}

function formatUpdated(ts: number, locale: Locale): string {
  return new Date(ts).toLocaleString(locale === "zh" ? "zh-CN" : "en-US", {
    month: "numeric",
    day: "numeric",
    hour: "2-digit",
    minute: "2-digit",
    hour12: false,
  });
}

class SidechatController {
  private listener: ((snap: AppSnapshot) => void) | null = null;
  private localePref: LocalePref = "auto";
  private locale: Locale = resolveLocale("auto");
  private protocol = session();
  private current: ChatInfo = blank(initialConfig.provider);
  private ready = false;
  private storageError = "";
  private previousLines: Line[] | undefined = undefined;
  private pageTask = false;
  private rebuildAfterReply = false;
  private switching = 0;
  private documents = new DocumentCache();
  private docOffsets = new Map<string, number>();
  private progress: Progress | undefined = undefined;
  private config: Config = { ...initialConfig, customModel: { ...initialConfig.customModel } };
  private page: Page = { ...empty };
  private scope = "-1-";
  private debug = false;
  private lines: Line[] = [];
  private offset = 0;
  private past: { start: number; entries: Line[] } | undefined = undefined;
  private readingFrom: number | undefined = undefined;
  private follow = true;
  private pageSequence = 0;
  private draft = "";
  private recall: {
    entries: string[];
    before: number;
    loading: boolean;
    index: number;
    original: string;
  } | null = null;
  private busy = false;
  private manual = false;
  private approval: { tool: Tool; args: object; resolve: (ok: boolean) => void } | undefined =
    undefined;
  private permission: Permission = "auto";
  private showHint = false;
  private hintTimer: ReturnType<typeof setTimeout> | null = null;
  private logs: string[] = [];
  private stamp = "";
  private abortController: AbortController | null = null;
  private refreshSequence = 0;
  private toolStates = new Map<string, DebugToolState>();
  // Settings modal state
  private settingsOpen = false;
  private settingsClosing = false;
  private settingsCloseTimer: ReturnType<typeof setTimeout> | null = null;
  private settingsDraft: Config = { ...initialConfig, customModel: { ...initialConfig.customModel } };
  private settingsError = "";
  // History modal state
  private historyOpen = false;
  private historyClosing = false;
  private historyCloseTimer: ReturnType<typeof setTimeout> | null = null;
  private historyList: ChatInfo[] = [];
  private historyQuery = "";
  private historyCount = 30;
  private historyEditingId = "";
  private historyEditDraft = "";
  private historyDeletingId = "";
  private historyFailed = false;
  // Cache modal state
  private cacheOpen = false;
  private cacheClosing = false;
  private cacheCloseTimer: ReturnType<typeof setTimeout> | null = null;
  // Markdown cache per message
  private markdownCache = new Map<string, { text: string; streaming: boolean; blocks: BlockNode[] }>();
  // DOM scroll management
  private resizeObserver: ResizeObserver | null = null;
  private scrollBoxEl: HTMLElement | null = null;
  private initialized = false;

  private get t(): Messages {
    return getMessages(this.locale);
  }

  private applyLocale(pref: LocalePref) {
    this.localePref = pref;
    this.locale = resolveLocale(pref);
    setCurrentLocale(this.locale);
  }

  toggleLocale = () => {
    const next: Locale = this.locale === "zh" ? "en" : "zh";
    this.setLocalePref(next);
  };

  setLocalePref = (pref: string) => {
    const clean = sanitizeLocalePref(pref);
    this.applyLocale(clean);
    void chrome.storage.local.set({ locale: clean }).catch(() => {});
    if (this.page.error || !this.page.api) {
      void this.refresh();
    }
    this.emit();
  };

  subscribe(fn: (snap: AppSnapshot) => void) {
    setCurrentLocale(this.locale);
    this.listener = fn;
    fn(this.snapshot());
    if (!this.initialized) {
      this.initialized = true;
      void this.init();
    }
  }

  private emit() {
    if (this.listener) {
      this.listener(this.snapshot());
    }
    this.scheduleScrollSync();
  }

  private scheduleScrollSync() {
    queueMicrotask(() => {
      const box = document.querySelector("main.transcript") as HTMLElement | null;
      const content = box?.querySelector(".transcriptContent") as HTMLElement | null;
      if (box !== this.scrollBoxEl) {
        this.resizeObserver?.disconnect();
        this.resizeObserver = null;
        this.scrollBoxEl = box;
        if (box && content) {
          this.resizeObserver = new ResizeObserver(() => {
            if (!this.past && this.follow && this.scrollBoxEl) {
              this.scrollBoxEl.scrollTop = this.scrollBoxEl.scrollHeight;
            }
          });
          this.resizeObserver.observe(box);
          this.resizeObserver.observe(content);
        }
      }
      if (!box) return;
      if (!this.past && this.follow) {
        box.scrollTop = box.scrollHeight;
      }
    });
  }

  private async init() {
    try {
      const stored = await chrome.storage.local.get({
        ...initialConfig,
        toolPermission: "auto",
        locale: "auto",
      });
      this.applyLocale(sanitizeLocalePref(stored.locale));
      const provider = sanitizeProvider(stored.provider);
      const rawCustom =
        stored.customModel && typeof stored.customModel === "object"
          ? (stored.customModel as { baseUrl?: unknown; model?: unknown })
          : {};
      const customModel: CustomModel = {
        baseUrl: typeof rawCustom.baseUrl === "string" ? rawCustom.baseUrl : "",
        model: typeof rawCustom.model === "string" ? rawCustom.model : "",
      };
      const c: Config = {
        provider,
        official: typeof stored.official === "string" ? stored.official : "",
        custom: typeof stored.custom === "string" ? stored.custom : "",
        customModel,
      };
      if (
        stored.toolPermission === "auto" ||
        stored.toolPermission === "ask" ||
        stored.toolPermission === "off"
      ) {
        this.permission = stored.toolPermission;
      }
      this.triggerAutoHint();
      this.config = c;
      const chat = await loadChat().catch(() => {
        this.storageError = this.t.errLoadHistory;
        return undefined;
      });
      if (chat) {
        chat.provider = sanitizeProvider(chat.provider);
      }
      this.activate(chat ?? newChatFor(c));
      this.ready = true;
      this.emit();
    } catch {
      this.storageError = this.t.errInitFailed;
      this.emit();
    }

    const onTabChange = () => {
      void this.refresh();
    };
    onTabChange();
    setInterval(onTabChange, 2500);
    setInterval(() => {
      this.documents.entries();
      if (this.cacheOpen) this.emit();
    }, 60000);
    chrome.tabs.onActivated.addListener(onTabChange);
    chrome.tabs.onUpdated.addListener(onTabChange);
    window.addEventListener("keydown", (e) => {
      if (e.key !== "Escape" || e.isComposing || e.keyCode === 229) return;
      if (this.cacheOpen && !this.cacheClosing) {
        this.closeCache();
      } else if (this.historyOpen && !this.historyClosing) {
        this.closeHistory();
      } else if (this.settingsOpen && !this.settingsClosing) {
        this.closeSettings();
      }
    });
  }

  private triggerAutoHint() {
    if (this.hintTimer) {
      clearTimeout(this.hintTimer);
      this.hintTimer = null;
    }
    if (this.permission !== "auto") {
      this.showHint = false;
      return;
    }
    this.showHint = true;
    this.hintTimer = setTimeout(() => {
      this.showHint = false;
      this.hintTimer = null;
      this.emit();
    }, 3200);
  }

  private currentTitle(): string {
    return (
      this.current.title ||
      this.lines
        .find((l) => l.role === "user")
        ?.content.trim()
        .slice(0, 40) ||
      ""
    );
  }

  private persistChat() {
    if (!this.ready) return;
    const changed = this.previousLines !== this.lines;
    const snapshotLines = this.lines;
    this.previousLines = snapshotLines;
    const title = this.currentTitle();
    const info: ChatInfo = {
      ...this.current,
      title,
      updated: Date.now(),
    };
    saveChat(info, snapshotLines, this.draft, this.offset, changed)
      .then(() => {
        if (this.storageError) {
          this.storageError = "";
          this.emit();
        }
        if (
          changed &&
          snapshotLines.length >= 2 * recentLimit &&
          this.previousLines === snapshotLines
        ) {
          const tail = snapshotLines.slice(-recentLimit);
          this.previousLines = tail;
          this.offset = this.offset + snapshotLines.length - tail.length;
          this.lines = tail;
          this.current = { ...this.current, title };
          this.emit();
        }
      })
      .catch(() => {
        this.storageError = this.t.errSaveLocal;
        this.emit();
      });
  }

  private setLines(updater: (old: Line[]) => Line[]) {
    this.lines = updater(this.lines);
    this.persistChat();
    this.emit();
  }

  private stopTask() {
    this.abortController?.abort();
    this.abortController = null;
    this.busy = false;
    this.approval = undefined;
  }

  clearDocuments = () => {
    this.documents.clear();
    this.docOffsets.clear();
    this.emit();
  };

  private activate(chat: Chat) {
    this.stopTask();
    this.documents.clear();
    this.docOffsets.clear();
    if (this.cacheOpen) this.closeCache();
    const provider = sanitizeProvider(chat.provider);
    this.follow = true;
    this.pageSequence++;
    this.past = undefined;
    this.readingFrom = undefined;
    this.offset = chat.offset;
    this.protocol = restore(chat.lines);
    this.previousLines = chat.lines;
    this.current = {
      id: chat.id,
      provider,
      updated: chat.updated,
      title: chat.title,
      destination: chat.destination,
    };
    this.config = { ...this.config, provider };
    this.progress = undefined;
    this.lines = chat.lines;
    this.recall = null;
    this.draft = chat.draft;
    if (this.historyOpen) this.closeHistory();
    this.debug = false;
    this.persistChat();
    this.emit();
  }

  refresh = async () => {
    const id = ++this.refreshSequence;
    const next = await inspect().catch((e) => ({
      ...empty,
      host: this.t.hostDetectFailed,
      error: errorText(e),
    }));
    if (id !== this.refreshSequence) return;
    this.stamp = new Date().toLocaleTimeString(
      this.locale === "zh" ? "zh-CN" : "en-US",
      { hour12: false },
    );
    const nextScope = next.tab + "-" + next.doc;
    const scopeChanged = nextScope !== this.scope;
    this.page = next;
    this.scope = nextScope;
    if (scopeChanged) {
      this.documents.clear();
      this.docOffsets.clear();
      if (this.abortController && this.pageTask) {
        this.stopTask();
        this.progress = undefined;
        this.lines = [
          ...this.lines,
          { role: "notice", content: this.t.errPageChangedStop },
        ];
        this.persistChat();
      }
      if (!this.abortController) {
        this.protocol = restore(this.lines);
      } else {
        this.rebuildAfterReply = true;
      }
      this.logs = [];
    }
    this.emit();
  };

  private getToolKey(t: Tool): string {
    return this.scope + pretty(t);
  }

  private ensureToolState(t: Tool): DebugToolState {
    const key = this.getToolKey(t);
    let state = this.toolStates.get(key);
    if (!state) {
      state = {
        input: pretty(buildTemplate(t.inputSchema) || {}),
        output: "",
        waiting: false,
      };
      this.toolStates.set(key, state);
    }
    return state;
  }

  setToolInput = (toolKey: string, value: string) => {
    const state = this.toolStates.get(toolKey);
    if (state) {
      state.input = value;
      this.emit();
    }
  };

  runDebugTool = async (toolKey: string) => {
    const tool = this.page.tools.find((t) => this.getToolKey(t) === toolKey);
    if (!tool || this.busy || this.manual) return;
    const state = this.ensureToolState(tool);
    if (state.waiting) return;
    state.waiting = true;
    this.manual = true;
    this.emit();
    try {
      const data = await this.callTool(tool, parseInput(state.input));
      try {
        state.output = pretty(JSON.parse(data));
      } catch {
        state.output = data || this.t.emptyResult;
      }
    } catch (e) {
      state.output = errorText(e);
    } finally {
      state.waiting = false;
      this.manual = false;
      this.emit();
    }
  };

  clearLogs = () => {
    this.logs = [];
    this.emit();
  };

  private async callTool(t: Tool, args: object): Promise<string> {
    const start = performance.now();
    const callScope = this.scope;
    const log = (status: string, result: string) => {
      if (this.scope !== callScope) return;
      this.logs = [
        `${t.name} · ${status} · ${Math.round(performance.now() - start)} ms\n${pretty(args)}\n${result}`.slice(
          0,
          16000,
        ),
        ...this.logs,
      ].slice(0, 20);
      this.emit();
    };
    try {
      const result = await execute(this.page, t, args);
      log(this.t.debugLogDone, result);
      return result;
    } catch (e) {
      log(this.t.debugLogFailed, errorText(e));
      throw e;
    }
  }

  setDebug = (val: boolean) => {
    this.debug = val;
    this.emit();
  };

  setDraft = (val: string) => {
    this.recall = null;
    this.draft = val;
    this.persistChat();
    this.emit();
  };

  resetRecall = () => {
    this.recall = null;
  };

  handleComposerKeyDown = async (e: KeyboardEvent) => {
    if (
      e.key === "Enter" &&
      !e.shiftKey &&
      !e.altKey &&
      !e.isComposing &&
      e.keyCode !== 229
    ) {
      e.preventDefault();
      await this.send(this.draft);
      return;
    }
    if (
      e.isComposing ||
      e.keyCode === 229 ||
      e.altKey ||
      e.metaKey ||
      e.ctrlKey ||
      e.shiftKey
    ) {
      return;
    }
    const el = e.currentTarget as HTMLTextAreaElement | null;
    if (!el) return;
    const up = e.key === "ArrowUp";
    if ((!up && e.key !== "ArrowDown") || el.selectionStart !== el.selectionEnd) {
      return;
    }
    if (!this.recall) {
      if (!up || el.selectionStart !== 0) return;
      const entries = this.lines
        .filter((l) => l.role === "user")
        .map((l) => l.content)
        .reverse();
      if (!entries.length && !this.offset) return;
      this.recall = {
        entries,
        index: -1,
        original: this.draft,
        before: this.offset,
        loading: false,
      };
    }
    const h = this.recall;
    if (el.selectionStart !== 0 && el.selectionStart !== el.value.length) return;
    e.preventDefault();
    if (h.loading) return;
    if (up && h.index + 1 >= h.entries.length && h.before) {
      h.loading = true;
      try {
        while (h.before && h.index + 1 >= h.entries.length) {
          const from = Math.max(0, h.before - recentLimit);
          const older = await loadPage(this.current.id, from, h.before);
          if (this.recall !== h) return;
          h.entries.push(
            ...older
              .filter((l) => l.role === "user")
              .reverse()
              .map((l) => l.content),
          );
          h.before = from;
        }
      } catch {
        this.storageError = this.t.errReadRecall;
        this.emit();
        return;
      } finally {
        h.loading = false;
      }
    }
    h.index = Math.min(h.entries.length - 1, h.index + (up ? 1 : -1));
    const next = h.index < 0 ? h.original : h.entries[h.index];
    if (h.index < 0) this.recall = null;
    this.draft = next;
    this.persistChat();
    this.emit();
    requestAnimationFrame(() => {
      const box = document.querySelector("footer textarea") as HTMLTextAreaElement | null;
      if (box && box.value === next) {
        box.setSelectionRange(next.length, next.length);
      }
    });
  };

  changePermission = (next: Permission) => {
    this.permission = next;
    this.triggerAutoHint();
    void chrome.storage.local
      .set({ toolPermission: next })
      .catch(() => {
        this.storageError = this.t.errSavePerm;
        this.emit();
      });
    if (next === "auto") {
      this.approval?.resolve(true);
    }
    if (next === "off" && this.busy) {
      this.abortController?.abort();
      this.approval = undefined;
      this.setLines((old) => [
        ...old,
        { role: "notice", content: this.t.errToolsOffStop },
      ]);
      return;
    }
    this.emit();
  };

  resolveApproval = (ok: boolean) => {
    this.approval?.resolve(ok);
  };

  abortTask = () => {
    this.abortController?.abort();
    this.approval = undefined;
    this.emit();
  };

  private isDestinationChanged(): boolean {
    const dest = customDestination(this.config.customModel);
    return this.config.provider === "custom" && this.current.destination !== dest;
  }

  send = async (text: string) => {
    if (this.isDestinationChanged()) {
      this.storageError = this.t.errDestChanged;
      this.emit();
      return;
    }
    const key = this.config[this.config.provider];
    if (!key) {
      this.draft = text;
      this.openSettings();
      return;
    }
    if (!text.trim() || this.busy || this.manual) return;
    this.latest();
    const trimmed = text.trim();
    this.lines = [...this.lines, { role: "user", content: trimmed }];
    this.progress = undefined;
    this.recall = null;
    this.draft = "";
    this.busy = true;
    this.persistChat();
    this.emit();

    const ctrl = new AbortController();
    this.abortController = ctrl;
    this.rebuildAfterReply = false;
    this.pageTask = this.permission !== "off" && this.page.tools.length > 0;

    const append = (content: string, role: Line["role"] = "notice") => {
      if (this.abortController === ctrl && !ctrl.signal.aborted) {
        this.setLines((old) => [...old, { role, content }]);
      }
    };

    try {
      const result = await run({
        provider: this.config.provider,
        token: key,
        custom: this.config.customModel,
        input: trimmed,
        session: this.protocol,
        tools: this.permission === "off" ? [] : this.page.tools,
        signal: ctrl.signal,
        documents: this.documents,
        viewport: () => {
          const box = document.querySelector("main.transcript") as HTMLElement | null;
          if (!box) return;
          const { paddingLeft, paddingRight } = getComputedStyle(box);
          return {
            width: Math.max(
              0,
              Math.round(
                box.clientWidth - parseFloat(paddingLeft) - parseFloat(paddingRight),
              ),
            ),
            height: box.clientHeight,
          };
        },
        toolPreview: (name, res) => {
          const summary = res.slice(0, 1024).replace(/\s+/g, " ").trim();
          append(
            this.t.toolCalledPrefix +
              name +
              (summary
                ? " · " + summary.slice(0, 140) + (res.length > 140 ? "…" : "")
                : ""),
            "tool",
          );
        },
        auto: () => this.permission === "auto",
        progress: (p) => {
          if (!ctrl.signal.aborted) {
            this.progress = p;
            this.emit();
          }
        },
        authorize: async (tool, args) => {
          ctrl.signal.throwIfAborted();
          if (this.permission === "off") throw Error(this.t.errToolsDisabled);
          if (this.permission === "ask") {
            const ok = await new Promise<boolean>((resolve) => {
              this.approval = { tool, args, resolve };
              this.emit();
              ctrl.signal.addEventListener("abort", () => resolve(false), {
                once: true,
              });
            });
            if (this.abortController === ctrl) {
              this.approval = undefined;
              this.emit();
            }
            if (!ok) throw Error(this.t.errToolCanceled);
          }
        },
        invoke: async (tool, args) => {
          ctrl.signal.throwIfAborted();
          try {
            return await this.callTool(tool, args);
          } catch (e) {
            append(tool.name + this.t.errToolCallFailedSuffix);
            return JSON.stringify({ error: errorText(e) });
          }
        },
      });
      if (
        this.abortController === ctrl &&
        this.rebuildAfterReply &&
        !ctrl.signal.aborted
      ) {
        this.protocol = restore([
          ...this.lines,
          { role: "assistant", content: result },
        ]);
      }
      append(result, "assistant");
    } catch (e) {
      append(errorText(e));
    } finally {
      if (this.abortController === ctrl) {
        this.busy = false;
        this.abortController = null;
        this.emit();
      }
    }
  };

  latest = () => {
    this.follow = true;
    this.pageSequence++;
    this.past = undefined;
    this.readingFrom = undefined;
    this.emit();
    queueMicrotask(() => {
      const box = document.querySelector("main.transcript") as HTMLElement | null;
      if (box) box.scrollTop = box.scrollHeight;
    });
  };

  viewPage = async (from: number, to: number) => {
    const total = this.offset + this.lines.length;
    if (to >= total) {
      this.latest();
      return;
    }
    const seq = ++this.pageSequence;
    try {
      const earlier =
        from < this.offset
          ? await loadPage(this.current.id, from, Math.min(this.offset, to))
          : [];
      if (seq !== this.pageSequence) return;
      const entries = earlier.concat(
        this.lines.slice(
          Math.max(0, from - this.offset),
          Math.max(0, to - this.offset),
        ),
      );
      this.past = { start: from, entries };
      this.readingFrom = undefined;
      this.emit();
      queueMicrotask(() => {
        const box = document.querySelector("main.transcript") as HTMLElement | null;
        if (box) box.scrollTop = 0;
      });
    } catch {
      this.storageError = this.t.errReadHistoryPage;
      this.emit();
    }
  };

  onTranscriptScroll = (e: Event) => {
    if (this.past) return;
    const box = e.currentTarget as HTMLElement | null;
    if (!box) return;
    const distance = box.scrollHeight - box.scrollTop - box.clientHeight;
    this.follow = distance <= 48;
    const total = this.offset + this.lines.length;
    const start = this.readingFrom ?? Math.max(0, total - pageSize);
    const nextReading = distance > 48 ? start : undefined;
    if (nextReading !== this.readingFrom) {
      this.readingFrom = nextReading;
      this.emit();
    }
  };

  jumpToAnswer = () => {
    const box = document.querySelector("main.transcript") as HTMLElement | null;
    if (!box) return;
    const top = box.getBoundingClientRect().top + box.clientTop;
    const bottom = top + box.clientHeight;
    let answerTop = top;
    let visibleHeight = 0;
    for (const answer of box.querySelectorAll("article.assistant")) {
      const bounds = answer.getBoundingClientRect();
      const overlap =
        Math.min(bottom, bounds.bottom) - Math.max(top, bounds.top);
      if (overlap > visibleHeight) {
        visibleHeight = overlap;
        answerTop = bounds.top;
      }
    }
    if (!visibleHeight) return;
    this.follow = false;
    const total = this.offset + this.lines.length;
    const start = this.past?.start ?? this.readingFrom ?? Math.max(0, total - pageSize);
    if (!this.past) {
      this.readingFrom = start;
      this.emit();
    }
    box.scrollTop += answerTop - top - 12;
  };

  // Settings modal actions
  openSettings = () => {
    if (this.settingsCloseTimer) {
      clearTimeout(this.settingsCloseTimer);
      this.settingsCloseTimer = null;
    }
    this.settingsDraft = {
      ...this.config,
      customModel: { ...this.config.customModel },
    };
    this.settingsError = "";
    this.settingsClosing = false;
    this.settingsOpen = true;
    this.emit();
  };

  closeSettings = () => {
    if (!this.settingsOpen || this.settingsClosing) return;
    this.settingsClosing = true;
    this.emit();
    this.settingsCloseTimer = setTimeout(() => {
      this.settingsCloseTimer = null;
      this.settingsOpen = false;
      this.settingsClosing = false;
      this.emit();
    }, 200);
  };

  setSettingsProvider = (p: Provider) => {
    this.settingsError = "";
    this.settingsDraft = { ...this.settingsDraft, provider: p };
    this.emit();
  };

  setSettingsBaseUrl = (val: string) => {
    this.settingsDraft = {
      ...this.settingsDraft,
      customModel: { ...this.settingsDraft.customModel, baseUrl: val },
    };
    this.emit();
  };

  setSettingsModel = (val: string) => {
    this.settingsDraft = {
      ...this.settingsDraft,
      customModel: { ...this.settingsDraft.customModel, model: val },
    };
    this.emit();
  };

  setSettingsToken = (val: string) => {
    const p = this.settingsDraft.provider;
    this.settingsDraft = { ...this.settingsDraft, [p]: val };
    this.emit();
  };

  saveSettings = async () => {
    try {
      const c = this.settingsDraft;
      const p = c.provider;
      let customModel = this.config.customModel;
      if (p === "custom") {
        customModel = {
          baseUrl: normalizeBaseUrl(c.customModel.baseUrl),
          model: c.customModel.model.trim(),
        };
        resolveModel("custom", customModel);
      }
      const next: Config = {
        provider: p,
        customModel,
        official: c.official.trim(),
        custom: c.custom.trim(),
      };
      await chrome.storage.local.set(next);
      const oldDest = customDestination(this.config.customModel);
      const newDest = customDestination(next.customModel);
      const oldKey = this.config[this.config.provider];
      const serviceChanged = next.provider !== this.config.provider;
      const customChanged =
        next.provider === "custom" &&
        newDest !== oldDest &&
        newDest !== this.current.destination;
      const savedDraft = this.draft;
      const hadNoLines = !this.lines.length;
      this.config = next;
      if (serviceChanged || customChanged || next[next.provider] !== oldKey) {
        if (serviceChanged || customChanged) {
          this.activate(newChatFor(next));
          if (!oldKey && hadNoLines) {
            this.draft = savedDraft;
            this.persistChat();
          }
        } else {
          this.documents.clear();
          this.docOffsets.clear();
        }
      }
      this.closeSettings();
    } catch (e) {
      this.settingsError = errorText(e);
      this.emit();
    }
  };

  // History modal actions
  openHistory = async () => {
    if (this.historyCloseTimer) {
      clearTimeout(this.historyCloseTimer);
      this.historyCloseTimer = null;
    }
    this.historyClosing = false;
    this.historyOpen = true;
    this.historyQuery = "";
    this.historyCount = 30;
    this.historyEditingId = "";
    this.historyEditDraft = "";
    this.historyDeletingId = "";
    this.historyFailed = false;
    this.emit();
    try {
      this.historyList = await listChats();
    } catch {
      this.historyFailed = true;
    }
    this.emit();
  };

  closeHistory = () => {
    if (!this.historyOpen || this.historyClosing) return;
    this.historyClosing = true;
    this.emit();
    this.historyCloseTimer = setTimeout(() => {
      this.historyCloseTimer = null;
      this.historyOpen = false;
      this.historyClosing = false;
      this.emit();
    }, 200);
  };

  setHistoryQuery = (q: string) => {
    this.historyCount = 30;
    this.historyQuery = q;
    this.emit();
  };

  showMoreHistory = () => {
    this.historyCount += 30;
    this.emit();
  };

  startRenameHistory = (id: string, title: string) => {
    this.historyDeletingId = "";
    this.historyEditingId = id;
    this.historyEditDraft = title;
    this.emit();
  };

  setHistoryEditDraft = (val: string) => {
    this.historyEditDraft = val;
    this.emit();
  };

  cancelRenameHistory = () => {
    this.historyEditingId = "";
    this.emit();
  };

  submitRenameHistory = async () => {
    const row = this.historyList.find((c) => c.id === this.historyEditingId);
    const trimmed = this.historyEditDraft.trim();
    if (!row || !trimmed) return;
    try {
      await renameChat(row, trimmed);
      if (row.id === this.current.id) {
        this.current = { ...this.current, title: trimmed };
      }
      this.historyEditingId = "";
      this.historyDeletingId = "";
      this.historyList = await listChats();
      this.historyFailed = false;
    } catch {
      this.historyFailed = true;
    }
    this.emit();
  };

  startDeleteHistory = (id: string) => {
    this.historyEditingId = "";
    this.historyDeletingId = id;
    this.emit();
  };

  cancelDeleteHistory = () => {
    this.historyDeletingId = "";
    this.emit();
  };

  confirmDeleteHistory = async (id: string) => {
    try {
      if (id === this.current.id) this.stopTask();
      await removeChat(id);
      if (id === this.current.id) {
        this.activate(newChatFor(this.config));
      }
      this.historyEditingId = "";
      this.historyDeletingId = "";
      this.historyList = await listChats();
      this.historyFailed = false;
    } catch {
      this.historyFailed = true;
    }
    this.emit();
  };

  chooseChat = async (id?: string) => {
    const seq = ++this.switching;
    if (id && id === this.current.id) {
      this.closeHistory();
      this.debug = false;
      this.emit();
      return;
    }
    try {
      const chat = id ? await loadChat(id) : newChatFor(this.config);
      if (seq !== this.switching) return;
      if (!chat) throw Error();
      this.activate(chat);
    } catch {
      this.storageError = this.t.errRestoreChat;
      this.closeHistory();
      this.emit();
    }
  };

  // Cache modal actions
  openCache = () => {
    if (this.cacheCloseTimer) {
      clearTimeout(this.cacheCloseTimer);
      this.cacheCloseTimer = null;
    }
    this.cacheClosing = false;
    this.cacheOpen = true;
    this.emit();
  };

  closeCache = () => {
    if (!this.cacheOpen || this.cacheClosing) return;
    this.cacheClosing = true;
    this.emit();
    this.cacheCloseTimer = setTimeout(() => {
      this.cacheCloseTimer = null;
      this.cacheOpen = false;
      this.cacheClosing = false;
      this.emit();
    }, 200);
  };

  pageCachedDoc = (id: string, delta: number) => {
    const doc = this.documents.entries().find((d) => d.id === id);
    if (!doc) return;
    const step = 2400;
    const prev = this.docOffsets.get(id) ?? 0;
    const next = Math.max(0, Math.min(Math.max(0, doc.text.length - 1), prev + delta * step));
    this.docOffsets.set(id, next);
    this.emit();
  };

  private getMarkdownBlocks(key: string, text: string, streaming: boolean): BlockNode[] {
    const cached = this.markdownCache.get(key);
    if (cached && cached.text === text && cached.streaming === streaming) {
      return cached.blocks;
    }
    const blocks = parseMarkdown(text, streaming);
    this.markdownCache.set(key, { text, streaming, blocks });
    if (this.markdownCache.size > 200) {
      const firstKey = this.markdownCache.keys().next().value;
      if (firstKey) this.markdownCache.delete(firstKey);
    }
    return blocks;
  }

  isSameTarget = (ev: any): boolean | null => {
    return ev && ev.target === ev.currentTarget ? true : null;
  };

  preventDef = (ev: any): void => {
    ev?.preventDefault?.();
  };

  snapshot(): AppSnapshot {
    const t = this.t;
    const connected = Boolean(this.page.api);
    const statusText = connected
      ? this.page.tools.length
        ? t.statusConnectedToolsPrefix +
          this.page.tools.length +
          t.statusConnectedToolsSuffix
        : t.statusConnectedNoTools
      : t.statusDisconnected;

    const total = this.offset + this.lines.length;
    const start =
      this.past?.start ?? this.readingFrom ?? Math.max(0, total - pageSize);
    const visible =
      this.past?.entries ??
      this.lines.slice(Math.max(0, start - this.offset));
    const stream =
      !this.past && this.busy && !this.approval ? this.progress?.text || "" : "";
    const rawTranscript: Line[] = stream
      ? [...visible, { role: "assistant", content: stream }]
      : visible;

    const transcript: TranscriptEntry[] = rawTranscript.map((l, i) => {
      const key = this.current.id + "-" + (start + i);
      const isStreaming = Boolean(stream && i === rawTranscript.length - 1);
      return {
        key,
        role: l.role,
        content: l.content,
        streaming: isStreaming,
        blocks:
          l.role === "assistant"
            ? this.getMarkdownBlocks(key, l.content, isStreaming)
            : [],
      };
    });

    const model =
      this.config.provider === "custom"
        ? { name: this.config.customModel.model || t.providerCustomModelFallback }
        : resolveModel(this.config.provider);

    const settingsBuiltIn =
      this.settingsDraft.provider === "custom"
        ? null
        : resolveModel(this.settingsDraft.provider);

    const queryLower = this.historyQuery.trim().toLowerCase();
    const matchedHistory = this.historyList.filter((c) =>
      c.title.toLowerCase().includes(queryLower),
    );
    const historyRows: HistoryRowView[] = matchedHistory
      .slice(0, this.historyCount)
      .map((c) => {
        const prov = sanitizeProvider(c.provider);
        return {
          id: c.id,
          title: c.title || t.unsentDraft,
          provider: prov,
          providerLabel:
            prov === "custom" ? t.providerCustom : t.providerOfficialTag,
          updatedLabel: formatUpdated(c.updated, this.locale),
          active: c.id === this.current.id,
        };
      });

    const docPageSize = 2400;
    const cachedDocs: CachedDocView[] = this.documents.entries().map((doc) => {
      const off = this.docOffsets.get(doc.id) ?? 0;
      const end = Math.min(doc.text.length, off + docPageSize);
      return {
        id: doc.id,
        source: doc.source,
        text: doc.text,
        lengthLabel: doc.text.length.toLocaleString(),
        offset: off,
        pageSize: docPageSize,
        slice: doc.text.slice(off, end),
        rangeLabel: `${off + 1}–${end}`,
        hasPrev: off > 0,
        hasNext: off + docPageSize < doc.text.length,
      };
    });

    const pageHost =
      this.page.tab === -1 && this.page.host === empty.host
        ? t.hostDetecting
        : this.page.host;

    return {
      ready: this.ready,
      locale: this.locale,
      localePref: this.localePref,
      t,
      storageError: this.storageError,
      debug: this.debug,
      busy: this.busy,
      manual: this.manual,
      connected,
      statusText,
      pageHost,
      pageApi: this.page.api || "WebMCP",
      pageError: this.page.error || "",
      stamp: this.stamp,
      tools: this.page.tools.map((tool) => {
        const key = this.getToolKey(tool);
        const st = this.ensureToolState(tool);
        return {
          key,
          name: tool.name,
          description: tool.description,
          schemaPretty: pretty(tool),
          input: st.input,
          output: st.output,
          waiting: st.waiting,
        };
      }),
      logs: this.logs,
      provider: this.config.provider,
      providerLabel: getProviderLabel(this.config.provider, this.locale),
      providerShortLabel:
        this.config.provider === "custom"
          ? model.name
          : t.providerOfficialShort,
      modelName: model.name,
      hasKey: Boolean(this.config[this.config.provider]),
      destinationChanged: this.isDestinationChanged(),
      title: this.currentTitle(),
      linesCount: this.lines.length,
      start,
      total,
      visibleCount: visible.length,
      past: Boolean(this.past),
      away: this.readingFrom !== undefined,
      pageSize,
      transcript,
      hasAnswer: rawTranscript.some((l) => l.role === "assistant"),
      progressStatus: this.progress?.status || t.processing,
      stats: !this.past && this.progress ? this.progress.stats : null,
      limit,
      approval: this.approval
        ? {
            toolName: this.approval.tool.name,
            argsPretty: pretty(this.approval.args),
          }
        : null,
      draft: this.draft,
      permission: this.permission,
      showHint: this.permission === "auto" && this.showHint,
      settingsOpen: this.settingsOpen,
      settingsClosing: this.settingsClosing,
      settingsProvider: this.settingsDraft.provider,
      settingsBaseUrl: this.settingsDraft.customModel.baseUrl,
      settingsModel: this.settingsDraft.customModel.model,
      settingsToken: this.settingsDraft[this.settingsDraft.provider],
      settingsBuiltInName: settingsBuiltIn?.name || "",
      settingsBuiltInId: settingsBuiltIn?.id || "",
      settingsBuiltInEndpoint: settingsBuiltIn?.endpoint || "",
      settingsError: this.settingsError,
      historyOpen: this.historyOpen,
      historyClosing: this.historyClosing,
      historyQuery: this.historyQuery,
      historyCount: this.historyCount,
      historyEditingId: this.historyEditingId,
      historyEditDraft: this.historyEditDraft,
      historyDeletingId: this.historyDeletingId,
      historyFailed: this.historyFailed,
      historyRows,
      historyTotalMatches: matchedHistory.length,
      cacheOpen: this.cacheOpen,
      cacheClosing: this.cacheClosing,
      cachedDocs,
    };
  }
}

export const controller = new SidechatController();

export function getStr(obj: any, key: string): string {
  const v = obj?.[key];
  return v === undefined || v === null ? "" : String(v);
}

export function getNum(obj: any, key: string): number {
  const v = obj?.[key];
  return typeof v === "number" && Number.isFinite(v) ? v : 0;
}

export function getBool(obj: any, key: string): boolean {
  return Boolean(obj?.[key]);
}

export function hasVal(obj: any, key: string): boolean {
  const v = obj?.[key];
  return v !== undefined && v !== null && v !== "";
}

export function getObj(obj: any, key: string): any {
  return obj?.[key] ?? null;
}

export function getList(obj: any, key: string): any[] {
  const v = obj?.[key];
  return Array.isArray(v) ? v : [];
}

export function strTrim(s: string): string {
  return s.trim();
}

export function strSlice(s: string, start: number, end: number): string {
  return s.slice(start, end);
}

export function numFixed(n: number, digits: number): string {
  return n.toFixed(digits);
}

export function numRound(n: number): number {
  return Math.round(n);
}

export function clampPct(n: number): number {
  return Math.max(0, Math.min(100, n));
}

export function isSameTarget(ev: any): boolean {
  return Boolean(ev && ev.target === ev.currentTarget);
}

export function preventDef(ev: any): void {
  ev?.preventDefault?.();
}

export function listLen(arr: any): number {
  return Array.isArray(arr) ? arr.length : 0;
}

export function getAt(arr: any, idx: number): any {
  return Array.isArray(arr) ? arr[idx] ?? null : null;
}

export function getStrAt(arr: any, idx: number): string {
  const v = Array.isArray(arr) ? arr[idx] : "";
  return v === undefined || v === null ? "" : String(v);
}

export function asObj(v: any): any {
  return v;
}

