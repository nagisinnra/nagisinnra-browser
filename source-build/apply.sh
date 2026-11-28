#!/usr/bin/env bash
# 使い方: ./source-build/apply.sh /path/to/firefox-source
# 次に:   cd <source> && ./mach bootstrap && ./mach build && ./mach package
# ※ 未検証の叩き台。ブランド置換・配置先は Firefox のバージョンに合わせて確認してください。
set -euo pipefail
SRC="${1:?Firefox ソースのパスを指定}"
HERE="$(cd "$(dirname "$0")/.." && pwd)"

# 1) ブランド: unofficial をコピーして名前を差し替え
cp -r "$SRC/browser/branding/unofficial" "$SRC/browser/branding/nagisinnra"
find "$SRC/browser/branding/nagisinnra" -type f \( -name '*.ftl' -o -name '*.dtd' -o -name '*.properties' -o -name '*.sh' -o -name '*.js' \) \
  -exec sed -i 's/Nightly/Nagisinnra/g; s/Mozilla Firefox/Nagisinnra Browser/g' {} +
echo "→ アイコン (browser/branding/nagisinnra/ 内のPNG/SVG) は自作のものに差し替えてください"

# 2) 既定プリファレンス
cat "$HERE/overlay/browser/defaults/preferences/nagisinnra.js" >> "$SRC/browser/app/profile/firefox.js"

# 3) policies.json はビルド後の distribution/ に置く / テーマは make-dist 相当で overlay を重ねる
echo "→ ビルド後、overlay/ を成果物の直下にコピーしてください (policies.json, defaults/profile)"

# 4) mozconfig
cp "$HERE/source-build/mozconfig" "$SRC/mozconfig"
echo "完了。"
