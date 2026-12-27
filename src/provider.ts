import { getLocale } from "./i18n.ts";

export type Call = {
  id: string;
  type: "function";
  function: { name: string; arguments: string };
};
export type Reply = {
  role: "assistant";
  content: string | null;
  reasoning_content?: string;
  tool_calls?: Call[];
};
type Usage = {
  prompt_tokens?: number;
  completion_tokens?: number;
  prompt_cache_hit_tokens?: number;
  prompt_cache_miss_tokens?: number;
};
export function metrics() {
  return {
    requests: 0,
    retries: 0,
    tools: 0,
    reported: 0,
    input: 0,
    output: 0,
    cacheReports: 0,
    hit: 0,
    miss: 0,
    estimate: 0,
    compacted: 0,
    ms: 0,
    first: 0,
    trimmed: 0,
    rawToolTokens: 0,
    sentToolTokens: 0,
  };
}
export type Metrics = ReturnType<typeof metrics>;
function record(m: Metrics, u?: Usage) {
  if (!u) return;
  if (
    typeof u.prompt_tokens === "number" &&
    typeof u.completion_tokens === "number"
  ) {
    m.reported++;
    m.input += u.prompt_tokens;
    m.output += u.completion_tokens;
  }
  if (
    typeof u.prompt_cache_hit_tokens === "number" &&
    typeof u.prompt_cache_miss_tokens === "number"
  ) {
    m.cacheReports++;
    m.hit += u.prompt_cache_hit_tokens;
    m.miss += u.prompt_cache_miss_tokens;
  }
}
type Chunk = {
  error?: unknown;
  usage?: Usage;
  choices?: {
    finish_reason?: string;
    delta?: {
      content?: string;
      reasoning_content?: string;
      tool_calls?: {
        index: number;
        id?: string;
        function?: { name?: string; arguments?: string };
      }[];
    };
    message?: Reply;
  }[];
};
function partial(content: string) {
  return (
    content +
    (getLocale() === "en"
      ? '\n\n> Reached the model output length limit. The reply is incomplete. Send "continue" to keep generating.'
      : "\n\n> 已达到模型输出长度上限，回复不完整。可发送「继续」接着生成。")
  );
}
function check(reason?: string) {
  const en = getLocale() === "en";
  if (reason === "length")
    throw Error(
      en
        ? "Model reached output length limit. Narrow your prompt or generate in parts."
        : "模型达到输出长度上限，请缩小问题范围或分段生成",
    );
  if (reason && !["stop", "tool_calls"].includes(reason))
    throw Error((en ? "Model output incomplete · " : "模型输出未完成 · ") + reason);
}
async function decode(
  res: Response,
  m: Metrics,
  emit: (s: string) => void,
): Promise<Reply> {
  if (!res.headers.get("content-type")?.includes("text/event-stream")) {
    const data: Chunk = await res.json();
    record(m, data.usage);
    const choice = data.choices?.[0];
    if (!choice?.message)
      throw Error(
        getLocale() === "en"
          ? "Unexpected model response format"
          : "模型响应格式异常",
      );
    const { content, reasoning_content, tool_calls } = choice.message;
    if (
      choice.finish_reason === "length" &&
      content?.trim() &&
      !tool_calls?.length
    )
      return {
        role: "assistant",
        content: partial(content),
        reasoning_content,
      };
    check(choice.finish_reason);
    return {
      role: "assistant",
      content: content ?? null,
      reasoning_content,
      tool_calls,
    };
  }
  if (!res.body)
    throw Error(
      getLocale() === "en" ? "Model returned no data" : "模型没有返回数据",
    );
  const reader = res.body.pipeThrough(new TextDecoderStream()).getReader();
  const calls = new Map<number, Call>();
  let buffer = "",
    content = "",
    reasoning = "",
    truncated = false,
    done = false,
    usage: Usage | undefined;
  function event(raw: string) {
    const data = raw
      .split(/\r?\n/)
      .filter((l) => l.startsWith("data:"))
      .map((l) => l.slice(5).trim())
      .join("\n");
    if (!data) return;
    if (data === "[DONE]") {
      done = true;
      return;
    }
    const chunk: Chunk = JSON.parse(data);
    if (chunk.error)
      throw Error(
        getLocale() === "en" ? "Model stream returned an error" : "模型流返回错误",
      );
    usage = chunk.usage ?? usage;
    const choice = chunk.choices?.[0];
    if (choice?.finish_reason === "length") truncated = true;
    else check(choice?.finish_reason);
    const delta = choice?.delta;
    if (delta?.content) {
      content += delta.content;
      emit(content);
    }
    reasoning += delta?.reasoning_content ?? "";
    for (const part of delta?.tool_calls ?? []) {
      const call = calls.get(part.index) ?? {
        id: "",
        type: "function",
        function: { name: "", arguments: "" },
      };
      call.id += part.id ?? "";
      call.function.name += part.function?.name ?? "";
      call.function.arguments += part.function?.arguments ?? "";
      calls.set(part.index, call);
    }
  }
  try {
    while (!done) {
      const next = await reader.read();
      buffer += next.value ?? "";
      const frames = buffer.split(/\r?\n\r?\n/);
      buffer = frames.pop()!;
      for (const frame of frames) event(frame);
      if (next.done) {
        if (buffer.trim()) event(buffer);
        break;
      }
    }
  } finally {
    record(m, usage);
    void reader.cancel().catch(() => {});
  }
  if (!done)
    throw Error(
      getLocale() === "en"
        ? "Response stream interrupted; pending tool calls were not executed"
        : "响应流中断，未执行未完成的工具调用",
    );
  if (truncated) {
    if (calls.size || !content.trim()) check("length");
    content = partial(content);
  }
  return {
    role: "assistant",
    content: content || null,
    reasoning_content: reasoning || undefined,
    tool_calls: calls.size ? [...calls.values()] : undefined,
  };
}
function sleep(ms: number, signal: AbortSignal) {
  return new Promise<void>((resolve, reject) => {
    signal.throwIfAborted();
    const abort = () => {
      clearTimeout(timer);
      reject(signal.reason);
    };
    const timer = setTimeout(() => {
      signal.removeEventListener("abort", abort);
      resolve();
    }, ms);
    signal.addEventListener("abort", abort, { once: true });
  });
}
export async function complete(
  url: string,
  token: string,
  payload: object,
  transport: { stream: boolean },
  signal: AbortSignal,
  m: Metrics,
  status: (s: string) => void,
  emit: (s: string) => void,
) {
  let stream = transport.stream;
  const en = getLocale() === "en";
  for (let attempt = 0; ; attempt++) {
    signal.throwIfAborted();
    m.requests++;
    status((en ? "Requesting model · " : "正在请求模型 · ") + m.requests);
    const res = await fetch(url, {
      method: "POST",
      redirect: "error",
      credentials: "omit",
      headers: {
        "Content-Type": "application/json",
        Authorization: "Bearer " + token,
      },
      body: JSON.stringify({
        ...payload,
        stream,
        ...(stream ? { stream_options: { include_usage: true } } : {}),
      }),
      signal: AbortSignal.any([signal, AbortSignal.timeout(120000)]),
    });
    const contentType = res.headers.get("content-type")?.toLowerCase() ?? "";
    if (
      res.ok &&
      !/^(text\/plain|application\/octet-stream)\b/.test(contentType)
    ) {
      return decode(res, m, emit);
    }
    const error = await res.text();
    if (res.ok && /^\s*[{[]/.test(error)) {
      return decode(
        new Response(error, {
          headers: { "Content-Type": "application/json" },
        }),
        m,
        emit,
      );
    }
    if (
      attempt < 2 &&
      stream &&
      [400, 422].includes(res.status) &&
      /stream_options|streaming.{0,20}(unsupported|not supported)/i.test(error)
    ) {
      transport.stream = stream = false;
      m.retries++;
      continue;
    }
    if (attempt < 2 && [429, 502, 503, 504].includes(res.status)) {
      const retry = res.headers.get("Retry-After");
      const delay = retry
        ? Number.isFinite(Number(retry))
          ? Number(retry) * 1000
          : Date.parse(retry) - Date.now()
        : 500 * 2 ** attempt + Math.random() * 200;
      if (delay <= 15000) {
        m.retries++;
        status(en ? "Service busy, retrying…" : "服务繁忙，等待重试");
        await sleep(Math.max(0, delay), signal);
        continue;
      }
    }
    let message = error;
    try {
      const data = JSON.parse(error);
      const detail = data?.error?.message ?? data?.message ?? data?.error;
      if (typeof detail === "string") message = detail;
    } catch {
      // Gateways can return UTF-8 text with an application/octet-stream content type.
    }
    const detail = (
      token ? message.split(token).join(en ? "[redacted]" : "[已隐藏]") : message
    )
      .replace(/[\x00-\x08\x0b\x0c\x0e-\x1f\x7f]/g, "")
      .trim()
      .slice(0, 1200);
    const summary = /Invalid CORS request/i.test(error)
      ? en
        ? "Gateway rejected the Chrome extension origin. Check server CORS config or switch provider."
        : "网关拒绝了 Chrome 扩展来源，请检查服务端 CORS 配置或切换模型服务。"
      : ({
          401: en ? "Please check the API Key for this provider" : "请检查当前服务的 API Key",
          403: en ? "Access denied" : "无访问权限",
          429: en ? "Too many requests, please retry later" : "请求过于频繁，请稍后重试",
        }[res.status] ?? (en ? "Model request failed" : "模型请求失败"));
    throw Error(
      "HTTP " + res.status + " · " + summary + (detail ? "\n" + detail : ""),
    );
  }
}
