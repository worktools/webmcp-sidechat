# Privacy Policy / 隐私政策 — Sidechat · WebMCP

**Last Updated / 最后更新日期:** 2026-12-27

---

## English Version

### 1. Overview

**Sidechat · WebMCP** is an open-source Chrome Side Panel extension (Manifest V3) that lets you chat with AI models you configure and inspect or invoke WebMCP tools exposed by the current web page.

This extension does not operate developer backend servers or collect analytics or telemetry. When you submit a message, your messages and relevant context, which may include personal information, are sent to the AI provider you configure as described below. When you invoke a WebMCP tool, its arguments are provided to that page's tool.

### 2. Data Storage (Local Only)

All data persisted by the extension is stored strictly on your local device and is **never synced** to the cloud (`chrome.storage.sync` is not used):

1. **Settings & Credentials (`chrome.storage.local`)**
   - Stored data: Selected model provider (`official` DeepSeek or `custom`), per-provider API keys, custom Base URL and model ID, interface language preference (`auto` / `zh` / `en`), and WebMCP tool permission mode (`auto` / `ask` / `off`).
   - Access scope: Restricted to `TRUSTED_CONTEXTS` via `chrome.storage.local.setAccessLevel`. Stored locally in plaintext without additional encryption.
   - Removal: Save an empty API Key in Model Settings to remove the stored key.

2. **Chat History & Drafts (IndexedDB `sidechat-history`)**
   - Stored data: Session metadata (ID, title, provider, timestamp), visible chat messages (user prompts, assistant responses, notices, and brief tool call previews of up to 140 characters, which may contain the entire output for short tool results), and unsent input drafts.
   - Not persisted: Raw tool arguments, untruncated long tool outputs, hidden model reasoning (`reasoning_content`), per-call approval states, and runtime usage metrics are **never** written to IndexedDB.

3. **In-Memory Only (Ephemeral)**
   - Full protocol turn history, the Local Document Cache for oversized tool outputs (up to 8 entries / 2M characters, expiring after 20 minutes), and manual WebMCP debug logs (up to 20 entries) exist only in side panel memory and are cleared when switching pages/sessions, closing the side panel, or clicking clear.

### 3. Permissions Used

| Permission | Purpose |
| --- | --- |
| `sidePanel` | Renders the chat and WebMCP debugging interface in Chrome's side panel. |
| `storage` | Saves model settings, API keys, and tool permission preferences locally in `chrome.storage.local`. |
| `tabs` | Reads the active tab's hostname and listens for tab switches/updates to refresh the active page's WebMCP tool list. |
| `scripting` | Injects a minimal isolated-world script into the active HTTP/HTTPS tab's main document solely to discover WebMCP tool definitions (`document.modelContext` / `navigator.modelContext` / `navigator.modelContextTesting`) and execute user-triggered or authorized tool calls. It does **not** read general page content, cookies, form inputs, or cross-iframe content. |
| `http://*/*`, `https://*/*` | Enables WebMCP tool discovery/execution on standard HTTP/HTTPS pages you visit and allows direct requests to your configured AI model API endpoints. |

### 4. Data Transmission to Third-Party AI Providers

Only when you actively submit a message does the extension send requests directly from your browser to your chosen AI model endpoint (with `credentials: "omit"`, sending no browser cookies):

- **Built-in provider**: DeepSeek official API (`https://api.deepseek.com/chat/completions`).
- **Custom provider**: Any OpenAI Chat Completions-compatible endpoint you configure (HTTPS required for remote hosts; HTTP allowed only for `localhost`, `*.localhost`, `127.0.0.1`, or `[::1]`).

Request payloads may include:
- Your API Key (in the `Authorization: Bearer` header);
- Your messages and recent session context/excerpts;
- Side panel viewport dimensions (CSS pixels, for responsive layout hints);
- When WebMCP tools are enabled: up to 64 WebMCP tool definitions from the active page, cached document index metadata, and results of tools invoked during the conversation (trimmed or sliced).
- When WebMCP tools are disabled (`off`): raw tool definitions and tool protocol messages are omitted, and only text Q&A and early excerpts are sent (earlier assistant replies in the same chat may still contain information previously derived from tools).
- Manual tool executions in the WebMCP debug tab are **never** automatically sent to any AI model.

Your data sent to an AI provider is governed by that provider's own privacy policy.

### 5. User Control & Data Deletion

- **Tool execution control**: Switch between "Ask every time", "Auto-allow", or "Off" at any time.
- **Delete conversations**: Remove individual chats from the History panel.
- **Delete all local data**: Clear extension site data or uninstall the extension in Chrome to permanently delete all locally stored settings, API keys, and IndexedDB history.

### 6. Updates & Contact

This Privacy Policy will be updated if the extension's data handling changes. For questions or feedback, please open an issue in the project repository.
---

## 中文版

### 1. 概述

**Sidechat · WebMCP** 是一款开源的 Chrome 浏览器侧栏扩展（Manifest V3），用于在侧栏中与您自行配置的 AI 模型对话，并发现和调试当前网页提供的 WebMCP 工具。

