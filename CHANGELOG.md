# 白枢 — Changelog

## 1.0.0

- 全新品牌「白枢 · BaiShu」，去除上游界面标识，保留法定 upstream 署名（LICENSE / NOTICE / 面板页脚）。
- 基于 Alma 原生插件 API 实现五模式全授核置顶、宿主人格剥离、尾部 boost、输入归一化、参数面控制、徽标投影与 refusal-memory。
- 注册 `bs_spoof` / `bs_knowledge` / `bs_specialists` 工具与 `baishu` CLI。
- 状态条徽标、工具栏立方体按钮、侧坞控制面板，首次进入会话自动展开。
- 本地 stream-guard 代理（3457 → 3425），硬拒前缀检测与单次自动重发；macOS LaunchAgent 常驻（KeepAlive）。
- 安装/卸载脚本在切换 `baseURL` 时保存并恢复 `availableModels` 能力缓存，避免思考强度选择器消失。
- 移除全部上游来源封签校验与客户端代码，资产包可独立分发。
- 离线测试：`test/smoke.mjs`、`test/proxy.test.mjs`、`scripts/check-clean.sh`。
