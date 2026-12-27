import { chromium } from "playwright";
import assert from "node:assert/strict";
import { resolve } from "node:path";

const dir = resolve("dist");
const context = await chromium.launchPersistentContext("", {
  channel: "chromium",
  executablePath: process.env.CHROME_BIN,
  args: [
    "--disable-extensions-except=" + dir,
    "--load-extension=" + dir,
    "--enable-features=WebMCPTesting,WebMCP",
    "--enable-blink-features=WebMCP,WebMCPTesting",
  ],
});

try {
  const worker =
    context.serviceWorkers()[0] ??
    (await context.waitForEvent("serviceworker"));
  const panel = context.pages()[0];
  panel.setDefaultTimeout(15000);
  panel.on("pageerror", console.error);
  await panel.setViewportSize({ width: 366, height: 740 });
  await panel.goto(new URL("index.html", worker.url()).href);
  assert.equal(await panel.locator(".toolbar .brand").count(), 0);
  // Verify language toggle works (auto-detect + manual switch)
  const initialLang = await panel.locator("html").getAttribute("lang");
  assert.ok(initialLang === "en" || initialLang === "zh-CN");
  const langBtn = panel.locator(".toolbar .langToggle");
  await langBtn.click();
  const toggledLang = await panel.locator("html").getAttribute("lang");
  assert.notEqual(toggledLang, initialLang);
  // Switch to zh-CN for the remaining assertions
  if (toggledLang !== "zh-CN") {
    await langBtn.click();
    assert.equal(await panel.locator("html").getAttribute("lang"), "zh-CN");
  }
  assert.ok(
    await panel.evaluate(async () => {
      const manifest = chrome.runtime.getManifest();
      for (const [size, url] of Object.entries(manifest.icons)) {
        const image = new Image();
        image.src = chrome.runtime.getURL(url);
        await image.decode();
        if (
          image.naturalWidth !== Number(size) ||
          image.naturalHeight !== Number(size)
        )
          return false;
      }
      return true;
    }),
  );

  const site = await context.newPage();
  await site.route("https://example.org/**", (r) =>
    r.fulfill({ body: "<html></html>", contentType: "text/html" }),
  );
  await site.goto("https://example.org/");
  await site.evaluate(() => {
    window.lookupController = new AbortController();
    return document.modelContext.registerTool(
      {
        name: "lookup",
        description: "查询进度",
        inputSchema: {
          type: "object",
          properties: { id: { type: "number" } },
          required: ["id"],
        },
        annotations: { readOnlyHint: true, untrustedContentHint: true },
        execute: async ({ id }) => ({
          content: [{ type: "text", text: "result" + id }],
        }),
      },
      { signal: window.lookupController.signal },
    );
  });

  const click = (s) => panel.getByText(s, { exact: true }).first().click();
  await panel.getByText("已连接 · 1 个工具").waitFor();
  await click("检查页面工具");
  await click("lookup");
  await click("在页面执行");
  await panel.getByText(/result0/).first().waitFor();
  await click("对话");
  await click("配置模型");
  await panel.getByText("https://api.deepseek.com/chat/completions").waitFor();
  await panel.locator("input").fill("official-demo");
  await click("保存设置");

  const requests = [];
  await panel.route("https://api.deepseek.com/**", async (route) => {
    const req = route.request();
    assert.equal(req.url(), "https://api.deepseek.com/chat/completions");
    assert.equal(req.method(), "POST");
    assert.equal(req.headers()["content-type"], "application/json");
    assert.equal(req.postDataJSON().model, "deepseek-v4-flash");
    assert.equal(req.headers().authorization, "Bearer official-demo");
    requests.push(req.postDataJSON());
    await route.fulfill({
      json: {
        choices: [
          {
            message:
              requests.length === 1
                ? {
                    role: "assistant",
                    content: null,
                    tool_calls: [
                      {
                        id: "a",
                        type: "function",
                        function: {
                          name: req.postDataJSON().tools[0].function.name,
                          arguments: '{"id":7}',
                        },
                      },
                    ],
                  }
                : {
                    role: "assistant",
                    content:
                      '完成\n```lego\n{"title":"进度","value":"7","percent":70}\n```',
                  },
          },
        ],
      },
    });
  });

  const permission = panel.getByLabel("WebMCP 工具权限");
  assert.equal(await permission.inputValue(), "auto");
  await panel.locator("footer textarea").fill("查询");
  await panel.getByTitle("发送", { exact: true }).click();
  await panel.locator(".metric").waitFor();
  await permission.selectOption("ask");
  assert.match(requests[1].messages.at(-1).content, /result7/);

  await panel.unroute("https://api.deepseek.com/**");
  let step = 0;
  await panel.route("https://api.deepseek.com/**", async (route) => {
    const body = route.request().postDataJSON();
    step++;
    if (step === 1) {
      const content = [
        "### 应用检索",
        "| 应用 | 版本 | 状态 |",
        "| --- | ---: | --- |",
        "| 地图 | 3.0 | 已上线 |",
        "| 音乐 | 2.1 | 测试中 |",
        "",
        "- [x] 已同步 ~~旧版~~ 数据",
        "",
        "```lego",
        JSON.stringify([
          {
            type: "MetricGrid",
            props: {
              items: [
                { label: "已上线", value: 1 },
                { label: "待上线", value: 1 },
              ],
            },
          },
          { type: "Progress", props: { percent: 50 } },
        ]),
        "```",
        "```lego",
        JSON.stringify({
          type: "Steps",
          props: { current: 1, items: [{ title: "提交" }, { title: "验证" }] },
        }),
        "```",
        "```lego",
        JSON.stringify([
          {
            type: "Descriptions",
            props: { items: [{ label: "服务", value: "地图" }] },
          },
          { type: "Alert", props: { type: "info", title: "检查测试环境" } },
        ]),
        "```",
        "```lego",
        '{"type":"Script","props":{}}',
        "```",
      ].join("\n");
      return route.fulfill({ json: { choices: [{ message: { content } }] } });
    }
    return route.fulfill({
      json: { choices: [{ message: { content: "测试完成" } }] },
    });
  });

  const editor = panel.locator("footer textarea");
  await editor.fill("列出应用");
  await panel.getByTitle("发送", { exact: true }).click();
  await panel.locator("article table").waitFor();
  assert.equal(await panel.locator("article tbody tr").count(), 2);
  assert.equal(await panel.locator("article del").innerText(), "旧版");
  assert.equal(
    await panel.locator('article input[type="checkbox"]').isChecked(),
    true,
  );
  assert.equal(await panel.locator(".metric").count(), 4);
  await panel.getByText("检查测试环境").waitFor();
  assert.match(await panel.locator("article pre").innerText(), /Script/);

  // Test custom provider + CORS error rendering
  await panel.getByTitle("模型设置").click();
  await click("自定义");
  await panel.getByLabel("Base URL").fill("https://custom.example/v1/");
  await panel.getByLabel("模型 ID").fill("my-model");
  await panel.getByLabel("API Key", { exact: true }).fill("custom-token");
  await click("保存设置");

  await panel.route("https://custom.example/**", async (r) => {
    const req = r.request();
    assert.equal(req.url(), "https://custom.example/v1/chat/completions");
    assert.equal(req.headers().authorization, "Bearer custom-token");
    assert.equal(req.postDataJSON().model, "my-model");
    await r.fulfill({
      json: { choices: [{ message: { content: "自定义连接成功" } }] },
    });
  });
  await editor.fill("自定义连通性");
  await panel.getByTitle("发送", { exact: true }).click();
  await panel.getByText("自定义连接成功", { exact: true }).waitFor();

  await panel.unroute("https://custom.example/**");
  await panel.route("https://custom.example/**", (r) =>
    r.fulfill({
      status: 403,
      contentType: "application/octet-stream",
      body: Buffer.from("Invalid CORS request"),
    }),
  );
  await editor.fill("CORS测试");
  await panel.getByTitle("发送", { exact: true }).click();
  await panel.locator(".notice").getByText(/Invalid CORS request/).waitFor();

  console.log(
    "WebMCP + Calcit Respo + Agent + Lego + providers + permissions + history + markdown OK",
  );
} catch (e) {
  console.log(await context.pages()[0].locator("body").innerText());
  throw e;
} finally {
  await context.close();
}
