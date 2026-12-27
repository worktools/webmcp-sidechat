export type Locale = "zh" | "en";
export type LocalePref = "auto" | Locale;

export function detectLocale(): Locale {
  if (typeof chrome !== "undefined" && chrome.i18n?.getUILanguage) {
    const ui = chrome.i18n.getUILanguage();
    if (ui) return ui.toLowerCase().startsWith("zh") ? "zh" : "en";
  }
  if (typeof window !== "undefined" && typeof navigator !== "undefined") {
    const raw = navigator.language || navigator.languages?.[0] || "en";
    return raw.toLowerCase().startsWith("zh") ? "zh" : "en";
  }
  return "zh";
}

export function resolveLocale(pref: LocalePref): Locale {
  return pref === "auto" ? detectLocale() : pref;
}

export function sanitizeLocalePref(value: unknown): LocalePref {
  return value === "zh" || value === "en" || value === "auto" ? value : "auto";
}

let currentLocale: Locale = detectLocale();

export function getLocale(): Locale {
  return currentLocale;
}

export function setCurrentLocale(locale: Locale) {
  currentLocale = locale;
  if (typeof document !== "undefined" && document.documentElement) {
    document.documentElement.lang = locale === "zh" ? "zh-CN" : "en";
  }
}

export const messages = {
  zh: {
    // Common
    close: "关闭",
    cancel: "取消",
    clear: "清空",
    save: "保存设置",
    send: "发送",
    stop: "停止",
    loadingSession: "正在恢复会话…",
    processing: "正在处理…",
    generatingCard: "正在生成卡片…",
    emptyResult: "（空结果）",
    notProvided: "未提供",

    // Toolbar & Language Switcher
    tabChat: "对话",
    tabWebmcp: "WebMCP ",
    btnHistory: "历史会话",
    btnNewChat: "新对话",
    btnSettings: "模型设置",
    langToggleLabel: "EN",
    langToggleTitle: "Switch to English",
    langLabel: "界面语言",
    langAuto: "自动检测",
    langZh: "中文",
    langEn: "English",

    // Welcome & Suggestions
    welcomeTitle: "今天想做什么？",
    welcomeLine1Prefix: "与 ",
    welcomeLine1Suffix: " 对话，或通过 WebMCP",
    welcomeLine2: "调用当前页面的工具。",
    btnConfigureModel: "配置模型",
    suggestPageToolsPrompt: "介绍当前页面可用的工具和使用示例",
    suggestPageToolsLabel: "这个页面能做什么？",
    suggestExplainPrompt: "用简单的例子解释 WebMCP",
    suggestExplainLabel: "用例子解释 WebMCP",
    suggestInspectTools: "检查页面工具",

    // Alerts & Navigation
    destChangedTitle: "此会话绑定了其他自定义地址或模型",
    destChangedDesc: "请恢复原配置，或新建会话后继续。",
    olderPrefix: "查看更早的消息（还有 ",
    olderSuffix: " 条）",
    btnAnswerStart: "回复开头",
    btnAnswerStartTitle: "跳到当前回复开头",
    btnNextPage: "下一页",
    btnLatest: "回到最新",

    // Approval
    approvalPrefix: "允许调用 ",
    approvalSuffix: "？",
    approvalHintPrefix: "将在 ",
    approvalHintMid: " 执行，并把结果发给 ",
    approvalHintSuffix: " 服务。",
    btnReject: "拒绝",
    btnAllowOnce: "允许一次",

    // Composer & Controls
    composerPlaceholder: "输入消息，Shift + Enter 换行",
    composerTitle: "在开头按 ↑ 回看提问，↓ 返回草稿",
    autoHintPrefix: "本页工具将自动执行，结果会发送至 ",
    autoHintSuffix: "。",
    btnCache: "本地文档缓存",
    permAriaLabel: "WebMCP 工具权限",
    permTitleDefault: "当前页面的 WebMCP 工具权限",
    permAsk: "每次确认",
    permAuto: "自动允许",
    permOff: "关闭工具",

    // Settings Dialog
    settingsTitle: "模型设置",
    providerOfficial: "DeepSeek 官方",
    providerCustom: "自定义",
    providerOfficialShort: "官方 · Flash",
    providerOfficialTag: "官方",
    providerCustomModelFallback: "自定义模型",
    tagRecommended: "推荐",
    officialDirectDesc: " 官方直连接口",
    customApiDesc: "支持 OpenAI 兼容的 Chat Completions 接口。模型 ID 由服务商提供。",
    labelBaseUrl: "Base URL",
    labelModelId: "模型 ID",
    placeholderModelId: "例如 qwen-plus",
    labelApiKey: "API Key",
    labelAccessToken: "访问 Token",
    placeholderDeepSeekKey: "输入 DeepSeek API Key",
    placeholderCustomKey: "输入 API Key",
    settingsKeyNote:
      "API Key 按服务分别保存在本机扩展存储中，留空保存可删除。切换服务后开启新对话，原会话可从历史恢复。",
    settingsToolNote:
      "发送消息时会附带当前页工具定义。调用后，工具结果将发给所选服务。请注意确认页面数据是否适合发送给所选模型。",

    // History Dialog
    historyTitle: "历史会话",
    historySearchPlaceholder: "搜索会话标题",
    historyError: "无法读写本地历史，请检查存储空间。",
    historyNote: "仅保存在本机。恢复会话时将使用原来的模型服务。",
    historyEmpty: "还没有历史会话",
    historyNoMatch: "没有匹配的会话",
    historyTitleAria: "会话标题",
    historySaveTitle: "保存标题",
    historyDeletePrefix: "永久删除「",
    historyDeleteSuffix: "」？",
    historyConfirmDelete: "确认删除",
    historyRename: "重命名",
    historyDelete: "删除会话",
    historyCurrentSuffix: " · 当前",
    historyMorePrefix: "更多会话（还有 ",
    historyMoreSuffix: " 个）",
    unsentDraft: "未发送的草稿",

    // Debug Panel
    debugPageTools: "页面工具",
    debugRefreshTitle: "重新检测",
    debugAutoDetectSuffix: " 自动检测",
    debugNoTools: "当前页面尚未注册工具，注册后会自动显示。",
    debugManualWarn: "手动执行会直接操作网页，结果仅在本地显示。",
    debugLogsPrefix: "调用记录 · ",
    debugNoLogs: "本页还没有调用记录",
    debugViewSchema: "查看 Schema ",
    debugArgsJson: "参数 · JSON",
    debugRunning: "执行中…",
    debugRunInPage: "在页面执行",
    debugLogDone: "完成",
    debugLogFailed: "失败",

    // Cache Dialog
    cacheTitle: "本地文档缓存",
    cacheCloseTitle: "关闭缓存面板",
    cacheNote: "仅存在当前侧栏内存中。切换网页或会话时清理，单条缓存最多保留 20 分钟。",
    cacheEmpty: "暂无缓存",
    cacheClearBtn: "清空缓存",
    cacheCharsSuffix: " 字符",
    cachePrevSlice: "上一段",
    cacheNextSlice: "下一段",

    // Stats
    statsTaskPrefix: "本次任务 · ",
    statsReqUnit: " 次请求 · ",
    statsSecUnit: " 秒",
    statsToolsPrefix: "工具 ",
    statsToolsMid: " 次 · 重试 ",
    statsRetrySuffix: " 次",
    statsFirstTokenPrefix: " · 首段文本 ",
    statsInputTokens: "输入 Token",
    statsOutputTokens: "输出 Token",
    statsUsagePrefix: "用量上报 ",
    statsUsageSuffix: " 次",
    statsCacheHitPrefix: "缓存命中率 ",
    statsCacheReportsOpen: "（",
    statsCacheReportsClose: " 次上报）",
    statsHitPrefix: "命中 ",
    statsMissMid: " · 未命中 ",
    statsTokenSuffix: " Token",
    statsEstimatePrefix: "最近输入估算 ",
    statsCompactPrefix: "压缩 ",
    statsCompactMid: " 轮 · 裁剪 ",
    statsTrimSuffix: " 条结果",
    statsToolEstPrefix: "工具结果估算 ",

    // Connection status & errors
    hostDetecting: "正在检测",
    hostBrowserPage: "浏览器页面",
    hostDetectFailed: "无法检测",
    statusConnectedToolsPrefix: "已连接 · ",
    statusConnectedToolsSuffix: " 个工具",
    statusConnectedNoTools: "已连接 · 暂无工具",
    statusDisconnected: "未连接",
    errLoadHistory: "无法加载本地历史。",
    errInitFailed: "初始化失败，请重新打开侧栏。",
    errSaveLocal: "本地保存失败，请检查存储空间。",
    errPageChangedStop: "页面已变化，已停止当前工具任务。",
    errReadRecall: "读取历史提问失败，请重试。",
    errSavePerm: "无法保存工具权限设置。",
    errToolsOffStop: "已关闭工具，当前任务已停止",
    errDestChanged: "此会话使用其他自定义地址或模型。请恢复原配置，或新建会话后继续。",
    errToolsDisabled: "工具已关闭",
    errToolCanceled: "已取消工具调用",
    errToolCallFailedSuffix: " 调用失败",
    errReadHistoryPage: "读取历史消息失败，请重试。",
    errRestoreChat: "无法恢复会话，请重新打开历史列表。",
    toolCalledPrefix: "已调用 ",
  },
  en: {
    // Common
    close: "Close",
    cancel: "Cancel",
    clear: "Clear",
    save: "Save settings",
    send: "Send",
    stop: "Stop",
    loadingSession: "Restoring session…",
    processing: "Processing…",
    generatingCard: "Generating card…",
    emptyResult: "(empty result)",
    notProvided: "N/A",

    // Toolbar & Language Switcher
    tabChat: "Chat",
    tabWebmcp: "WebMCP ",
    btnHistory: "History",
    btnNewChat: "New chat",
    btnSettings: "Model settings",
    langToggleLabel: "中",
    langToggleTitle: "切换到中文",
    langLabel: "Interface Language",
    langAuto: "Auto-detect",
    langZh: "中文",
    langEn: "English",

    // Welcome & Suggestions
    welcomeTitle: "What can I help with?",
    welcomeLine1Prefix: "Chat with ",
    welcomeLine1Suffix: ", or use WebMCP to",
    welcomeLine2: "invoke tools on the current page.",
    btnConfigureModel: "Configure model",
    suggestPageToolsPrompt: "Introduce the available tools on this page with usage examples",
    suggestPageToolsLabel: "What can this page do?",
    suggestExplainPrompt: "Explain WebMCP with a simple example",
    suggestExplainLabel: "Explain WebMCP with an example",
    suggestInspectTools: "Inspect page tools",

    // Alerts & Navigation
    destChangedTitle: "This chat is bound to a different custom endpoint or model",
    destChangedDesc: "Restore the original config or start a new chat to continue.",
    olderPrefix: "View older messages (",
    olderSuffix: " more)",
    btnAnswerStart: "Top of reply",
    btnAnswerStartTitle: "Jump to the start of the current reply",
    btnNextPage: "Next page",
    btnLatest: "Back to latest",

    // Approval
    approvalPrefix: "Allow calling ",
    approvalSuffix: "?",
    approvalHintPrefix: "Will run on ",
    approvalHintMid: " and send the result to ",
    approvalHintSuffix: ".",
    btnReject: "Deny",
    btnAllowOnce: "Allow once",

    // Composer & Controls
    composerPlaceholder: "Type a message, Shift + Enter for newline",
    composerTitle: "Press ↑ at start for previous prompts, ↓ to return to draft",
    autoHintPrefix: "Page tools will run automatically and send results to ",
    autoHintSuffix: ".",
    btnCache: "Local document cache",
    permAriaLabel: "WebMCP tool permission",
    permTitleDefault: "WebMCP tool permission for the current page",
    permAsk: "Ask each time",
    permAuto: "Auto-allow",
    permOff: "Tools off",

    // Settings Dialog
    settingsTitle: "Model Settings",
    providerOfficial: "DeepSeek Official",
    providerCustom: "Custom",
    providerOfficialShort: "Official · Flash",
    providerOfficialTag: "Official",
    providerCustomModelFallback: "Custom model",
    tagRecommended: "Recommended",
    officialDirectDesc: " Direct official endpoint",
    customApiDesc: "Supports OpenAI-compatible Chat Completions API. Model ID is provided by your provider.",
    labelBaseUrl: "Base URL",
    labelModelId: "Model ID",
    placeholderModelId: "e.g. gpt-4o-mini or qwen-plus",
    labelApiKey: "API Key",
    labelAccessToken: "Access Token",
    placeholderDeepSeekKey: "Enter DeepSeek API Key",
    placeholderCustomKey: "Enter API Key",
    settingsKeyNote:
      "API keys are stored locally per provider in extension storage. Save empty to clear. Switching providers starts a new chat; previous chats remain in History.",
    settingsToolNote:
      "Active page tool definitions are included when sending messages, and tool results are sent to the selected provider. Make sure page data is appropriate for your chosen model.",

    // History Dialog
    historyTitle: "Chat History",
    historySearchPlaceholder: "Search chat titles",
    historyError: "Unable to read/write local history. Please check storage space.",
    historyNote: "Stored locally only. Restoring a chat uses its original model provider.",
    historyEmpty: "No chat history yet",
    historyNoMatch: "No matching chats",
    historyTitleAria: "Chat title",
    historySaveTitle: "Save title",
    historyDeletePrefix: 'Permanently delete "',
    historyDeleteSuffix: '"?',
    historyConfirmDelete: "Delete",
    historyRename: "Rename",
    historyDelete: "Delete chat",
    historyCurrentSuffix: " · Current",
    historyMorePrefix: "More chats (",
    historyMoreSuffix: " more)",
    unsentDraft: "Unsent draft",

    // Debug Panel
    debugPageTools: "Page Tools",
    debugRefreshTitle: "Re-detect",
    debugAutoDetectSuffix: " auto-detected",
    debugNoTools: "No tools registered on this page yet. They will appear automatically once registered.",
    debugManualWarn: "Manual execution acts directly on the webpage; results stay local.",
    debugLogsPrefix: "Call logs · ",
    debugNoLogs: "No call logs on this page yet",
    debugViewSchema: "View Schema ",
    debugArgsJson: "Arguments · JSON",
    debugRunning: "Running…",
    debugRunInPage: "Run on page",
    debugLogDone: "Done",
    debugLogFailed: "Failed",

    // Cache Dialog
    cacheTitle: "Local Document Cache",
    cacheCloseTitle: "Close cache panel",
    cacheNote: "Kept in side panel memory only. Cleared on page/chat switch; entries expire after 20 minutes.",
    cacheEmpty: "No cached documents",
    cacheClearBtn: "Clear cache",
    cacheCharsSuffix: " chars",
    cachePrevSlice: "Previous",
    cacheNextSlice: "Next",

    // Stats
    statsTaskPrefix: "This task · ",
    statsReqUnit: " reqs · ",
    statsSecUnit: " s",
    statsToolsPrefix: "Tools ",
    statsToolsMid: " · Retries ",
    statsRetrySuffix: "",
    statsFirstTokenPrefix: " · First token ",
    statsInputTokens: "Input tokens",
    statsOutputTokens: "Output tokens",
    statsUsagePrefix: "Usage reports ",
    statsUsageSuffix: "",
    statsCacheHitPrefix: "Cache hit rate ",
    statsCacheReportsOpen: " (",
    statsCacheReportsClose: " reports)",
    statsHitPrefix: "Hit ",
    statsMissMid: " · Miss ",
    statsTokenSuffix: " tokens",
    statsEstimatePrefix: "Latest input est. ",
    statsCompactPrefix: "Compacted ",
    statsCompactMid: " turns · Trimmed ",
    statsTrimSuffix: " results",
    statsToolEstPrefix: "Tool output est. ",

    // Connection status & errors
    hostDetecting: "Detecting",
    hostBrowserPage: "Browser page",
    hostDetectFailed: "Unavailable",
    statusConnectedToolsPrefix: "Connected · ",
    statusConnectedToolsSuffix: " tools",
    statusConnectedNoTools: "Connected · 0 tools",
    statusDisconnected: "Not connected",
    errLoadHistory: "Failed to load local history.",
    errInitFailed: "Initialization failed. Please reopen the side panel.",
    errSaveLocal: "Failed to save locally. Please check storage space.",
    errPageChangedStop: "Page changed; stopped the active tool task.",
    errReadRecall: "Failed to read previous prompts. Please try again.",
    errSavePerm: "Failed to save tool permission setting.",
    errToolsOffStop: "Tools disabled; stopped the active task.",
    errDestChanged: "This chat uses a different custom endpoint or model. Restore the original config or start a new chat.",
    errToolsDisabled: "Tools are disabled",
    errToolCanceled: "Tool call canceled",
    errToolCallFailedSuffix: " failed",
    errReadHistoryPage: "Failed to load earlier messages. Please try again.",
    errRestoreChat: "Unable to restore chat. Please reopen History.",
    toolCalledPrefix: "Called ",
  },
} as const;

export type Messages = (typeof messages)["zh"] | (typeof messages)["en"];

export function getMessages(locale: Locale = currentLocale): Messages {
  return messages[locale];
}
