#!/usr/bin/env bash
# ユーザー領域へインストール（root不要）
set -euo pipefail
HERE="$(dirname "$(readlink -f "$0")")"
PREFIX="${PREFIX:-$HOME/.local/opt/nagisinnra}"
mkdir -p "$PREFIX" "$HOME/.local/bin" "$HOME/.local/share/applications"
cp -a "$HERE"/. "$PREFIX"/
ln -sf "$PREFIX/nagisinnra" "$HOME/.local/bin/nagisinnra"
sed "s|@PREFIX@|$PREFIX|g" "$PREFIX/nagisinnra.desktop.in" > "$HOME/.local/share/applications/nagisinnra.desktop"
update-desktop-database "$HOME/.local/share/applications" 2>/dev/null || true
echo "Installed: $PREFIX  (run: nagisinnra)"
