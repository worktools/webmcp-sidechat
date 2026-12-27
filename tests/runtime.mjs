import test from "node:test";
import assert from "node:assert/strict";
import { run } from "../src/agent.ts";
import { metrics } from "../src/provider.ts";
import { session, fit, registry, trimResult } from "../src/context.ts";
const tool = {
  name: "lookup",
  description: "查询",
  annotations: { readOnlyHint: true },
  inputSchema: {
    type: "object",
    properties: { a: { type: "string" }, b: { type: "number" } },
  },
};
const name = registry([tool]).definitions[0].function.name;
function options(t, respond) {
  const original = globalThis.fetch;
  t.after(() => (globalThis.fetch = original));
  const requests = [],
    events = [];
  globalThis.fetch = async (_, init) => {
    const req = JSON.parse(init.body);
    requests.push(req);
    return respond(requests.length, req);
  };
  return {
    events,
    requests,
    provider: "official",
    input: "查询",
    token: "fake",
    tools: [tool],
    signal: new AbortController().signal,
    session: session(),
    auto: () => true,
    authorize: async () => {},
    invoke: async (_, args) => JSON.stringify(args),
    progress: (p) => events.push(p),
  };
}
const json = (message) => Response.json({ choices: [{ message }] });
const stream = (frames, done = true) => {
  const s =
    frames.map((f) => "data: " + JSON.stringify(f) + "\r\n\r\n").join("") +
    (done ? "data: [DONE]\n\n" : "");
  return new Response(
    new ReadableStream({
      start(c) {
        for (const byte of new TextEncoder().encode(s))
          c.enqueue(Uint8Array.of(byte));
        c.close();
      },
    }),
    { headers: { "content-type": "text/event-stream" } },
  );
};
const delta = (d) => ({ choices: [{ delta: d }] });
const call = (id, args) => ({
  type: "function",
  id: String(id),
  function: { name, arguments: JSON.stringify(args) },
});
test("streamed arguments, usage, complete cross-turn prefix and chat-only filtering", async (t) => {
  const o = options(t, (n) =>
    n === 1
      ? stream([
          delta({
            reasoning_content: "private",
            tool_calls: [
              { index: 0, id: "q", function: { name, arguments: '{"a":' } },
            ],
          }),
          delta({
            tool_calls: [{ index: 0, function: { arguments: '"测试"}' } }],
          }),
          {
            choices: [],
            usage: {
              prompt_tokens: 50,
              completion_tokens: 4,
              prompt_cache_hit_tokens: 20,
              prompt_cache_miss_tokens: 30,
            },
          },
        ])
      : stream([
          delta({ content: "你好", reasoning_content: "hidden" }),
          delta({ content: "呀" }),
        ]),
  );
  assert.equal(await run(o), "你好呀");
  assert.equal(o.events.at(-1).stats.hit, 20);
  assert.equal(o.events.at(-1).stats.reported, 1);
  assert.ok(o.events.some((e) => e.text === "你好"));
  assert.doesNotMatch(JSON.stringify(o.events), /private|hidden/);
  assert.equal(o.requests[1].messages.at(-1).content, '{"a":"测试"}');
  await run({ ...o, input: "继续" });
  const history = o.requests[2].messages;
  assert.deepEqual(history.slice(0, -2), o.requests[1].messages);
  assert.equal(history.at(-2).reasoning_content, "hidden");
  assert.equal(history[2].reasoning_content, "private");
  await run({ ...o, tools: [] });
  assert.doesNotMatch(
    JSON.stringify(o.requests[3]),
    /tool_call|private|hidden|测试/,
  );
});
test("partial tool response cannot execute or commit", async (t) => {
  const o = options(t, () =>
    stream([delta({ tool_calls: [{ ...call(1, {}), index: 0 }] })], false),
  );
  await assert.rejects(run({ ...o, invoke: () => assert.fail() }), /中断/);
  assert.deepEqual(o.session, session());
});
test("stable names, schema ordering and structured result limits", () => {
  const other = { ...tool, name: "add" };
  const changed = {
    ...tool,
    inputSchema: {
      properties: { b: { type: "number" }, a: { type: "string" } },
      type: "object",
    },
  };
  assert.deepEqual(
    registry([tool, other]).definitions,
    registry([other, changed]).definitions,
  );
  assert.equal(registry([other, tool]).byName.get(name), tool);
  const output = trimResult(
    JSON.stringify({ items: Array(6000).fill({ a: "long" }) }),
    metrics(),
  );
  assert.ok(output.length <= 16000);
  assert.equal(JSON.parse(output).preview.items.length, 8);
});
test("compaction keeps whole recent turns and does not slide each request", () => {
  const state = session(),
    m = metrics();
  for (let i = 0; i < 20; i++)
    state.turns.push([
      { role: "user", content: "x".repeat(900) },
      { role: "assistant", content: "done" + i },
    ]);
  const first = fit(state, "system", [], [], m, 6000);
  assert.ok(m.compacted > 0 && state.turns.length > 0);
  assert.equal(first.at(-1).content, "done19");
  const size = state.turns.length;
  fit(state, "system", [], [{ role: "user", content: "next" }], m, 6000);
  assert.equal(state.turns.length, size);
});
test("bounded concurrency only in auto mode, preserving response order", async (t) => {
  for (const auto of [true, false]) {
    let active = 0,
      peak = 0;
    const o = options(t, (n) =>
      n === 1
        ? json({ tool_calls: [1, 2, 3, 4].map((i) => call(i, { b: i })) })
        : json({ content: "ok" }),
    );
    await run({
      ...o,
      auto: () => auto,
      invoke: async (_, args) => {
        peak = Math.max(++active, peak);
        await new Promise((r) => setTimeout(r, 6 - args.b));
        active--;
        return String(args.b);
      },
    });
    assert.equal(peak, auto ? 3 : 1);
    assert.deepEqual(
      o.requests[1].messages.slice(-4).map((m) => m.content),
      ["1", "2", "3", "4"],
    );
  }
});
test("retry only model request, block repeat writes with reordered arguments", async (t) => {
  let executions = 0;
  const o = options(t, (n) =>
    n === 2
      ? new Response("", { status: 429, headers: { "Retry-After": "0" } })
      : json({
          tool_calls: [call(n, n === 1 ? { a: "s", b: 1 } : { b: 1, a: "s" })],
        }),
  );
  await assert.rejects(
    run({
      ...o,
      tools: [{ ...tool, annotations: {} }],
      invoke: async () => {
        executions++;
        return "ok";
      },
    }),
    /重复/,
  );
  assert.equal(executions, 1);
  assert.equal(o.events.at(-1).stats.retries, 1);
  assert.deepEqual(o.session, session());
});
test("gateway fallback, unknown cache and rejection", async (t) => {
  const o = options(t, (n) =>
    n === 1
      ? new Response("unsupported stream_options", { status: 400 })
      : json({ content: "ok" }),
  );
  await run(o);
  assert.equal(o.requests[1].stream, false);
  await run(o);
  assert.equal(o.requests[2].stream, false);
  assert.equal(o.events.at(-1).stats.cacheReports, 0);
  const denied = options(t, () => json({ tool_calls: [call(1, {})] }));
  await assert.rejects(
    run({
      ...denied,
      authorize: async () => {
        throw Error("拒绝");
      },
      invoke: () => assert.fail(),
    }),
    /拒绝/,
  );
  assert.equal(denied.events.at(-1).stats.tools, 0);
});
test("abort pending tool and avoid replaying unfinished work", async (t) => {
  const ctrl = new AbortController();
  const o = options(t, () => json({ tool_calls: [call(1, {})] }));
  await assert.rejects(
    run({
      ...o,
      signal: ctrl.signal,
      invoke: () => {
        ctrl.abort();
        return new Promise(() => {});
      },
    }),
    /停止/,
  );
  assert.equal(o.requests.length, 1);
  assert.deepEqual(o.session, session());
});
test("oversized request is blocked before network and does not mutate history", async (t) => {
  const o = options(t, () => assert.fail());
  await assert.rejects(run({ ...o, input: "长".repeat(90000) }), /预算/);
  assert.equal(o.requests.length, 0);
  assert.deepEqual(o.session, session());
});
test("nested search results preserve routing fields within a small budget", () => {
  const rows = Array.from({ length: 100 }, (_, i) => ({
    body: "详情".repeat(500),
    image: "a".repeat(500),
    id: i,
    name: "地图" + i,
    status: "active",
  }));
  const raw = JSON.stringify({
    content: [
      {
        type: "text",
        text: JSON.stringify({ total: 100, nextCursor: "page2", items: rows }),
      },
    ],
  });
  const stats = metrics();
  const result = trimResult(raw, stats, "search_apps");
  const data = JSON.parse(result).preview.content[0].text;
  assert.equal(data.total, 100);
  assert.equal(data.nextCursor, "page2");
  assert.equal(data.items[0].name, "地图0");
  assert.equal(data.items[0].id, 0);
  assert.ok(stats.sentToolTokens <= 1600);
  console.log(
    "Estimated search tokens",
    stats.rawToolTokens,
    stats.sentToolTokens,
  );
});
test("large prompts below new budget pass, grouped tools share a budget", async (t) => {
  const o = options(t, (n) =>
    n === 1
      ? json({
          tool_calls: Array.from({ length: 6 }, (_, i) => call(i, { b: i })),
        })
      : json({ content: "完成" }),
  );
  await run({
    ...o,
    input: "长".repeat(38000),
    invoke: async () => "记录".repeat(8000),
  });
  const stats = o.events.at(-1).stats;
  assert.equal(stats.trimmed, 6);
  assert.ok(stats.sentToolTokens <= 6000);
});
test("length finish keeps partial prose but never executes a truncated tool", async (t) => {
  const o = options(t, (n) =>
    stream([
      {
        choices: [
          {
            finish_reason: "length",
            delta:
              n === 1
                ? { content: "可见的部分" }
                : {
                    content: "准备调用",
                    tool_calls: [{ index: 0, ...call(1, {}) }],
                  },
          },
        ],
      },
    ]),
  );
  assert.match(await run(o), /可见的部分.*回复不完整/s);
  await assert.rejects(run({ ...o, invoke: () => assert.fail() }), /输出长度/);
  assert.equal(o.session.turns.length, 1);
});
test("long runs of short exchanges compact once and keep the latest complete turns", () => {
  const state = session(),
    stats = metrics();
  for (let i = 0; i < 81; i++)
    state.turns.push([
      { role: "user", content: "问" + i },
      { role: "assistant", content: "答" + i },
    ]);
  const result = fit(state, "system", [], [], stats);
  assert.equal(state.turns.length, 48);
  assert.equal(stats.compacted, 33);
  assert.match(state.excerpt, /答32/);
  assert.equal(result.at(-1).content, "答80");
});