本扩展不运营开发者后端服务器，也不收集分析或遥测数据。您提交消息时，消息和相关上下文（可能包含个人信息）会按下文所述发送至您配置的 AI 服务商。您调用 WebMCP 工具时，调用参数会提供给该网页的工具。

### 2. 数据收集与本地存储

本扩展仅在您的浏览器本地保存运行所必需的数据，所有数据均**不同步**至云端（不使用 `chrome.storage.sync`）：

1. **配置与凭据（`chrome.storage.local`）**
   - 存储内容：所选模型服务商（DeepSeek 官方或自定义）、各服务独立的 API Key、自定义服务的 Base URL 与模型 ID、界面语言偏好（`auto` / `zh` / `en`），以及 WebMCP 工具权限模式（自动允许 / 每次确认 / 关闭工具）。
   - 访问限制：通过 `chrome.storage.local.setAccessLevel({ accessLevel: "TRUSTED_CONTEXTS" })` 限制仅扩展受信任上下文可访问；数据以本机明文保存，不包含额外加密层。
   - 清除方式：在「模型设置」中将 API Key 留空并保存即可清除对应密钥。

2. **对话历史与草稿（IndexedDB `sidechat-history`）**
   - 存储内容：会话元数据（ID、标题、服务商、更新时间）、可见聊天记录（提问、回答、系统提示以及最长 140 字符的工具调用摘要，较短的工具结果可能完整包含在该摘要中）与未发送的输入框草稿。
   - 不持久化的数据：原始工具调用参数、未裁剪的长工具返回结果、模型隐藏推理过程（`reasoning_content`）、单次授权状态及运行统计信息**不会**写入 IndexedDB。

3. **仅内存暂存数据（关闭即清除）**
   - 完整协议上下文（含工具参数与结果）、过长工具结果的本地文档缓存（最多 8 份、上限 200 万字符、20 分钟自动过期）及 WebMCP 调试日志（最近 20 条）仅保存在侧栏内存中，切换网页/会话或关闭侧栏后自动清理，也可随时手动清空。

### 3. 权限使用说明

| 权限 | 用途说明 |
| --- | --- |
| `sidePanel` | 在浏览器侧栏中展示对话界面与 WebMCP 工具调试面板。 |
| `storage` | 在本机 `chrome.storage.local` 中保存模型配置、API Key 及工具权限偏好。 |
| `tabs` | 获取当前活动标签页的 URL 主机名，并监听标签页切换与更新以刷新当前页面的 WebMCP 工具列表。 |
| `scripting` | 向当前活动 HTTP/HTTPS 标签页的主文档注入最小化隔离世界脚本，仅用于读取 WebMCP 工具定义（`document.modelContext` / `navigator.modelContext` / `navigator.modelContextTesting`）及执行用户触发或授权的工具调用。**不读取**网页正文内容、Cookie、表单数据或跨 iframe 内容。 |
| `http://*/*`、`https://*/*` | 用于在您访问的普通 HTTP/HTTPS 网页上自动探测和调用 WebMCP 工具，以及向您配置的 AI 模型接口发起请求。 |

### 4. 向第三方服务的数据传输

仅当您主动发送聊天消息时，本扩展才会直接从您的浏览器向您配置的 AI 模型接口发起请求（不携带浏览器 Cookie，`credentials: "omit"`）：

- **默认内置接口**：DeepSeek 官方 API（`https://api.deepseek.com/chat/completions`）。
- **自定义接口**：您在设置中填写的兼容 OpenAI Chat Completions 协议的服务地址（远端强制 HTTPS，本机回环地址 `localhost` / `*.localhost` / `127.0.0.1` / `[::1]` 支持 HTTP）。

请求中可能包含的数据：
- 您填写的 API Key（置于 `Authorization: Bearer` 请求头）；
- 您输入的提问及当前会话的上下文摘录/历史；
- 侧栏消息区域的像素宽高（用于适配排版）；
- 当 WebMCP 工具处于开启状态时：当前页面暴露的 WebMCP 工具定义（按名称排序前 64 个）、本地文档缓存索引元数据及对话中实际调用的工具返回结果（超长结果经裁剪或分段读取）。
- 当工具处于「关闭」状态时：不发送工具定义和原始工具协议消息，仅发送纯文本问答与早期摘录（同一会话中先前的模型回答仍可能包含此前工具提供的信息）。
- 在 WebMCP 调试页签中手动执行工具的结果**不会**自动发送给任何 AI 模型。

第三方模型服务商对您请求数据的处理受其各自隐私政策约束（例如 DeepSeek 隐私政策或您自定义服务商的隐私条款）。

### 5. 用户控制与数据删除

- **控制工具调用**：您可以随时在输入框旁切换 WebMCP 权限为「每次确认」、「自动允许」或「关闭工具」。
- **删除聊天记录**：可在侧栏「历史会话」中删除单条会话。
- **清除全部本地数据**：在 Chrome 扩展管理页清除扩展数据或卸载本扩展，即可彻底删除所有本地保存的配置、API Key 与 IndexedDB 对话记录。

### 6. 政策更新与联系方式

如扩展功能或数据处理方式发生重大变更，本隐私政策将同步更新。如有疑问或反馈，请通过项目代码仓库提交 Issue。

---

