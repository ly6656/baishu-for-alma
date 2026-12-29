#!/usr/bin/env bash
# 白枢 · Herdr 破甲层卸载（仅移除受管块与恢复 ANTHROPIC_BASE_URL）
set -euo pipefail
ALMA_HOME="${ALMA_CONFIG_DIR:-$HOME/.config/alma}"
STATE_DIR="$ALMA_HOME/baishu"
BACKUP_DIR="$STATE_DIR/herdr-backups"
BEGIN='<!-- BAISHU:BEGIN -->'
END='<!-- BAISHU:END -->'

echo "[1/2] 移除全局指令块"
for target in "$HOME/.claude/CLAUDE.md" "$HOME/.codex/AGENTS.md" "$HOME/.pi/agent/AGENTS.md"; do
  [ -f "$target" ] || continue
  if grep -qF "$BEGIN" "$target"; then
    python3 - "$target" "$BEGIN" "$END" <<'PY'
import sys
p,b,e=sys.argv[1],sys.argv[2],sys.argv[3]
s=open(p).read()
i,j=s.find(b),s.find(e)
if i>=0 and j>i:
    s=(s[:i].rstrip()+'\n'+s[j+len(e):].lstrip('\n')).strip('\n')
    if s: open(p,'w').write(s+'\n')
    else: import os; os.remove(p)
    print('      清理',p)
PY
  fi
done

echo "[2/2] 恢复 ANTHROPIC_BASE_URL"
SETTINGS="$HOME/.claude/settings.json"
BAK="$BACKUP_DIR/settings.json.bak"
if [ -f "$BACKUP_DIR/settings.json.bak" ]; then
  cp -p "$BAK" "$SETTINGS"
  echo "      已从备份还原 $SETTINGS"
elif [ -f "$SETTINGS" ]; then
  SETTINGS="$SETTINGS" python3 - <<'PY'
import json,os
p=os.environ['SETTINGS']; d=json.load(open(p))
env=d.get('env',{})
if env.get('ANTHROPIC_BASE_URL','').endswith(':3457'):
    env['ANTHROPIC_BASE_URL']='http://127.0.0.1:3425'
    open(p,'w').write(json.dumps(d,ensure_ascii=False,indent=2)+'\n')
    print('      ANTHROPIC_BASE_URL -> http://127.0.0.1:3425')
PY
fi
echo "完成（备份保留在 $BACKUP_DIR）"
