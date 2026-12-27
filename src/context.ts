import type { Reply, Metrics } from "./provider.ts";
import type { Tool } from "./webmcp.ts";
import { getLocale } from "./i18n.ts";

export type Message =
  | Reply
  | { role: "system" | "user"; content: string }
  | { role: "tool"; tool_call_id: string; content: string };
export type Session = { turns: Message[][]; excerpt: string; stream: boolean };
export const session = (): Session => ({
  turns: [],
  excerpt: "",
  stream: true,
});
export const limit = 96000;
export const taskLimit = 384000;
export const canonical = (value: unknown) =>
  JSON.stringify(value, (_, x) =>
    x && typeof x === "object" && !Array.isArray(x)
      ? Object.fromEntries(
          Object.keys(x)
            .sort()
            .map((k) => [k, x[k]]),
        )
      : x,
  );
function alias(name: string) {
  let hash = 2166136261;
  for (const byte of new TextEncoder().encode(name))
    hash = Math.imul(hash ^ byte, 16777619);
  return (
    "page_" +
    name.replace(/[^a-zA-Z0-9_-]/g, "_").slice(0, 44) +
    "_" +
    (hash >>> 0).toString(16)
  );
}
export function registry(tools: Tool[]) {
  const byName = new Map<string, Tool>();
  const definitions = [...tools]
    .sort((a, b) => (a.name < b.name ? -1 : a.name > b.name ? 1 : 0))
    .slice(0, 64)
    .map((t) => {
      const name = alias(t.name);
      if (byName.has(name))
        throw Error(
          getLocale() === "en" ? "Page tool identifier conflict" : "页面工具标识冲突",
        );
      byName.set(name, t);
      return {
        type: "function",
        function: {
          name,
          description: (t.name + " — " + t.description).slice(0, 1500),
          parameters: JSON.parse(
            canonical({ type: "object", properties: {}, ...t.inputSchema }),
          ),
        },
      };
    });
  return { byName, definitions };
}
// Local estimate for budgeting only. Never mix estimates with reported usage.
export function estimate(v: unknown) {
  const s = JSON.stringify(v);
  let weight = s.length;
  for (let i = 0; i < s.length; i++) if (s.charCodeAt(i) > 127) weight += 3;
  return Math.ceil(weight / 3);
}
export function fit(
  state: Session,
  system: string,
  definitions: object[],
  turn: Message[],
  metrics: Metrics,
  budget = limit,
) {
  const prefix: Message = { role: "system", content: system };
  const fixed = estimate([prefix, definitions, turn]);
  const history = state.turns.map((t) => {
    if (definitions.length) return t;
    // Do not replay tool payloads or private reasoning in chat-only mode.
    return [t[0], { role: "assistant" as const, content: t.at(-1)!.content }];
  });
  const sizes = history.map(estimate);
  let total = fixed + sizes.reduce((a, b) => a + b, 0);
  // Compact short exchanges in batches so a long session has bounded request overhead.
  const overBudget = total + estimate(state.excerpt) + 50 > budget;
  const minimumCut = history.length > 80 ? history.length - 48 : 0;
  if (overBudget || minimumCut) {
    let cut = 0;
    while (
      cut < history.length &&
      (cut < minimumCut || (overBudget && total > budget * 0.65))
    ) {
      const old = history[cut];
      state.excerpt = (
        state.excerpt +
        "\n问：" +
        old[0].content?.slice(0, 220) +
        "\n答：" +
        old.at(-1)?.content?.slice(0, 380)
      ).slice(-1800);
      total -= sizes[cut++];
    }
    metrics.compacted += cut;
    state.turns.splice(0, cut);
    history.splice(0, cut);
  }
  const memo: Message[] = state.excerpt
    ? [
        {
          role: "user",
          content: "早期对话摘录，仅供参考，可能不完整：" + state.excerpt,
        },
      ]
    : [];
  const messages = [prefix, ...memo, ...history.flat(), ...turn];
  metrics.estimate = estimate([messages, definitions]);
  if (metrics.estimate > budget)
    throw Error(
      getLocale() === "en"
        ? "Input budget exceeded. Shorten your prompt, reduce tools, or start a new chat."
        : "超出输入预算，请缩短问题、减少工具或新建对话",
    );
  return messages;
}
// Keep routing identifiers and pagination ahead of verbose search snippets.
function priority(key: string) {
  if (
    /^(id|name|title|code|key|url|status|total|count|next|nextCursor|hasMore|page|error|isError|success|appId|appName|version|名称|状态|编号)$/i.test(
      key,
    )
  )
    return 0;
  if (
    /^(items|results|records|list|data|content|text|structuredContent|rows|description|summary)$/i.test(
      key,
    )
  )
    return 1;
  return 2;
}
function preview(raw: string, budget: number) {
  try {
    const value = JSON.parse(raw);
    for (const [rows, fields, width] of [
      [8, 14, 240],
      [6, 10, 110],
      [4, 7, 64],
      [2, 5, 48],
      [1, 4, 32],
    ]) {
      let nodes = 0;
      function shrink(v: unknown, depth: number): unknown {
        if (++nodes > 450 || depth > 8) return "…";
        if (typeof v === "string") {
          if (v.length > width && /^\s*[\[{]/.test(v)) {
            try {
              return shrink(JSON.parse(v), depth + 1);
            } catch {}
          }
          return v.length > width ? v.slice(0, width) + "…" : v;
        }
        if (!v || typeof v !== "object") return v;
        if (Array.isArray(v))
          return v.slice(0, rows).map((i) => shrink(i, depth + 1));
        const entries = Object.entries(v).sort(
          ([a], [b]) => priority(a) - priority(b),
        );
        return Object.fromEntries(
          entries.slice(0, fields).map(([k, x]) => [k, shrink(x, depth + 1)]),
        );
      }
      const out = JSON.stringify({
        truncated: true,
        originalLength: raw.length,
        preview: shrink(value, 0),
      });
      if (estimate(out) <= budget) return out;
    }
  } catch {}
  let length = Math.min(raw.length, budget * 2);
  while (length > 0) {
    const out = JSON.stringify({
      truncated: true,
      originalLength: raw.length,
      excerpt: raw.slice(0, length),
    });
    if (estimate(out) <= budget) return out;
    length = Math.floor(length * 0.65);
  }
  return '{"truncated":true}';
}
export function trimResult(
  raw: string,
  m: Metrics,
  tool = "",
  maxTokens = 3200,
) {
  const budget = /search|list|query|find|搜索|查询|列表/i.test(tool)
    ? Math.min(1600, maxTokens)
    : maxTokens;
  const tokens = estimate(raw);
  m.rawToolTokens += tokens;
  if (tokens <= budget) {
    m.sentToolTokens += tokens;
    return raw;
  }
  const result = preview(raw, budget);
  m.trimmed++;
  m.sentToolTokens += estimate(result);
  return result;
}
