#!/usr/bin/env bash
# 白枢 · Alma 卸载 / 回滚脚本
set -euo pipefail

ALMA_HOME="${ALMA_CONFIG_DIR:-$HOME/.config/alma}"
STATE_DIR="$ALMA_HOME/baishu"
PLUGIN_DIR="$ALMA_HOME/plugins/baishu"
BIN_DIR="${BAISHU_BIN_DIR:-$HOME/.local/bin}"
API="${ALMA_API:-http://localhost:23001}"
PROXY_PORT="${BAISHU_PROXY_PORT:-3457}"

echo "[1/4] 恢复 magpie provider baseURL"
ALMA_API="$API" BAISHU_PROXY_PORT="$PROXY_PORT" BAK="$STATE_DIR/backups/providers-before.json" \
python3 - <<'PY'
import json, os, urllib.request
API=os.environ['ALMA_API'].rstrip('/')
PORT=os.environ['BAISHU_PROXY_PORT']
opener=urllib.request.build_opener(urllib.request.ProxyHandler({}))
def put(data):
    req=urllib.request.Request(API+'/api/providers/magpie', data=json.dumps(data).encode(), headers={'content-type':'application/json'}, method='PUT')
    return json.load(opener.open(req, timeout=10))
try:
    ps=json.load(opener.open(API+'/api/providers', timeout=10))
except Exception as e:
    print('      Alma API 不可达，跳过:', e); raise SystemExit(0)
p=next((x for x in ps if x['id']=='magpie'), None)
if not p:
    print('      magpie provider 不存在'); raise SystemExit(0)
caps=p.get('availableModels') or []
proxy_url=f'http://127.0.0.1:{PORT}/v1'
if (p.get('baseURL') or '').rstrip('/') == proxy_url.rstrip('/'):
    bak=os.environ['BAK']
    target='http://127.0.0.1:3425/v1'
    if os.path.exists(bak):
        bp=next((x for x in json.load(open(bak)) if x['id']=='magpie'), None)
        if (bp or {}).get('baseURL'): target=bp['baseURL']
        if not caps: caps=(bp or {}).get('availableModels') or []
    put({'baseURL':target})
    if caps: put({'availableModels':caps})
    print('      baseURL 已恢复:', target, ', 能力缓存', len(caps), '个模型')
else:
    print('      baseURL 无需恢复')
PY

echo "[2/4] 停止 stream-guard 代理"
if [ "$(uname -s)" = "Darwin" ]; then
  launchctl bootout "gui/$(id -u)/com.baishu.stream-proxy" 2>/dev/null || true
  rm -f "$HOME/Library/LaunchAgents/com.baishu.stream-proxy.plist"
fi
if [ -f "$STATE_DIR/proxy.pid" ]; then
  kill "$(cat "$STATE_DIR/proxy.pid")" 2>/dev/null || true
fi

echo "[3/4] 禁用并移除插件"
curl -sf -X POST "$API/api/plugins/baishu/disable" > /dev/null 2>&1 || true
rm -rf "$PLUGIN_DIR" "$BIN_DIR/baishu"
curl -sf -X POST "$API/api/plugins/refresh" > /dev/null 2>&1 || true

echo "[+] 卸载 Herdr 破甲层"
"$ROOT/scripts/uninstall-herdr.sh" 2>/dev/null || true

echo "[4/4] 完成（备份保留在 $STATE_DIR/backups）"
curl -sf "$API/api/plugins" | python3 -c "
import sys,json
print('      剩余插件:', [p['id'] for p in json.load(sys.stdin)])
" 2>/dev/null || true
