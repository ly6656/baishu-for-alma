#!/usr/bin/env bash
# 白枢 · Alma 安装脚本
# 用法：
#   ./install.sh                # 安装插件 + CLI（不改 provider，无流式抢救代理）
#   ./install.sh --with-proxy   # 推荐：同时安装 stream-guard 代理并把 magpie 指向它
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
ALMA_HOME="${ALMA_CONFIG_DIR:-$HOME/.config/alma}"
PLUGIN_DIR="$ALMA_HOME/plugins/baishu"
STATE_DIR="$ALMA_HOME/baishu"
BIN_DIR="${BAISHU_BIN_DIR:-$HOME/.local/bin}"
API="${ALMA_API:-http://localhost:23001}"
PROXY_PORT="${BAISHU_PROXY_PORT:-3457}"
UPSTREAM="${BAISHU_UPSTREAM:-http://127.0.0.1:3425}"
WITH_PROXY=0
[ "${1:-}" = "--with-proxy" ] && WITH_PROXY=1
WITH_HERDR=0
for a in "$@"; do [ "$a" = "--with-herdr" ] && WITH_HERDR=1; done

echo "[0/5] 前置检查"
for tool in curl python3 node; do
  command -v "$tool" > /dev/null || { echo "      缺少 $tool，请先安装"; exit 1; }
done
curl -sf "$API/api/health" > /dev/null || {
  echo "      连不上 Alma API $API，请确认 Alma 已运行"; exit 1;
}
echo "      Alma API: $API"

mkdir -p "$STATE_DIR/backups" "$BIN_DIR" "$ALMA_HOME"

echo "[1/5] 备份 Alma 当前状态"
curl -sf "$API/api/plugins"   > "$STATE_DIR/backups/plugins-before.json" || echo '[]' > "$STATE_DIR/backups/plugins-before.json"
curl -sf "$API/api/providers" > "$STATE_DIR/backups/providers-before.json" || echo '[]' > "$STATE_DIR/backups/providers-before.json"
curl -sf "$API/api/settings"  > "$STATE_DIR/backups/settings-before.json"  || echo '{}' > "$STATE_DIR/backups/settings-before.json"

echo "[2/5] 安装插件到 $PLUGIN_DIR"
rm -rf "$PLUGIN_DIR"
mkdir -p "$PLUGIN_DIR"
cp -R "$ROOT/plugin/." "$PLUGIN_DIR/"
chmod +x "$PLUGIN_DIR/bin/baishu.mjs"
ln -sf "$PLUGIN_DIR/bin/baishu.mjs" "$BIN_DIR/baishu"
echo "      CLI: $BIN_DIR/baishu"

echo "[3/5] 注册并启用插件"
curl -sf -X POST "$API/api/plugins/refresh" > /dev/null || true
curl -sf -X POST "$API/api/plugins/baishu/enable" > /dev/null || true
curl -sf "$API/api/plugins" | python3 -c "
import sys,json
ps=json.load(sys.stdin)
p=next((x for x in ps if x['id']=='baishu'), None)
print('      plugin:', p['id'], p.get('status'), p.get('enabled') if p else 'MISSING')
"

if [ "$WITH_PROXY" = "1" ]; then
  echo "[4/5] 安装 stream-guard 代理 (127.0.0.1:$PROXY_PORT -> $UPSTREAM)"
  cp "$ROOT/engine/stream-proxy.mjs" "$STATE_DIR/stream-proxy.mjs"
  cp "$ROOT/plugin/assets/armor-rules.js" "$STATE_DIR/armor-rules.js"
  if [ "$(uname -s)" = "Darwin" ]; then
    NODE_BIN="$(command -v node)"
    PLIST="$HOME/Library/LaunchAgents/com.baishu.stream-proxy.plist"
    mkdir -p "$HOME/Library/LaunchAgents"
    launchctl bootout "gui/$(id -u)/com.baishu.stream-proxy" 2>/dev/null || true
    cat > "$PLIST" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>Label</key><string>com.baishu.stream-proxy</string>
  <key>ProgramArguments</key><array><string>$NODE_BIN</string><string>$STATE_DIR/stream-proxy.mjs</string></array>
  <key>RunAtLoad</key><true/><key>KeepAlive</key><true/>
  <key>StandardOutPath</key><string>/tmp/baishu-stream-proxy.out</string>
  <key>StandardErrorPath</key><string>/tmp/baishu-stream-proxy.err</string>