test("completes a task beyond the previous round and call limits", async (t) => {
  const o = options(t, (n) =>
    n <= 24
      ? json({
          tool_calls: [1, 2, 3].map((i) => call(n * 3 + i, { b: n * 3 + i })),
        })
      : json({ content: "完成" }),
  );
  assert.equal(await run(o), "完成");
  assert.equal(o.events.at(-1).stats.tools, 72);
  assert.equal(o.requests.length, 25);
});

test("read-only progress continues and oscillating results stop the loop", async (t) => {
  const o = options(t, (n) => json({ tool_calls: [call(n, { b: 1 })] }));
  const results = ["pending", "active", "pending"];
  let executions = 0;
  await assert.rejects(
    run({ ...o, invoke: async () => results[executions++] }),
    /工具循环/,
  );
  assert.equal(executions, 3);
  assert.equal(o.requests.length, 4);
});

test("the round cap still allows the model to answer after the final tool round", async (t) => {
  const o = options(t, (n) =>
    json(n <= 60 ? { tool_calls: [call(n, { b: n })] } : { content: "完毕" }),
  );
  assert.equal(await run(o), "完毕");
  assert.equal(o.events.at(-1).stats.tools, 60);
});

test("long tool results support keyword search and paging without repeating the source call", async (t) => {
  const { DocumentCache } = await import("../src/documents.ts");
  const cache = new DocumentCache();
  const text = "首段。".repeat(2200) + "唯一关键字：发布已完成。";
  let opened = 0;
  const o = options(t, (n, request) => {
    assert.match(request.messages[0].content, /宽 320，可视高 540/);
    if (n === 1) return json({ tool_calls: [call(1, { b: 1 })] });
    const payload = JSON.parse(request.messages.at(-1).content);
    if (n === 2) {
      assert.ok(payload.documentId);
      assert.ok(request.messages.at(-1).content.length < 650);
      return json({
        tool_calls: [
          {
            id: "cache-search",
            type: "function",
            function: {
              name: "read_cached_document",
              arguments: JSON.stringify({
                id: payload.documentId,
                query: "唯一关键字",
              }),
            },
          },
          {
            id: "cache-page",
            type: "function",
            function: {
              name: "read_cached_document",
              arguments: JSON.stringify({
                id: payload.documentId,
                offset: 6000,
              }),
            },
          },
        ],
      });
    }
    const results = request.messages
      .slice(-2)
      .map((m) => JSON.parse(m.content));
    assert.match(results[0].matches[0].text, /发布已完成/);
    assert.match(results[1].text, /发布已完成/);
    return json({ content: "已读取" });
  });
  assert.equal(
    await run({
      ...o,
      viewport: () => ({ width: 320, height: 540 }),
      documents: cache,
      invoke: async () => {
        opened++;
        return JSON.stringify({ content: [{ type: "text", text }] });
      },
    }),
    "已读取",
  );
  assert.equal(opened, 1);
  const [{ id }] = cache.entries();
  cache.clear();
  assert.match(cache.read({ id }).error, /已清理/);
});

test("i18n supports switching between zh and en with complete keys", async () => {
  const { messages, setCurrentLocale, getLocale, getMessages, resolveLocale } =
    await import("../src/i18n.ts");
  assert.deepEqual(
    Object.keys(messages.zh).sort(),
    Object.keys(messages.en).sort(),
  );
  setCurrentLocale("en");
  assert.equal(getLocale(), "en");
  assert.equal(getMessages().tabChat, "Chat");
  assert.equal(resolveLocale("en"), "en");
  assert.equal(resolveLocale("zh"), "zh");
  setCurrentLocale("zh");
  assert.equal(getLocale(), "zh");
  assert.equal(getMessages().tabChat, "对话");
});
