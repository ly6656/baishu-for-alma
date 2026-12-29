#!/usr/bin/env bash
# 白枢 · Herdr 破甲层卸载（委托 plugin/bin/herdr-sync.mjs，与面板开关同源）
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
node "$ROOT/plugin/bin/herdr-sync.mjs" off