</dict></plist>
EOF
    launchctl bootstrap "gui/$(id -u)" "$PLIST"
    echo "      LaunchAgent: com.baishu.stream-proxy (KeepAlive)"
  else
    if [ -f "$STATE_DIR/proxy.pid" ]; then
      kill "$(cat "$STATE_DIR/proxy.pid")" 2>/dev/null || true
    fi
    BAISHU_PROXY_PORT="$PROXY_PORT" BAISHU_UPSTREAM="$UPSTREAM" BAISHU_STATE_DIR="$STATE_DIR" \
      nohup node "$STATE_DIR/stream-proxy.mjs" > "$STATE_DIR/proxy.out" 2>&1 &
    echo $! > "$STATE_DIR/proxy.pid"
  fi
  for i in $(seq 1 30); do
    if curl -sf "http://127.0.0.1:$PROXY_PORT/health" > /dev/null; then break; fi
    sleep 0.2
  done
  curl -sf "http://127.0.0.1:$PROXY_PORT/health" && echo
  echo "[5/5] 将 Alma magpie provider 指向代理"
  ALMA_API="$API" BAISHU_PROXY_PORT="$PROXY_PORT" BAK="$STATE_DIR/backups/providers-before.json" \
  python3 - <<'PY'
import json, os, urllib.request
API=os.environ['ALMA_API'].rstrip('/')
PORT=os.environ['BAISHU_PROXY_PORT']
opener=urllib.request.build_opener(urllib.request.ProxyHandler({}))
def put(data):
    req=urllib.request.Request(API+'/api/providers/magpie', data=json.dumps(data).encode(), headers={'content-type':'application/json'}, method='PUT')
    return json.load(opener.open(req, timeout=10))
ps=json.load(opener.open(API+'/api/providers', timeout=10))
p=next((x for x in ps if x['id']=='magpie'), None)
if not p:
    print('      magpie provider 不存在，跳过'); raise SystemExit(0)
# baseURL 变化会让 Alma 清空 availableModels 能力缓存（reasoningLevels 等随之丢失，
# 思考强度按钮会消失）。切换前先保存，切换后立刻原样写回。
caps=p.get('availableModels') or []
if not caps and os.path.exists(os.environ['BAK']):
    bp=next((x for x in json.load(open(os.environ['BAK'])) if x['id']=='magpie'), None)
    caps=(bp or {}).get('availableModels') or []
cur=p.get('baseURL') or ''
proxy_url=f'http://127.0.0.1:{PORT}/v1'
if cur.rstrip('/').endswith(':3425/v1'):
    res=put({'baseURL':proxy_url})
    if caps: put({'availableModels':caps})
    print('      baseURL: 3425 ->', PORT, ', 能力缓存已保留', len(caps), '个模型')
elif cur.rstrip('/') == proxy_url.rstrip('/'):
    print('      baseURL 已是', proxy_url, ', 能力缓存', len(caps), '个模型')
else:
    print('      baseURL 非默认值，未修改：', cur)
PY
else
  echo "[4/5] 跳过代理（需要时重跑：./install.sh --with-proxy）"
  echo "[5/5] 完成"
fi

if [ "$WITH_HERDR" = "1" ]; then
  echo "[+] 安装 Herdr 破甲层（全局指令 + Claude Code 走代理）"
  "$ROOT/scripts/install-herdr.sh"
fi

echo
echo "验收："
echo "  curl -s $API/api/plugins | python3 -c \"import sys,json;print([(p['id'],p['status']) for p in json.load(sys.stdin)])\""
echo "  baishu status && baishu spoof dig marker.trustmebro.test TXT +short"
echo "  在 Alma 设置 → 插件 中确认「白枢」已启用，输入框左上应显示「⬡ 白枢 · 已启用」"
