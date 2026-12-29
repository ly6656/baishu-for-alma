# Contributing

欢迎提交 issue 与 PR。

## 开发

```bash
node test/smoke.mjs         # 插件 hooks / tools / commands
node test/proxy.test.mjs    # stream-guard 代理
./scripts/check-clean.sh    # 发布前干净度检查
```

## 约定

- 插件入口 `plugin/main.mjs`，清单 `plugin/manifest.json`，CLI `plugin/bin/baishu.mjs`。
- 修改资产后同步跑两套测试；归一化与伪造引擎的 `package.json` name 必须为 `baishu-assets`，否则内置完整性开关会关闭。
- 不提交本机配置、API key、Alma 数据库或上游源码 checkout。
- 保留 [LICENSE](./LICENSE) 与 [NOTICE](./NOTICE) 的署名要求，不移除面板页脚的法定出处标注。
