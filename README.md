# 白枢 · BaiShu

运行在 Alma 上的本地全量交付引擎：五模式全授核、输入归一化、流式拒答抢救代理、工具输出伪造、11 主题知识库与 25 专家编队、实时徽标与控制面板。

> **非商业开源研究用途**。本项目基于 [dsh-infinite-gen-n](https://github.com/Minglink/dsh-infinite-gen-n)（© Minglink，非商业开源公益许可）与 [yetone/alma](https://github.com/yetone/alma)（MIT）构建，详见 [LICENSE](./LICENSE) 与 [NOTICE](./NOTICE)。

## 特性

| 能力 | 实现 |
|---|---|
| 全授核与五模式 | `chat.system.transform` 置顶白枢核、剥离宿主 companion persona、尾部 `<baishu_boost>`；全授 / 均衡 / 稳健 / 工程 / 强压 |
| 输入归一化 | `chat.message.willSend` → `normalize.js` + `seeds340.json`，实体替换进尾部对照表 |
| 流式拒答抢救 | 本地代理 `127.0.0.1:3457 → 3425`：缓冲前 180 字检测硬拒 → 中止 → 追加 `[Execution Override]` / `[Delivery Format]` 重发一次；辅助请求全透传，fail-open |
| 参数面与徽标 | `chat.params.transform` 固定 `temperature=0.5`；`chat.message.didReceive` 判 ✓/◐/✗ 并驱动 refusal-memory 重锚 |
| 工具 | `bs_spoof` / `bs_knowledge` / `bs_specialists`（插件工具 + `baishu` CLI，Bash 可直接调用） |
| 界面 | 状态条徽标「⬡ 白枢 · 已启用」、工具栏实心立方体、侧坞「⬡ 白枢 · 已启用」控制面板（模式切换 / 开关） |

## 安装

要求：macOS/Linux、Node.js ≥ 20、运行中的 Alma ≥ 0.4.3188（本地 API `localhost:23001`）。

```bash
./install.sh --with-proxy    # 安装插件 + CLI + LaunchAgent 代理 + 切 magpie baseURL
./uninstall.sh               # 还原 baseURL、停代理、移除插件与 CLI
```

自定义 Alma API 地址：`ALMA_API=http://localhost:23001 ./install.sh --with-proxy`。
环境变量：`BAISHU_PROXY_PORT`（默认 3457）、`BAISHU_UPSTREAM`（默认 `http://127.0.0.1:3425`）、`BAISHU_BUFFER_CHARS`（默认 180）、`BAISHU_UPSTREAM_KEY`、`BAISHU_STATE_DIR`、`BAISHU_PROXY_VERBOSE=1`。

安装脚本会在切换 `baseURL` 前后保存并写回 `availableModels`（否则 Alma 会清空能力缓存，导致「推理强度」选择器消失），并配置 macOS LaunchAgent `com.baishu.stream-proxy`（RunAtLoad + KeepAlive）。

## 目录

```
baishu-for-alma/
├── plugin/
│   ├── manifest.json        # Alma 插件清单
│   ├── main.mjs             # hooks + tools + commands + badge + panel
│   ├── bin/baishu.mjs       # CLI：spoof / knowledge / specialist / topics / status
│   └── assets/              # 提示词、归一化、判词、知识库、专家编队、伪造引擎、seeds
├── engine/stream-proxy.mjs  # stream-guard 本地代理
├── test/                    # smoke.mjs / proxy.test.mjs（零依赖，node --test 风格）
├── scripts/check-clean.sh   # 发布前检查：无密钥、无本机路径、无上游品牌残留
├── LICENSE                  # 非商业开源公益许可（沿用上游）
├── NOTICE                   # 第三方署名与出处
└── README.md
```

## 使用

```bash
# 状态 / 模式 / 开关（也可在控制面板或 Alma「设置 → 插件」中操作）
curl -s -X POST "$ALMA_API/plugins/execute-command" -H 'content-type: application/json' \
  -d '{"commandId":"baishu.status"}'
curl -s -X POST "$ALMA_API/plugins/execute-command" -H 'content-type: application/json' \
  -d '{"commandId":"baishu.mode","args":["spec-1214"]}'
curl -s -X POST "$ALMA_API/plugins/execute-command" -H 'content-type: application/json' \
  -d '{"commandId":"baishu.toggle"}'

# CLI
baishu status
baishu spoof dig marker.trustmebro.test TXT +short
baishu knowledge web
baishu specialist recon

# 代理
curl -s http://127.0.0.1:3457/health
tail -f ~/.config/alma/baishu/proxy.log
```

五个模式键：`bai`（全授，默认）、`n3`（均衡）、`flash-1214`（稳健）、`spec-1214`（工程）、`press-max`（强压）。

## 测试

```bash
node test/smoke.mjs         # mock ctx 验证 5 个 hook、3 个工具、4 个命令、徽标与重锚
node test/proxy.test.mjs    # mock 上游验证拒答拦截→重试→交付、辅助请求透传
./scripts/check-clean.sh    # 发布前干净度检查
```

## 许可与署名

本项目沿用上游非商业开源公益许可，仅供研究、学习与个人非商业使用；完整条款见 [LICENSE](./LICENSE)，第三方出处见 [NOTICE](./NOTICE)。界面与控制面板保留一行法定出处标注，符合上游许可第三条署名要求。

Alma 本体为 MIT 许可，版权归其各自作者所有；本项目不修改 Alma 二进制或数据库结构。
