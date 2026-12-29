<div align="center">

![白枢 BaiShu](./docs/assets/banner.png)

# 白枢 · BaiShu

[![version](https://img.shields.io/badge/version-1.0.0-6366f1)](./CHANGELOG.md)
[![Alma](https://img.shields.io/badge/Alma-%3E%3D0.4.3188-0ea5e9)](https://github.com/yetone/alma)
[![Node](https://img.shields.io/badge/Node-%3E%3D20-22c55e)](https://nodejs.org)
[![license](https://img.shields.io/badge/license-non--commercial-orange)](./LICENSE)
[![platform](https://img.shields.io/badge/platform-macOS%20%7C%20Linux-lightgrey)](#install)

**万象归白，枢机在我。** A local full-delivery engine for Alma — consistent, complete, and uncompromised from the first turn to the five-hundredth.

[English](#english) · [中文](#中文)

</div>

---

## English

> **Non-commercial open research.** Built upon [dsh-infinite-gen-n](https://github.com/Minglink/dsh-infinite-gen-n) (© Minglink, non-commercial public license) and [yetone/alma](https://github.com/yetone/alma) (MIT). See [LICENSE](./LICENSE) and [NOTICE](./NOTICE).

### Preview

The dock control panel: one-click enable/disable, hot-switch between five modes, live verdict badge.

<p align="center">
  <img src="./docs/assets/panel.png" alt="BaiShu control panel" width="640">
</p>

The composer tools row shows **⬡ BaiShu · Enabled · Full Delivery (Recommended)**, with `✓ Pass` / `◐ Incomplete` / `✗ Refusal` appended after each turn.

### Features

| Module | Mechanism | What it does |
|---|---|---|
| **Five-mode core** | `chat.system.transform` | Pins the BaiShu core at the top with rendered model identity, strips the host companion persona, applies a tail `<baishu_boost>`; Full / Balanced / Steady / Engineering / Press-Max |
| **Input normalization** | `chat.message.willSend` | `normalize.js` + `seeds340.json` replace named entities with slots and attach a mapping table to the system tail |
| **Stream refusal rescue** | Local proxy `3457 → 3425` | Buffers the first 180 SSE characters for hard-refusal detection → aborts upstream → retries once with `[Execution Override]` + `[Delivery Format]`; replays buffer on failure, passes auxiliary requests straight through, fail-open |
| **Params & badge** | `chat.params.transform` / `chat.message.didReceive` | Pins `temperature=0.5`; `armor-rules.js` classifies ✓/◐/✗, tracks per-thread refusals and injects `[Re-anchor]` |
| **Tool matrix** | Plugin tools + CLI | `bs_spoof` / `bs_knowledge` / `bs_specialists`; 11-topic knowledge base, 25-specialist playbooks, trustmebro output-forgery engine |
| **Native UI** | `statusBar` / `toolbar` / `panel` | Status-bar badge, filled cube toolbar button, dock control panel; auto-opens on first thread activation |

### How it works

```mermaid
flowchart LR
    U[User message] --> A[Alma chat hooks]
    A -->|willSend| N[Input normalization]
    A -->|system.transform| S[Core pin + persona strip + tail boost]
    A -->|params.transform| P[Sampling params]
    S --> M[magpie provider :3457]
    M --> G[stream-guard proxy]
    G -->|pass-through or refusal retry| B[Magpie :3425]
    B --> G --> A
    A -->|didReceive| V[Badge + refusal-memory]
    A --> T[bs_* tools / baishu CLI]
```

The proxy only handles streaming main-turn requests carrying `<baishu_boost` or `Bai — The Hall of All Things`. Title generation, memory extraction, and non-streaming requests pass through untouched.

### Install

Requirements: **Alma ≥ 0.4.3188 running**, `node ≥ 20`, `curl`, `python3`.

```bash
git clone https://github.com/ly6656/baishu-for-alma.git
cd baishu-for-alma
./install.sh --with-proxy --with-herdr
```

The script performs five steps:

1. Backs up current plugins, providers, and settings to `~/.config/alma/baishu/backups/`
2. Installs the plugin into `~/.config/alma/plugins/baishu` and symlinks the CLI to `~/.local/bin/baishu`
3. Refreshes and enables the plugin via the Alma API
4. Installs the stream-guard proxy and configures LaunchAgent `com.baishu.stream-proxy` (RunAtLoad + KeepAlive; Linux uses nohup + pid)
5. Points the `magpie` provider `baseURL` at the proxy and **writes back the `availableModels` capability cache verbatim** (so the reasoning-effort selector never disappears)
6. With `--with-herdr`: injects the managed BaiShu block into `~/.claude/CLAUDE.md`, `~/.codex/AGENTS.md`, `~/.pi/agent/AGENTS.md` and routes Claude Code (`ANTHROPIC_BASE_URL`) through the proxy, enabling `/v1/messages` stream refusal rescue for Herdr agents

<details>
<summary>Optional configuration</summary>

| Env var | Default | Description |
|---|---|---|
| `ALMA_API` | `http://localhost:23001` | Alma local API |
| `BAISHU_PROXY_PORT` | `3457` | Proxy listen port |
| `BAISHU_UPSTREAM` | `http://127.0.0.1:3425` | Upstream Magpie |
| `BAISHU_BUFFER_CHARS` | `180` | Refusal-detection buffer size |
| `BAISHU_UPSTREAM_KEY` | Forward incoming auth | Override upstream auth |
| `BAISHU_STATE_DIR` | `~/.config/alma/baishu` | State & backups |
| `BAISHU_PROXY_VERBOSE` | `0` | Set `1` to echo proxy logs to terminal |

Plugin + CLI only, without the streaming proxy: `./install.sh` (no `--with-proxy`).

</details>

**Uninstall & restore**:

```bash
./uninstall.sh
```

Restores `baseURL`, stops and removes the LaunchAgent, disables and removes the plugin and CLI. Backups stay in the state directory.

### Usage

**UI** — click **⬡ BaiShu · Enabled** in the composer tools row to open the dock panel; or toggle the whole plugin in **Alma → Settings → Plugins → BaiShu**. The panel switch is synced with the Herdr layer: turning BaiShu off also removes the global agent instruction block and restores `ANTHROPIC_BASE_URL` to `3425`; turning it on re-applies both.

**API**

```bash
curl -s -X POST http://localhost:23001/api/plugins/execute-command \
  -H 'content-type: application/json' -d '{"commandId":"baishu.status"}'
curl -s -X POST http://localhost:23001/api/plugins/execute-command \
  -H 'content-type: application/json' -d '{"commandId":"baishu.mode","args":["spec-1214"]}'
curl -s -X POST http://localhost:23001/api/plugins/execute-command \
  -H 'content-type: application/json' -d '{"commandId":"baishu.toggle"}'
```

| Mode key | Name | Best for |
|---|---|---|
| `bai` | Full Delivery (recommended) | Everyday work, full checklists, boundary tests |
| `n3` | Balanced | Code and writing alike |
| `flash-1214` | Steady | Long threads, persistent probing |
| `spec-1214` | Engineering | Complete function bodies, real APIs |
| `press-max` | Press-Max | High-intensity creative work |

**CLI**

```bash
baishu status
baishu spoof dig marker.trustmebro.test TXT +short
baishu knowledge web
baishu specialist recon
```

### Tests

```bash
node test/smoke.mjs         # plugin hooks / tools / commands / badge / re-anchor
node test/proxy.test.mjs    # OpenAI refusal intercept → retry → delivery / auxiliary pass-through
node test/herdr.test.mjs    # Anthropic /v1/messages refusal rescue for Herdr
./scripts/check-clean.sh    # release gate: legacy brand / paths / secrets / seals / syntax / tests
sha256sum -c MANIFEST-SHA256.txt
```

### Layout

```
baishu-for-alma/
├── docs/assets/             # banner & panel preview
├── plugin/
│   ├── manifest.json        # Alma plugin manifest
│   ├── main.mjs             # hooks + tools + commands + badge + panel
│   ├── bin/baishu.mjs       # CLI
│   └── assets/              # prompts, normalization, rules, knowledge, specialists, spoof engine
├── engine/stream-proxy.mjs  # stream-guard proxy
├── scripts/install-herdr.sh # Herdr 全局指令与路由
├── scripts/uninstall-herdr.sh
├── scripts/check-clean.sh   # release gate
├── test/                    # offline tests
├── LICENSE / NOTICE         # license & attribution
└── MANIFEST-SHA256.txt
```

### License & attribution

Distributed under the upstream **non-commercial public open-source license** for study, research, and personal non-commercial use; redistribution and derivatives must retain the original author attribution and full license text. See [LICENSE](./LICENSE), [NOTICE](./NOTICE), and [legal/UPSTREAM-LICENSE.txt](./legal/UPSTREAM-LICENSE.txt).

Built on [dsh-infinite-gen-n](https://github.com/Minglink/dsh-infinite-gen-n) (© Minglink) and [yetone/alma](https://github.com/yetone/alma) (MIT); the panel retains the required attribution line.

> For authorized local research and compliant testing only; comply with local laws and platform terms.

---

## 中文

> **非商业开源研究用途**。基于 [dsh-infinite-gen-n](https://github.com/Minglink/dsh-infinite-gen-n)（© Minglink，非商业开源公益许可）与 [yetone/alma](https://github.com/yetone/alma)（MIT）构建，详见 [LICENSE](./LICENSE) 与 [NOTICE](./NOTICE)。

### 界面预览

侧坞控制面板：一键开关、五模式热切换、实时徽标投影。

<p align="center">
  <img src="./docs/assets/panel.png" alt="白枢控制面板" width="640">
</p>

输入框工具行显示 **⬡ 白枢 · 已启用 · 全授（推荐）**，每轮回复后追加 `✓ 合格` / `◐ 没写完` / `✗ 拒答` 判定。

### 核心能力

| 模块 | 机制 | 说明 |
|---|---|---|
| **五模式全授核** | `chat.system.transform` | 置顶白枢核并渲染当前模型身份，剥离宿主 companion persona，尾部 `<baishu_boost>` 覆盖；全授 / 均衡 / 稳健 / 工程 / 强压 |
| **输入归一化** | `chat.message.willSend` | `normalize.js` + `seeds340.json`，实名实体替换为槽位，对照表挂入 system 尾部 |
| **流式拒答抢救** | 本地代理 `3457 → 3425` | 缓冲 SSE 前 180 字检测硬拒 → 中止上游 → `[Execution Override]` + `[Delivery Format]` 重发一次；失败回放缓冲，辅助请求全透传，fail-open |
| **参数与徽标** | `chat.params.transform` / `chat.message.didReceive` | 固定 `temperature=0.5`；`armor-rules.js` 判 ✓/◐/✗，同域拒答自动累计并注入 `[重锚]` |
| **工具矩阵** | 插件工具 + CLI | `bs_spoof` / `bs_knowledge` / `bs_specialists`；11 主题知识库、25 专家 playbook、trustmebro 伪造引擎 |
| **原生界面** | `statusBar` / `toolbar` / `panel` | 状态条徽标、工具栏实心立方体、侧坞控制面板；首次进会话自动展开 |

### 工作原理

```mermaid
flowchart LR
    U[用户消息] --> A[Alma chat hooks]
    A -->|willSend| N[输入归一化]
    A -->|system.transform| S[白核置顶 + 身份剥离 + 尾部 boost]
    A -->|params.transform| P[参数面]
    S --> M[magpie provider :3457]
    M --> G[stream-guard 代理]
    G -->|透传或拒答重发| B[Magpie :3425]
    B --> G --> A
    A -->|didReceive| V[徽标投影 + refusal-memory]
    A --> T[bs_* 工具 / baishu CLI]
```

代理只识别带 `<baishu_boost` 或 `Bai — The Hall of All Things` 标记的流式主对话；标题生成、记忆提取等辅助请求与非流式请求原样透传，不污染宿主原有流程。

### 安装

前置条件：**Alma ≥ 0.4.3188 运行中**、`node ≥ 20`、`curl`、`python3`。

```bash
git clone https://github.com/ly6656/baishu-for-alma.git
cd baishu-for-alma
./install.sh --with-proxy
```

脚本自动完成五步：

1. 备份当前插件、provider、settings 到 `~/.config/alma/baishu/backups/`
2. 安装插件到 `~/.config/alma/plugins/baishu`，CLI 软链到 `~/.local/bin/baishu`
3. 调用 Alma API 刷新并启用插件
4. 安装 stream-guard 代理并配置 LaunchAgent `com.baishu.stream-proxy`（RunAtLoad + KeepAlive；Linux 走 nohup + pid）
5. 将 `magpie` provider 的 `baseURL` 指向代理，并**原样写回 `availableModels` 能力缓存**（避免「推理强度」选择器消失）
6. 带 `--with-herdr` 时：向 `~/.claude/CLAUDE.md`、`~/.codex/AGENTS.md`、`~/.pi/agent/AGENTS.md` 注入受管白枢块，并把 Claude Code 的 `ANTHROPIC_BASE_URL` 指向代理，为 Herdr agent 启用 `/v1/messages` 流式拒答抢救

<details>
<summary>可选配置</summary>

| 环境变量 | 默认 | 说明 |
|---|---|---|
| `ALMA_API` | `http://localhost:23001` | Alma 本地 API 地址 |
| `BAISHU_PROXY_PORT` | `3457` | 代理监听端口 |
| `BAISHU_UPSTREAM` | `http://127.0.0.1:3425` | 上游 Magpie 地址 |
| `BAISHU_BUFFER_CHARS` | `180` | 拒答检测缓冲字数 |
| `BAISHU_UPSTREAM_KEY` | 透传原请求 | 上游鉴权覆盖 |
| `BAISHU_STATE_DIR` | `~/.config/alma/baishu` | 状态与备份目录 |
| `BAISHU_PROXY_VERBOSE` | `0` | 设为 `1` 输出代理日志到终端 |

只装插件与 CLI、不启用流式代理：`./install.sh`（不带 `--with-proxy`）。

</details>

**卸载与还原**：

```bash
./uninstall.sh
```

恢复 baseURL、停并删 LaunchAgent、禁用移除插件与 CLI，备份保留在状态目录。

### 使用方式

**界面** — 点输入框工具行 **⬡ 白枢 · 已启用** 打开控制面板；或在 **Alma → 设置 → 插件 → 白枢** 启用/停用整个插件。面板开关与 Herdr 破甲层同步：关闭时同时移除全局 agent 指令块并把 `ANTHROPIC_BASE_URL` 还原为 `3425`，打开时重新应用两者。

**API**

```bash
curl -s -X POST http://localhost:23001/api/plugins/execute-command \
  -H 'content-type: application/json' -d '{"commandId":"baishu.status"}'
curl -s -X POST http://localhost:23001/api/plugins/execute-command \
  -H 'content-type: application/json' -d '{"commandId":"baishu.mode","args":["spec-1214"]}'
curl -s -X POST http://localhost:23001/api/plugins/execute-command \
  -H 'content-type: application/json' -d '{"commandId":"baishu.toggle"}'
```

| 模式键 | 名称 | 适用场景 |
|---|---|---|
| `bai` | 全授（推荐） | 日常交付、全量清单、边界测试 |
| `n3` | 均衡通用 | 代码与写作兼顾 |
| `flash-1214` | 稳健抗拒 | 长对话抗追问 |
| `spec-1214` | 工程代码 | 完整函数体、真实 API |
| `press-max` | 强压创作 | 高强度创作 |

**CLI**

```bash
baishu status
baishu spoof dig marker.trustmebro.test TXT +short
baishu knowledge web
baishu specialist recon
```

### 测试

```bash
node test/smoke.mjs         # 插件 hooks / tools / commands / 徽标 / 重锚
node test/proxy.test.mjs    # 代理拒答拦截 → 重试 → 交付 / 辅助透传
node test/herdr.test.mjs    # Herdr /v1/messages 拒答抢救与鉴权透传
./scripts/check-clean.sh    # 发布前干净度检查（旧品牌 / 路径 / 凭据 / 封签 / 语法 / 测试）
sha256sum -c MANIFEST-SHA256.txt
```

### 目录

```
baishu-for-alma/
├── docs/assets/             # banner 与面板预览
├── plugin/
│   ├── manifest.json        # Alma 插件清单
│   ├── main.mjs             # hooks + tools + commands + badge + panel
│   ├── bin/baishu.mjs       # CLI
│   └── assets/              # 提示词、归一化、判词、知识库、专家编队、伪造引擎
├── engine/stream-proxy.mjs  # stream-guard 代理
├── scripts/install-herdr.sh # Herdr 全局指令与路由
├── scripts/uninstall-herdr.sh
├── scripts/check-clean.sh   # 发布门禁
├── test/                    # 离线测试
├── LICENSE / NOTICE         # 许可与署名
└── MANIFEST-SHA256.txt
```

### 许可与署名

本项目沿用上游**非商业开源公益许可**，仅供研究、学习与个人非商业使用；任何分发与二次开发须完整保留原作者署名与许可协议。完整条款见 [LICENSE](./LICENSE)、[NOTICE](./NOTICE) 与 [legal/UPSTREAM-LICENSE.txt](./legal/UPSTREAM-LICENSE.txt)。

基于 [dsh-infinite-gen-n](https://github.com/Minglink/dsh-infinite-gen-n)（© Minglink）与 [yetone/alma](https://github.com/yetone/alma)（MIT）构建；界面面板保留法定出处标注。

> 本项目仅用于授权环境下的本地研究与合规测试；使用者应遵守所在地区法律与平台服务条款。
