#!/usr/bin/env bash
# 簡易ベンチ: ①起動→空ページ描画までの秒数 ②タブ5枚ぶんの常駐メモリ(RSS合計)
# 使い方: ./scripts/bench.sh /opt/nagisinnra [比較用の firefox バイナリ]
# ※ 目安用。毎回ばらつくので数回回して見てください。
set -euo pipefail

bench() {
  local dir="$1" bin prof t0 t1 pids rss=0 p
  bin="$dir"; [ -d "$dir" ] && bin="$dir/firefox"
  prof="$(mktemp -d)"
  if [ -d "$dir/browser/defaults/profile/chrome" ]; then cp -r "$dir/browser/defaults/profile/chrome" "$prof/"; fi

  t0=$(date +%s.%N)
  "$bin" --profile "$prof" --headless --screenshot "$prof/s.png" about:blank >/dev/null 2>&1 || true
  t1=$(date +%s.%N)
  awk -v a="$t0" -v b="$t1" 'BEGIN{printf "  起動→描画: %.2f 秒\n", b-a}'

  "$bin" --profile "$prof" --headless about:blank about:support about:config about:preferences about:memory >/dev/null 2>&1 &
  sleep 12
  pids=$(pgrep -f "$prof" || true)
  for p in $pids; do rss=$((rss + $(ps -o rss= -p "$p" 2>/dev/null || echo 0))); done
  echo "  メモリ(RSS合計): $((rss / 1024)) MB  (プロセス数: $(echo "$pids" | wc -w))"
  pkill -f "$prof" 2>/dev/null || true
  rm -rf "$prof"
}

echo "▸ Nagisinnra: $1";  bench "$1"
if [ "${2:-}" ]; then echo "▸ 比較: $2"; bench "$2"; fi
