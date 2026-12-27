import { getLocale } from "./i18n.ts";

const maxCharacters = 2_000_000;
const lifetime = 20 * 60_000;
const sliceSize = 2400;

type DocumentEntry = {
  id: string;
  source: string;
  text: string;
  expires: number;
};

function readableText(raw: string) {
  try {
    const data = JSON.parse(raw);
    if (typeof data === "string") return data;
    const parts = data?.content;
    if (
      Array.isArray(parts) &&
      parts.length &&
      parts.every(
        (part) => part?.type === "text" && typeof part.text === "string",
      )
    )
      return parts.map((part) => part.text).join("\n\n");
  } catch {
    // Plain text also supports slicing and search.
  }
  return raw;
}

export class DocumentCache {
  private documents = new Map<string, DocumentEntry>();

  clear() {
    this.documents.clear();
  }

  entries() {
    for (const [id, document] of this.documents)
      if (document.expires <= Date.now()) this.documents.delete(id);
    return [...this.documents.values()];
  }

  store(source: string, raw: string) {
    const text = readableText(raw);
    if (text.length > maxCharacters) return undefined;
    const entries = this.entries();
    const identical = entries.find(
      (entry) => entry.source === source && entry.text === text,
    );
    if (identical) return identical;
    let size = entries.reduce(
      (sum, entry) => sum + entry.text.length,
      text.length,
    );
    for (const entry of entries) {
      if (size <= maxCharacters && this.documents.size < 8) break;
      this.documents.delete(entry.id);
      size -= entry.text.length;
    }
    const document = {
      id: crypto.randomUUID(),
      source,
      text,
      expires: Date.now() + lifetime,
    };
    this.documents.set(document.id, document);
    return document;
  }

  read(args: { id?: unknown; offset?: unknown; query?: unknown }) {
    const en = getLocale() === "en";
    const document = this.entries().find((entry) => entry.id === args.id);
    if (!document)
      return {
        error: en
          ? "Local document was cleared or does not exist"
          : "本地文档已清理或不存在",
      };
    const { text } = document;
    const offset = args.offset ?? 0;
    if (
      typeof offset !== "number" ||
      !Number.isSafeInteger(offset) ||
      offset < 0
    )
      return {
        error: en
          ? "offset must be a non-negative integer"
          : "offset 必须是非负整数",
      };
    if (args.query !== undefined) {
      if (
        typeof args.query !== "string" ||
        !args.query.trim() ||
        args.query.length > 120
      )
        return {
          error: en ? "query must be 1–120 characters" : "关键词须为 1–120 字符",
        };
      const matches = [];
      let next = Math.min(text.length, offset);
      while (matches.length < 5 && next < text.length) {
        const match = text.indexOf(args.query, next);
        if (match < 0) {
          next = text.length;
          break;
        }
        matches.push({
          offset: match,
          text: text.slice(
            Math.max(0, match - 100),
            match + args.query.length + 150,
          ),
        });
        next = match + args.query.length;
      }
      return {
        matches,
        nextOffset: next < text.length ? next : null,
        total: text.length,
      };
    }
    const end = Math.min(offset + sliceSize, text.length);
    return {
      offset,
      text: text.slice(offset, end),
      nextOffset: end < text.length ? end : null,
      total: text.length,
    };
  }
}

export const readDocument = {
  name: "read_cached_document",
  description:
    "读取或搜索本轮/当前会话内已缓存的长工具结果，无需重新请求网页。用返回的 documentId，按 nextOffset 继续。query 为区分大小写的精确关键词。",
  annotations: { readOnlyHint: true },
  inputSchema: {
    type: "object",
    properties: {
      id: { type: "string" },
      offset: { type: "integer", minimum: 0 },
      query: { type: "string", maxLength: 120 },
    },
    required: ["id"],
  },
};
