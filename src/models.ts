import { getLocale } from "./i18n.ts";

export const labels = {
  official: "DeepSeek 官方",
  custom: "自定义",
};
export type Provider = keyof typeof labels;

export function providerLabel(provider: Provider, locale = getLocale()) {
  if (locale === "en") {
    return provider === "custom" ? "Custom" : "DeepSeek Official";
  }
  return labels[provider];
}

const builtIn: Record<
  Exclude<Provider, "custom">,
  { endpoint: string; id: string; name: string }
> = {
  official: {
    endpoint: "https://api.deepseek.com/chat/completions",
    id: "deepseek-v4-flash",
    name: "DeepSeek Flash",
  },
};

export type CustomModel = { baseUrl: string; model: string };

export function normalizeBaseUrl(value: string) {
  const en = getLocale() === "en";
  let url: URL;
  try {
    url = new URL(value.trim());
  } catch {
    throw Error(
      en
        ? "Please enter a full Base URL, e.g. https://api.example.com/v1"
        : "请输入完整的 Base URL，例如 https://api.example.com/v1",
    );
  }
  const local =
    url.hostname === "localhost" ||
    url.hostname.endsWith(".localhost") ||
    url.hostname === "127.0.0.1" ||
    url.hostname === "[::1]";
  if (
    (url.protocol !== "https:" && !(local && url.protocol === "http:")) ||
    url.username ||
    url.password ||
    url.search ||
    url.hash
  ) {
    throw Error(
      en
        ? "Base URL must use HTTPS (HTTP allowed for localhost) without credentials, query, or hash"
        : "Base URL 须使用 HTTPS（本机可用 HTTP），且不能包含凭据、查询参数或片段",
    );
  }
  return url.href.replace(/\/+$/, "");
}

export function resolveModel(provider: Provider, custom?: CustomModel) {
  if (provider !== "custom") return builtIn[provider];
  if (!custom?.baseUrl || !custom.model.trim())
    throw Error(
      getLocale() === "en"
        ? "Please enter both Base URL and Model ID"
        : "请填写 Base URL 和模型 ID",
    );
  const base = normalizeBaseUrl(custom.baseUrl);
  return {
    endpoint: base.endsWith("/chat/completions")
      ? base
      : base + "/chat/completions",
    id: custom.model.trim(),
    name: custom.model.trim(),
  };
}

export function customDestination(custom: CustomModel) {
  if (!custom.baseUrl || !custom.model) return undefined;
  const model = resolveModel("custom", custom);
  return JSON.stringify([model.endpoint, model.id]);
}
