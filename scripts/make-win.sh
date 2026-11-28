#!/usr/bin/env bash
# Windows (x64) 向け: インストーラー exe + ポータブル zip を作る。Linux / WSL で実行。
#   必要: curl, 7z (p7zip-full), makensis (nsis), zip
#   sudo apt install curl p7zip-full nsis zip
#   VERSION=0.3.1 CHANNEL=firefox-esr-latest-ssl LANG_CODE=ja ./scripts/make-win.sh
set -euo pipefail
cd "$(dirname "$0")/.."
ROOT="$(pwd)"

VERSION="${VERSION:-0.3.1}"
CHANNEL="${CHANNEL:-firefox-latest-ssl}"
LANG_CODE="${LANG_CODE:-ja}"
WORK="$ROOT/dist/win"
APPDIR="$WORK/Nagisinnra"

need() { command -v "$1" >/dev/null || { echo "$1 が必要です ($2)"; exit 1; }; }
need curl "sudo apt install curl"
need 7z "sudo apt install p7zip-full"
need makensis "sudo apt install nsis"
need zip "sudo apt install zip"
need python3 "sudo apt install python3"
need unzip "sudo apt install unzip"

rm -rf "$WORK" && mkdir -p "$WORK"

echo "▸ Firefox (Windows) を取得 ($CHANNEL / $LANG_CODE)"
curl -fL --retry 3 --retry-delay 5 "https://download.mozilla.org/?product=${CHANNEL}&os=win64&lang=${LANG_CODE}" -o "$WORK/firefox-setup.exe"

echo "▸ インストーラーから本体(core/)を取り出す"
7z x -y -o"$WORK/extract" "$WORK/firefox-setup.exe" >/dev/null
[ -d "$WORK/extract/core" ] || { echo "core/ が見つかりません。インストーラーの構造が変わった可能性があります"; exit 1; }
mv "$WORK/extract/core" "$APPDIR"
rm -rf "$WORK/extract" "$WORK/firefox-setup.exe"

echo "▸ 不要物を削除"
( cd "$APPDIR" && rm -rf crashreporter.exe crashreporter.ini crashhelper.exe pingsender.exe minidump-analyzer.exe \
    default-browser-agent.exe updater.exe updater.ini update-settings.ini precomplete removed-files \
    maintenanceservice.exe maintenanceservice_installer.exe uninstall 2>/dev/null || true )

echo "▸ 使わない内蔵機能を削除 (起動と常駐を軽く)"
( cd "$APPDIR/browser/features" 2>/dev/null && rm -f screenshots@mozilla.org.xpi formautofill@mozilla.org.xpi \
    webcompat-reporter@mozilla.org.xpi pictureinpicture@mozilla.org.xpi || true )

echo "▸ Nagisinnra を重ねる"
cp -a overlay/. "$APPDIR"/
echo "▸ Firefox のロゴを Nagisinnra のロゴに差し替え"
python3 scripts/rebrand.py "$APPDIR" packaging/branding
cp packaging/nagisinnra.ico "$APPDIR"/

echo "▸ ランチャー (Nagisinnra.exe)"
makensis -V2 -DOUT="$APPDIR/Nagisinnra.exe" -DICON="$ROOT/packaging/nagisinnra.ico" packaging/windows/launcher.nsi

if [ "${ONLY_EXE:-0}" != "1" ]; then
echo "▸ ポータブル zip"
PORT="$WORK/portable/Nagisinnra"
mkdir -p "$WORK/portable" && cp -a "$APPDIR" "$PORT"
echo "このファイルがあるとプロファイルを同じフォルダの profile/ に保存します。" > "$PORT/portable.txt"
( cd "$WORK/portable" && zip -qr -9 "$WORK/Nagisinnra-win64-portable-${VERSION}.zip" Nagisinnra )
rm -rf "$WORK/portable"
fi

echo "▸ インストーラー"
makensis -V2 -DOUT="$WORK/Nagisinnra-Setup-${VERSION}.exe" -DSRC="$APPDIR" \
  -DICON="$ROOT/packaging/nagisinnra.ico" -DVERSION="$VERSION" packaging/windows/installer.nsi

ls -lh "$WORK"/*.exe
