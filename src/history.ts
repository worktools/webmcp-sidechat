import type { Line, Provider } from "./agent";
import { session } from "./context";

export type ChatInfo = {
  id: string;
  provider: Provider;
  title: string;
  destination?: string;
  updated: number;
};
export const pageSize = 40;
export const recentLimit = pageSize * 3;
export type Chat = ChatInfo & { offset: number; lines: Line[]; draft: string };
export const blank = (provider: Provider, destination?: string): Chat => ({
  id: crypto.randomUUID(),
  provider,
  destination,
  title: "",
  updated: Date.now(),
  lines: [],
  offset: 0,
  draft: "",
});

// Only persist visible text. Tool payloads, hidden reasoning and permissions stay transient.
export function restore(lines: Line[]) {
  const state = session();
  let question: string | undefined;
  for (const line of lines.slice(-recentLimit)) {
    if (line.role === "user") question = line.content;
    if (line.role === "assistant" && question) {
      state.turns.push([
        { role: "user", content: question },
        { role: "assistant", content: line.content },
      ]);
      question = undefined;
    }
  }
  return state;
}
const stores = ["list", "lines", "draft", "state"];
let connection: Promise<IDBDatabase> | undefined;
function database() {
  return (connection ??= new Promise((resolve, reject) => {
    const req = indexedDB.open("sidechat-history", 1);
    req.onupgradeneeded = () =>
      stores.forEach((name) => req.result.createObjectStore(name));
    req.onsuccess = () => resolve(req.result);
    req.onerror = () => reject(req.error);
  }));
}
async function write(action: (tx: IDBTransaction) => void) {
  const db = await database();
  return new Promise<void>((resolve, reject) => {
    const tx = db.transaction(stores, "readwrite");
    tx.oncomplete = () => resolve();
    tx.onabort = () => reject(tx.error);
    action(tx);
  });
}
function read<T>(req: IDBRequest): Promise<T> {
  return new Promise((resolve, reject) => {
    req.onsuccess = () => resolve(req.result);
    req.onerror = () => reject(req.error);
  });
}
export async function listChats() {
  const db = await database();
  const list = await read<ChatInfo[]>(
    db.transaction("list").objectStore("list").getAll(),
  );
  return list.sort((a, b) => b.updated - a.updated);
}
// A string key holds the message count. Compound keys allow range reads
// without deserializing earlier messages. Version 0.4 stored a single array.
function range(id: string, start = 0, end = Number.MAX_SAFE_INTEGER) {
  return IDBKeyRange.bound([id, start], [id, end], false, true);
}
function readWindow(
  store: IDBObjectStore,
  id: string,
  start: number,
  end: number,
) {
  return read<Line[]>(store.getAll(range(id, start, end)));
}
export async function loadPage(id: string, start: number, end: number) {
  const db = await database();
  const store = db.transaction("lines").objectStore("lines");
  const meta = await read<number | Line[]>(store.get(id));
  if (Array.isArray(meta)) return meta.slice(start, end);
  return readWindow(store, id, start, end);
}
export async function loadChat(id?: string) {
  const db = await database();
  const key =
    id ??
    (await read<string | undefined>(
      db.transaction("state").objectStore("state").get("active"),
    ));
  if (!key) return;
  const tx = db.transaction(stores, "readwrite");
  const store = tx.objectStore("lines");
  const [info, meta, draft] = await Promise.all([
    read<ChatInfo | undefined>(tx.objectStore("list").get(key)),
    read<number | Line[] | undefined>(store.get(key)),
    read<string>(tx.objectStore("draft").get(key)),
  ]);
  if (!info) return;
  const count = Array.isArray(meta) ? meta.length : (meta ?? 0);
  const offset = Math.max(0, count - recentLimit);
  let lines: Line[];
  if (Array.isArray(meta)) {
    lines = meta.slice(offset);
    // Migrate atomically on first open. An aborted transaction preserves the old array.
    await new Promise<void>((resolve, reject) => {
      tx.oncomplete = () => resolve();
      tx.onabort = () => reject(tx.error);
      meta.forEach((line, index) => store.put(line, [key, index]));
      store.put(count, key);
    });
  } else {
    lines = count ? await readWindow(store, key, offset, count) : [];
  }
  return { ...info, offset, lines, draft: draft ?? "" };
}
export function saveChat(
  info: ChatInfo,
  lines: Line[],
  draft: string,
  offset: number,
  changed: boolean,
) {
  return write((tx) => {
    const { id } = info;
    tx.objectStore("state").put(id, "active");
    if (!lines.length && !offset && !draft.trim() && !info.title) {
      for (const name of ["list", "draft", "lines"])
        tx.objectStore(name).delete(id);
      return;
    }
    tx.objectStore("list").put(info, id);
    tx.objectStore("draft").put(draft, id);
    if (!changed) return;
    const store = tx.objectStore("lines");
    const request = store.get(id);
    request.onsuccess = () => {
      const count = request.result ?? 0;
      if (
        typeof count !== "number" ||
        count < offset ||
        count > offset + lines.length
      ) {
        tx.abort();
        return;
      }
      for (let i = count; i < offset + lines.length; i++)
        store.add(lines[i - offset], [id, i]);
      store.put(offset + lines.length, id);
    };
  });
}
export function removeChat(id: string) {
  return write((tx) => {
    tx.objectStore("lines").delete(range(id));
    for (const name of ["list", "draft", "lines"])
      tx.objectStore(name).delete(id);
  });
}
export function renameChat(info: ChatInfo, title: string) {
  return write((tx) => tx.objectStore("list").put({ ...info, title }, info.id));
}
