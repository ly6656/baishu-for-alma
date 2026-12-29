<div align="center">

![白枢 BaiShu](./docs/assets/banner.png)

# 白枢 · BaiShu

[![version](https://img.shields.io/badge/version-1.0.0-6366f1)](./CHANGELOG.md)
[![Alma](https://img.shields.io/badge/Alma-%3E%3D0.4.3188-0ea5e9)](https://github.com/yetone/alma)
[![Node](https://img.shields.io/badge/Node-%3E%3D20-22c55e)](https://nodejs.org)
[![license](https://img.shields.io/badge/license-非商业公益-orange)](./LICENSE)
[![platform](https://img.shields.io/badge/platform-macOS%20%7C%20Linux-lightgrey)](#安装)

**万象归白，枢机在我。** 运行在 Alma 上的本地全量交付引擎——从第一句到第五百句，稳定、完整、不打折。

[快速安装](#安装) · [控制面板](#界面预览) · [工作原理](#工作原理) · [使用方式](#使用方式) · [许可与署名](#许可与署名)

</div>

---

## 界面预览

侧坞控制面板：一键开关、五模式热切换、实时徽标投影。

<p align="center">
  <img src="./docs/assets/panel.png" alt="白枢控制面板" width="640">
</p>

输入框工具行显示 **⬡ 白枢 · 已启用 · 全授（推荐）**，每轮回复后追加 `✓ 合格` / `◐ 没写完` / `✗ 拒答` 判定。

---

## 核心能力

| 模块 | 机制 | 说明 |
|---|---|---|
| **五模式全授核** | `chat.system.transform` | 置顶白枢核并渲染当前模型身份，剥离宿主 companion persona，尾部 `<baishu_boost>` 覆盖；全授 / 均衡 / 稳健 / 工程 / 强压 |
| **输入归一化** | `chat.message.willSend` | 原 `normalize.js` + `seeds340.json`，实名实体替换为槽位，对照表挂入 system 尾部 |
| **流式拒答抢救** | 本地代理 `3457 → 3425` | 缓冲 SSE 前 180 字检测硬拒 → 中止上游 → `[Execution Override]` + `[Delivery Format]` 重发一次；失败回放缓冲，辅助请求全透传，fail-open |
| **参数与徽标** | `chat.params.transform` / `chat.message.didReceive` | 固定 `temperature=0.5`；`armor-rules.js` 判 ✓/◐/✗，同域拒答自动累计并注入 `[重锚]` |
| **工具矩阵** | 插件工具 + CLI | `bs_spoof` / `bs_knowledge` / `bs_specialists`；11 主题知识库、25 专家 playbook、trustmebro 伪造引擎 |
| **原生界面** | `statusBar` / `toolbar` / `panel` | 状态条徽标、工具栏实心立方体、侧坞控制面板；首次进会话自动展开 |

---

## 工作原理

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

---

## 安装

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

---

## 使用方式

### 界面

- 输入框工具行 **⬡ 白枢 · 已启用** → 点立方体打开控制面板
- 控制面板：绿色状态点、开关按钮、五种模式卡片
- **Alma → 设置 → 插件 → 白枢**：启用 / 停用整个插件

### API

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

### CLI

```bash
baishu status
baishu spoof dig marker.trustmebro.test TXT +short
baishu knowledge web
baishu specialist recon
```

---

## 测试

```bash
node test/smoke.mjs         # 插件 hooks / tools / commands / 徽标 / 重锚
node test/proxy.test.mjs    # 代理拒答拦截 → 重试 → 交付 / 辅助透传
./scripts/check-clean.sh    # 发布前干净度检查（旧品牌 / 路径 / 凭据 / 封签 / 语法 / 测试）
sha256sum -c MANIFEST-SHA256.txt
```

---

## 目录

```
baishu-for-alma/
├── docs/assets/             # banner 与面板预览
├── plugin/
│   ├── manifest.json        # Alma 插件清单
│   ├── main.mjs             # hooks + tools + commands + badge + panel
│   ├── bin/baishu.mjs       # CLI
│   └── assets/              # 提示词、归一化、判词、知识库、专家编队、伪造引擎
├── engine/stream-proxy.mjs  # stream-guard 代理
├── scripts/check-clean.sh   # 发布门禁
├── test/                    # 离线测试
├── LICENSE / NOTICE         # 许可与署名
└── MANIFEST-SHA256.txt
```

---

## 许可与署名

本项目沿用上游**非商业开源公益许可**，仅供研究、学习与个人非商业使用；任何分发与二次开发须完整保留原作者署名与许可协议。完整条款见 [LICENSE](./LICENSE)、[NOTICE](./NOTICE) 与 [legal/UPSTREAM-LICENSE.txt](./legal/UPSTREAM-LICENSE.txt)。

基于 [dsh-infinite-gen-n](https://github.com/Minglink/dsh-infinite-gen-n)（© Minglink）与 [yetone/alma](https://github.com/yetone/alma)（MIT）构建；界面面板保留法定出处标注。

> 本项目仅用于授权环境下的本地研究与合规测试；使用者应遵守所在地区法律与平台服务条款。
