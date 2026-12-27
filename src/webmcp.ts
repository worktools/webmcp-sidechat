import { getLocale, type Locale } from "./i18n.ts";

export type Tool = {
  name: string;
  description: string;
  inputSchema: Record<string, unknown>;
  outputSchema?: unknown;
  annotations?: unknown;
};
export type Page = {
  tab: number;
  doc: string;
  host: string;
  api: string;
  tools: Tool[];
  error?: string;
};
export const empty: Page = {
  tab: -1,
  doc: "",
  host: "正在检测",
  api: "",
  tools: [],
};
export const pretty = (v: unknown) => JSON.stringify(v, null, 2);
export const errorText = (e: unknown) =>
  e instanceof Error ? e.message : String(e);
export function parseInput(raw: string) {
  const en = getLocale() === "en";
  let value;
  try {
    value = JSON.parse(raw);
  } catch {
    throw Error(en ? "Arguments are not valid JSON" : "参数不是有效的 JSON");
  }
  if (!value || Array.isArray(value) || typeof value !== "object")
    throw Error(en ? "Arguments must be a JSON object" : "参数必须是 JSON 对象");
  return value;
}

// Executed in Chrome's isolated world. Never pass settings or chat messages here.
async function bridge(
  call: { tool: Tool; args: object } | null,
  locale: Locale,
) {
  const en = locale === "en";
  try {
    const doc = (document as any).modelContext;
    const nav = navigator as any;
    const ctx = doc?.getTools
      ? doc
      : nav.modelContext?.getTools
        ? nav.modelContext
        : nav.modelContextTesting;
    const api =
      ctx === doc && ctx
        ? "document.modelContext"
        : ctx === nav.modelContext && ctx
          ? "navigator.modelContext"
          : ctx
            ? "modelContextTesting"
            : "";
    if (!ctx)
      return {
        api,
        tools: [],
        error: en
          ? "WebMCP API not detected. Enable 'WebMCP for testing' in chrome://flags and restart Chrome."
          : "未检测到可用接口。请检查 Chrome 的 WebMCP for testing 开关并重启浏览器。",
      };
    const list: any[] = ctx.getTools
      ? await ctx.getTools()
      : await ctx.listTools();
    const local = list.filter(
      (t) => !(t.source ?? t.window) || (t.source ?? t.window) === window,
    );
    const tools: Tool[] = local.map((t) => ({
      name: t.name,
      description: t.description || "",
      inputSchema:
        typeof t.inputSchema === "string"
          ? JSON.parse(t.inputSchema || "{}")
          : t.inputSchema || { type: "object", properties: {} },
      // Chrome 返回扩展结果时可能省略 null，统一可选字段的空值表示。
      outputSchema: t.outputSchema ?? undefined,
      annotations: t.annotations ?? undefined,
    }));
    if (!call) return { api, tools };
    const i = tools.findIndex((t) => t.name === call.tool.name);
    // Chrome may reorder object properties when crossing execution worlds.
    const canonical = (v: unknown) =>
      JSON.stringify(v, (_, x) =>
        x && typeof x === "object" && !Array.isArray(x)
          ? Object.fromEntries(
              Object.keys(x)
                .sort()
                .map((k) => [k, x[k]]),
            )
          : x,
      );
    if (i < 0 || canonical(tools[i]) !== canonical(call.tool))
      throw Error(
        en
          ? "Page tool changed; please confirm again"
          : "页面工具已变化，请重新确认",
      );
    // Older implementations take a JSON string. Select before dispatch so
    // a state-changing tool never runs twice on a failed response.
    const major = Number(navigator.userAgent.match(/Chrome\/(\d+)/)?.[1]);
    const args = major < 155 ? JSON.stringify(call.args) : call.args;
    const result = ctx.getTools
      ? await ctx.executeTool(local[i], args)
      : await ctx.executeTool(call.tool.name, JSON.stringify(call.args));
    return {
      api,
      tools: [],
      value:
        typeof result === "string" ? result : JSON.stringify(result ?? null),
    };
  } catch (e) {
    return { api: "", tools: [], error: String(e) };
  }
}
async function active() {
  const [tab] = await chrome.tabs.query({ active: true, currentWindow: true });
  return tab;
}
export async function inspect(): Promise<Page> {
  const locale = getLocale();
  const en = locale === "en";
  const tab = await active();
  const id = tab?.id ?? -1;
  const base = {
    ...empty,
    host: en ? "Browser page" : "浏览器页面",
    tab: id,
  };
  if (!tab?.url?.match(/^https?:/))
    return {
      ...base,
      error: en
        ? "Switch to a standard HTTP or HTTPS webpage."
        : "请切换到普通 HTTP 或 HTTPS 网页。",
    };
  base.host = new URL(tab.url).host;
  try {
    const [item] = await chrome.scripting.executeScript({
      target: { tabId: id },
      func: bridge,
      args: [null, locale],
    });
    if (!item?.result || !item.documentId)
      throw Error(en ? "Page not ready yet" : "页面尚未就绪");
    return { ...base, ...item.result, doc: item.documentId };
  } catch (e) {
    return { ...base, error: errorText(e) };
  }
}
export async function execute(page: Page, tool: Tool, args: object) {
  const locale = getLocale();
  const en = locale === "en";
  if (!page.doc || (await active())?.id !== page.tab)
    throw Error(en ? "Active page changed" : "活动页面已变化");
  const [item] = await chrome.scripting.executeScript({
    target: { tabId: page.tab, documentIds: [page.doc] },
    func: bridge,
    args: [{ tool, args }, locale],
  });
  if (!item?.result || item.result.error)
    throw Error(
      item?.result?.error || (en ? "Tool returned no result" : "工具没有返回结果"),
    );
  return item.result.value ?? "null";
}
