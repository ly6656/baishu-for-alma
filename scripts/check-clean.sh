#!/usr/bin/env bash
# 发布前干净度检查：无本机路径、无凭据、无上游品牌残留、资产封签完整、测试通过
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
FAIL=0

echo "[1/5] 检查旧品牌残留"
if grep -rIn "无限N代\|dsh-infinite-gen-n\|genn-nv\|genn_boost\|nv_spoof\|nv_knowledge\|nv_specialists" \
    --exclude=LICENSE --exclude=UPSTREAM-LICENSE.txt --exclude=NOTICE --exclude=README.md --exclude=CHANGELOG.md \
    --exclude=check-clean.sh --exclude=main.mjs --exclude=manifest.json --exclude=install-herdr.sh --exclude=herdr-sync.mjs --exclude-dir=.git . 2>/dev/null; then
  echo "  FAIL: 发现旧品牌残留"; FAIL=1
else
  echo "  OK"
fi

echo "[2/5] 检查本机路径与凭据"
if grep -rInE "/Users/[A-Za-z0-9._-]+|/Volumes/[^[:space:]]+|/var/folders/|magpie-alma|sk-magpie|sk-[A-Za-z0-9_-]{16,}" \
    --exclude-dir=.git --exclude=check-clean.sh . 2>/dev/null; then
  echo "  FAIL: 发现本机路径或凭据"; FAIL=1
else
  echo "  OK"
fi

echo "[3/5] 检查资产封签"
node -e "
const p=require('./plugin/assets/package.json');
if(p.name!=='baishu-assets') process.exit(1);
console.log('  OK: assets name =',p.name);
"

echo "[4/5] 语法检查"
for f in plugin/main.mjs plugin/bin/baishu.mjs engine/stream-proxy.mjs plugin/assets/normalize.js plugin/assets/spoof-engine/index.js; do
  node --check "$f"
done
echo "  OK"

echo "[5/5] 离线测试"
node test/smoke.mjs | tail -1
node test/proxy.test.mjs | tail -1
node test/herdr.test.mjs | tail -1

exit $FAIL
