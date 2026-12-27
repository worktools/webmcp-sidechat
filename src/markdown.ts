import { marked, type Token, type Tokens } from "marked";
import { z } from "zod";
import { getMessages } from "./i18n.ts";

const label = z.string().trim().min(1).max(100);
const value = z.union([z.string().max(240), z.number()]);
const item = z.object({ label, value });
const description = z.string().max(400).optional();
const percent = z.number().min(0).max(100);

const metricSchema = z.object({
  title: label,
  value,
  suffix: z.string().max(32).optional(),
  percent: percent.optional(),
});

const legoBlockSchema = z.discriminatedUnion("type", [
  z.object({ type: z.literal("Statistic"), props: metricSchema }),
  z.object({ type: z.literal("Progress"), props: z.object({ percent }) }),
  z.object({
    type: z.literal("MetricGrid"),
    props: z.object({
      items: z.array(item.extend({ description })).min(1).max(8),
    }),
  }),
  z.object({
    type: z.literal("Descriptions"),
    props: z.object({
      title: label.optional(),
      items: z.array(item).min(1).max(12),
    }),
  }),
  z.object({
    type: z.literal("Alert"),
    props: z.object({
      type: z.enum(["info", "success", "warning", "error"]).optional(),
      title: label,
      description,
    }),
  }),
  z.object({
    type: z.literal("Steps"),
    props: z.object({
      current: z.number().int().min(0).max(10).default(0),
      items: z
        .array(z.object({ title: label, description }))
        .min(1)
        .max(10),
    }),
  }),
]);

export type LegoBlock = z.infer<typeof legoBlockSchema>;

export type InlineNode =
  | { type: "text"; text: string }
  | { type: "strong"; children: InlineNode[] }
  | { type: "em"; children: InlineNode[] }
  | { type: "del"; children: InlineNode[] }
  | { type: "codespan"; text: string }
  | { type: "br" }
  | { type: "link"; href: string; children: InlineNode[] };

export type BlockNode =
  | { type: "heading"; depth: number; children: InlineNode[] }
  | { type: "paragraph"; children: InlineNode[] }
  | { type: "blockquote"; children: BlockNode[] }
  | {
      type: "list";
      ordered: boolean;
      taskList: boolean;
      items: { checked?: boolean; children: BlockNode[] }[];
    }
  | {
      type: "table";
      header: InlineNode[][];
      rows: InlineNode[][][];
    }
  | { type: "code"; text: string; lang: string }
  | { type: "lego"; blocks: LegoBlock[] }
  | { type: "lego-loading"; text: string }
  | { type: "hr" };

export function parseLegoBlocks(raw: string): LegoBlock[] | null {
  try {
    if (raw.length > 16000) return null;
    const data = JSON.parse(raw);
    if (Array.isArray(data)) {
      return z.array(legoBlockSchema).min(1).max(5).parse(data);
    }
    if (data && typeof data === "object" && "type" in data) {
      return [legoBlockSchema.parse(data)];
    }
    return [{ type: "Statistic", props: metricSchema.parse(data) }];
  } catch {
    return null;
  }
}

