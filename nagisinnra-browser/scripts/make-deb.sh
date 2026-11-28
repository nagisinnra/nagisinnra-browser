#!/usr/bin/env bash
# .deb を作る (amd64)。 /opt/nagisinnra に配置、/usr/bin/nagisinnra を提供。
#   ./scripts/make-deb.sh                 # dist/nagisinnra が無ければ make-dist.sh を先に実行
#   VERSION=0.2.0 ./scripts/make-deb.sh
set -euo pipefail
cd "$(dirname "$0")/.."

VERSION="${VERSION:-0.1.0}"
ARCH=amd64
SRC="${SRC:-dist/nagisinnra}"
NAME=nagisinnra-browser

[ -d "$SRC" ] || ./scripts/make-dist.sh
command -v dpkg-deb >/dev/null || { echo "dpkg-deb が必要です (Debian/Ubuntu 系で実行)"; exit 1; }

PKG="dist/deb/${NAME}_${VERSION}_${ARCH}"
rm -rf dist/deb
mkdir -p "$PKG/DEBIAN" "$PKG/opt" "$PKG/usr/bin" "$PKG/usr/share/applications" \
         "$PKG/usr/share/icons/hicolor/scalable/apps"

echo "▸ ファイルを配置"
cp -a "$SRC" "$PKG/opt/nagisinnra"
rm -f "$PKG/opt/nagisinnra/install.sh" "$PKG/opt/nagisinnra/nagisinnra.desktop.in" "$PKG/opt/nagisinnra/nagisinnra.svg"
ln -s /opt/nagisinnra/nagisinnra "$PKG/usr/bin/nagisinnra"
install -m644 packaging/nagisinnra.svg "$PKG/usr/share/icons/hicolor/scalable/apps/nagisinnra.svg"
chmod -R go-w "$PKG"

cat > "$PKG/usr/share/applications/nagisinnra.desktop" <<DESK
[Desktop Entry]
Type=Application
Name=Nagisinnra Browser
GenericName=Web Browser
Comment=静かで軽いブラウザ
Exec=nagisinnra %u
Icon=nagisinnra
Terminal=false
Categories=Network;WebBrowser;
MimeType=text/html;x-scheme-handler/http;x-scheme-handler/https;
StartupWMClass=Nagisinnra
StartupNotify=true
Actions=new-window;private-window;

[Desktop Action new-window]
Name=新しいウィンドウ
Exec=nagisinnra --new-window

[Desktop Action private-window]
Name=プライベートウィンドウ
Exec=nagisinnra --private-window
DESK

SIZE_KB=$(du -sk "$PKG" | cut -f1)
cat > "$PKG/DEBIAN/control" <<CTRL
Package: ${NAME}
Version: ${VERSION}
Section: web
Priority: optional
Architecture: ${ARCH}
Installed-Size: ${SIZE_KB}
Maintainer: Nagisinnra <nagisinnra@localhost>
Depends: libc6, libgtk-3-0t64 | libgtk-3-0, libasound2t64 | libasound2, libx11-xcb1, libxtst6, libdbus-glib-1-2
Recommends: fonts-noto-cjk, libpulse0
Provides: www-browser
Description: Nagisinnra Browser (凪) - quiet and light Firefox-based browser
 Firefox (Gecko) with a minimal Apple-like interface and a lightweight,
 low-background-activity configuration. Runs with its own profile.
CTRL

cat > "$PKG/DEBIAN/postinst" <<'POST'
#!/bin/sh
set -e
if [ "$1" = configure ]; then
  update-alternatives --install /usr/bin/x-www-browser x-www-browser /usr/bin/nagisinnra 40 || true
  update-alternatives --install /usr/bin/gnome-www-browser gnome-www-browser /usr/bin/nagisinnra 40 || true
  if command -v update-desktop-database >/dev/null 2>&1; then update-desktop-database -q /usr/share/applications || true; fi
  if command -v gtk-update-icon-cache >/dev/null 2>&1; then gtk-update-icon-cache -q -t /usr/share/icons/hicolor || true; fi
fi
exit 0
POST

cat > "$PKG/DEBIAN/prerm" <<'PRE'
#!/bin/sh
set -e
if [ "$1" = remove ] || [ "$1" = deconfigure ]; then
  update-alternatives --remove x-www-browser /usr/bin/nagisinnra || true
  update-alternatives --remove gnome-www-browser /usr/bin/nagisinnra || true
fi
exit 0
PRE

cat > "$PKG/DEBIAN/postrm" <<'POSTRM'
#!/bin/sh
set -e
if command -v update-desktop-database >/dev/null 2>&1; then update-desktop-database -q /usr/share/applications || true; fi
if command -v gtk-update-icon-cache >/dev/null 2>&1; then gtk-update-icon-cache -q -t /usr/share/icons/hicolor || true; fi
exit 0
POSTRM
chmod 755 "$PKG/DEBIAN/postinst" "$PKG/DEBIAN/prerm" "$PKG/DEBIAN/postrm"

echo "▸ パッケージ化"
dpkg-deb --root-owner-group -Zxz --build "$PKG" dist/
ls -lh dist/*.deb
echo "インストール: sudo apt install ./dist/${NAME}_${VERSION}_${ARCH}.deb"
