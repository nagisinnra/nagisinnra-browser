#!/usr/bin/env bash
# 公式Firefox(Linux x86_64)を取得 → 不要物を削除 → Nagisinnraのテーマ/設定を重ねる
#   CHANNEL=firefox-esr-latest-ssl ./scripts/make-dist.sh   # ESR を使う場合
#   LANG_CODE=en-US ./scripts/make-dist.sh                  # 言語 (既定 ja)
set -euo pipefail
cd "$(dirname "$0")/.."

CHANNEL="${CHANNEL:-firefox-latest-ssl}"
LANG_CODE="${LANG_CODE:-ja}"
OUT=dist/nagisinnra

rm -rf "$OUT" dist/*.tar.xz dist/firefox.tar && mkdir -p "$OUT"
echo "▸ Firefox を取得 ($CHANNEL / $LANG_CODE)"
curl -fL "https://download.mozilla.org/?product=${CHANNEL}&os=linux64&lang=${LANG_CODE}" -o dist/firefox.tar
tar -xf dist/firefox.tar -C "$OUT" --strip-components=1
rm dist/firefox.tar

echo "▸ 不要物を削除"
( cd "$OUT" && rm -rf crashreporter crashreporter.ini crashhelper pingsender minidump-analyzer \
    updater updater.ini update-settings.ini precomplete removed-files 2>/dev/null || true )

echo "▸ Nagisinnra を重ねる"
cp -a overlay/. "$OUT"/
cp packaging/nagisinnra packaging/nagisinnra.desktop.in packaging/nagisinnra.svg packaging/install.sh "$OUT"/
chmod +x "$OUT/nagisinnra" "$OUT/install.sh"

echo "▸ 圧縮"
tar -C dist -cJf dist/nagisinnra-browser-linux-x86_64.tar.xz nagisinnra
du -sh "$OUT" dist/*.tar.xz
echo "完了: tar xf → ./nagisinnra/install.sh"