function unescapeHtml(text: string): string {
  return text
    .replace(/&amp;/g, "&")
    .replace(/&lt;/g, "<")
    .replace(/&gt;/g, ">")
    .replace(/&quot;/g, '"')
    .replace(/&#39;/g, "'");
}

function convertInline(tokens?: Token[]): InlineNode[] {
  if (!tokens?.length) return [];
  const out: InlineNode[] = [];
  for (const token of tokens) {
    switch (token.type) {
      case "text": {
        const t = token as Tokens.Text;
        if (t.tokens?.length) {
          out.push(...convertInline(t.tokens));
        } else {
          out.push({ type: "text", text: unescapeHtml(t.text) });
        }
        break;
      }
      case "escape":
        out.push({ type: "text", text: unescapeHtml((token as Tokens.Escape).text) });
        break;
      case "strong":
        out.push({
          type: "strong",
          children: convertInline((token as Tokens.Strong).tokens),
        });
        break;
      case "em":
        out.push({
          type: "em",
          children: convertInline((token as Tokens.Em).tokens),
        });
        break;
      case "del":
        out.push({
          type: "del",
          children: convertInline((token as Tokens.Del).tokens),
        });
        break;
      case "codespan":
        out.push({
          type: "codespan",
          text: unescapeHtml((token as Tokens.Codespan).text),
        });
        break;
      case "br":
        out.push({ type: "br" });
        break;
      case "link": {
        const link = token as Tokens.Link;
        const children = convertInline(link.tokens);
        if (link.href && /^https?:\/\//i.test(link.href)) {
          out.push({ type: "link", href: link.href, children });
        } else {
          out.push(...children);
        }
        break;
      }
      case "image": {
        // External images only show alt text for privacy and security.
        const img = token as Tokens.Image;
        if (img.text) out.push({ type: "text", text: img.text });
        break;
      }
      case "html":
        out.push({ type: "text", text: (token as Tokens.HTML).raw });
        break;
      default:
        if ("raw" in token && typeof token.raw === "string") {
          out.push({ type: "text", text: token.raw });
        }
        break;
    }
  }
  return out;
}

function isUnclosedLegoFence(raw: string): boolean {
  const lines = raw.trimEnd().split(/\r?\n/);
  if (lines.length < 2) return true;
  const last = lines[lines.length - 1];
  return !/^(?:`{3,}|~{3,})\s*$/.test(last);
}

function convertBlocks(tokens: Token[], streaming: boolean): BlockNode[] {
  const out: BlockNode[] = [];
  for (const token of tokens) {
    switch (token.type) {
      case "space":
        break;
      case "heading": {
        const h = token as Tokens.Heading;
        out.push({
          type: "heading",
          depth: Math.min(4, Math.max(1, h.depth)),
          children: convertInline(h.tokens),
        });
        break;
      }
      case "paragraph": {
        const p = token as Tokens.Paragraph;
        out.push({ type: "paragraph", children: convertInline(p.tokens) });
        break;
      }
      case "text": {
        const t = token as Tokens.Text;
        out.push({
          type: "paragraph",
          children: t.tokens?.length
            ? convertInline(t.tokens)
            : [{ type: "text", text: unescapeHtml(t.text) }],
        });
        break;
      }
      case "blockquote": {
        const bq = token as Tokens.Blockquote;
        out.push({
          type: "blockquote",
          children: convertBlocks(bq.tokens, streaming),
        });
        break;
      }
      case "list": {
        const list = token as Tokens.List;
        const taskList = list.items.some((item) => item.task);
        out.push({
          type: "list",
          ordered: list.ordered,
          taskList,
          items: list.items.map((item) => ({
            checked: item.task ? Boolean(item.checked) : undefined,
            children: convertBlocks(item.tokens, streaming),
          })),
        });
        break;
      }
      case "table": {
        const table = token as Tokens.Table;
        out.push({
          type: "table",
          header: table.header.map((cell) => convertInline(cell.tokens)),
          rows: table.rows.map((row) =>
            row.map((cell) => convertInline(cell.tokens)),
          ),
        });
        break;
      }
      case "code": {
        const code = token as Tokens.Code;
        const lang = (code.lang || "").trim();
        if (lang === "lego") {
          if (streaming && isUnclosedLegoFence(code.raw)) {
            out.push({ type: "lego-loading", text: getMessages().generatingCard });
          } else {
            const blocks = parseLegoBlocks(code.text);
            if (blocks) {
              out.push({ type: "lego", blocks });
            } else {
              out.push({ type: "code", text: code.text, lang });
            }
          }
        } else {
          out.push({ type: "code", text: code.text, lang });
        }
        break;
      }
      case "hr":
        out.push({ type: "hr" });
        break;
      case "html":
        out.push({
          type: "paragraph",
          children: [{ type: "text", text: (token as Tokens.HTML).raw }],
        });
        break;
      default:
        break;
    }
  }
  return out;
}

export function parseMarkdown(text: string, streaming = false): BlockNode[] {
  const tokens = marked.lexer(text, { gfm: true, breaks: false });
  return convertBlocks(tokens, streaming);
}
