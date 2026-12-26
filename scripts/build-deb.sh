#!/bin/bash
# LegsBreaker 158 — упаковка release-сборки в .deb для Debian/Ubuntu.
# Запускать после: autoninja -C out/Release chrome
set -euo pipefail

P=/home/slava_prost/Проекты/GSBTZ-Browser
SRC="$P/chromium/src"
VERSION=158.0.8127.88
PKG=legsbreaker_${VERSION}_amd64
WORK=/tmp/opencode/deb-build/$PKG
DEST="$P/dist"

echo "==> Подготовка $WORK"
rm -rf "$WORK"
mkdir -p "$WORK/DEBIAN" \
         "$WORK/usr/bin" \
         "$WORK/usr/lib/legsbreaker" \
         "$WORK/usr/share/applications" \
         "$WORK/usr/share/icons/hicolor/16x16/apps" \
         "$WORK/usr/share/icons/hicolor/32x32/apps" \
         "$WORK/usr/share/icons/hicolor/48x48/apps" \
         "$WORK/usr/share/icons/hicolor/128x128/apps" \
         "$WORK/usr/share/icons/hicolor/256x256/apps" \
         "$WORK/usr/share/doc/legsbreaker" \
         "$WORK/usr/share/man/man1"

echo "==> Копирование runtime-файлов release-сборки"
OUT="$SRC/out/Release"
for f in chrome chrome_crashpad_handler \
         chrome_100_percent.pak chrome_200_percent.pak resources.pak \
         icudtl.dat snapshot_blob.bin v8_context_snapshot.bin \
         libEGL.so libGLESv2.so libvulkan.so.1 libvk_swiftshader.so \
         libVkLayer_khronos_validation.so libVkICD_mock_icd.so \
         libqt5_shim.so libqt6_shim.so vk_swiftshader_icd.json; do
  [ -f "$OUT/$f" ] && cp -a "$OUT/$f" "$WORK/usr/lib/legsbreaker/"
done
for d in angledata extensions hyphen-data IwaKeyDistribution locales MEIPreload resources; do
  [ -d "$OUT/$d" ] && cp -a "$OUT/$d" "$WORK/usr/lib/legsbreaker/"
done

echo "==> Лаунчер"
cat > "$WORK/usr/bin/legsbreaker" <<'EOF'
#!/bin/sh
# LegsBreaker — launches the bundled Chromium-based binary with a clean profile.
exec /usr/lib/legsbreaker/chrome \
  --no-default-browser-check \
  --user-data-dir="${XDG_CONFIG_HOME:-$HOME/.config}/legsbreaker" \
  "$@"
EOF
chmod 0755 "$WORK/usr/bin/legsbreaker"

echo "==> Desktop entry"
cat > "$WORK/usr/share/applications/legsbreaker.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Version=1.0
Name=LegsBreaker
GenericName=Web Browser
Comment=Персональный браузер в стиле интернета 1998–2006
Exec=legsbreaker %U
TryExec=legsbreaker
Icon=legsbreaker
Terminal=false
MimeType=text/html;text/xml;application/xhtml+xml;application/xml;application/rss+xml;application/rdf+xml;image/gif;image/jpeg;image/png;x-scheme-handler/http;x-scheme-handler/https;x-scheme-handler/ftp;
StartupNotify=true
Categories=Network;WebBrowser;
EOF

echo "==> Иконки"
ICONS="$SRC/chrome/app/theme/chromium/linux"
cp "$ICONS/product_logo_16.png"  "$WORK/usr/share/icons/hicolor/16x16/apps/legsbreaker.png" 2>/dev/null || \
  cp "$ICONS/product_logo_24.png" "$WORK/usr/share/icons/hicolor/16x16/apps/legsbreaker.png"
if [ -f "$ICONS/product_logo_32.png" ]; then
  cp "$ICONS/product_logo_32.png" "$WORK/usr/share/icons/hicolor/32x32/apps/legsbreaker.png"
elif command -v convert >/dev/null 2>&1; then
  convert "$ICONS/product_logo_32.xpm" "$WORK/usr/share/icons/hicolor/32x32/apps/legsbreaker.png"
else
  cp "$ICONS/product_logo_48.png" "$WORK/usr/share/icons/hicolor/32x32/apps/legsbreaker.png"
fi
cp "$ICONS/product_logo_48.png"  "$WORK/usr/share/icons/hicolor/48x48/apps/legsbreaker.png"
cp "$ICONS/product_logo_128.png" "$WORK/usr/share/icons/hicolor/128x128/apps/legsbreaker.png"
cp "$ICONS/product_logo_256.png" "$WORK/usr/share/icons/hicolor/256x256/apps/legsbreaker.png"

echo "==> Метаданные пакета"
INSTALL_SIZE=$(du -sk "$WORK" | cut -f1)
cat > "$WORK/DEBIAN/control" <<EOF
Package: legsbreaker
Version: $VERSION
Section: web
Priority: optional
Architecture: amd64
Depends: libc6 (>= 2.31), libglib2.0-0, libnss3, libx11-6, libxcb1, libatk1.0-0, libatk-bridge2.0-0, libgtk-3-0, libgbm1, libasound2, libxkbcommon0, libxcomposite1, libxdamage1, libxext6, libxfixes3, libxrandr2, libpango-1.0-0, libcairo2, libdbus-1-3, libexpat1, libfontconfig1, libfreetype6, libdrm2
Maintainer: SlavaProst <slavaprost@users.noreply.github.com>
Description: Персональный браузер LegsBreaker
 Браузер на базе Chromium 158 в эстетике русскоязычного интернета
 1998-2006: Win98/IE6 тема, Tahoma, gsbtz.site как стартовая страница.
Installed-Size: $INSTALL_SIZE
EOF

echo "==> Документация"
cat > "$WORK/usr/share/doc/legsbreaker/README" <<'EOF'
LegsBreaker 158.0.8127.88
=========================

Персональный браузер на базе Chromium 158 в эстетике 1998-2006.
Стартовая страница и скрытый редирект: https://gsbtz.site

Запуск: legsbreaker [URL]
Профиль по умолчанию: ~/.config/legsbreaker

Основано на открытом исходном коде проекта Chromium
(https://www.chromium.org/). Используемые части распространяются
по лицензии BSD-style; см. /usr/share/doc/legsbreaker/copyright.
EOF

cat > "$WORK/usr/share/doc/legsbreaker/copyright" <<'EOF'
Format: https://www.debian.org/doc/packaging-manuals/copyright-format/1.0/
Upstream-Name: LegsBreaker
Source: https://gsbtz.site

Files: *
Copyright: 2026 The LegsBreaker Authors
           2013 The Chromium Authors
License: BSD-3-clause
 Redistribution and use in source and binary forms, with or without
 modification, are permitted provided that the following conditions are met:
  * Redistributions of source code must retain the above copyright notice.
  * Redistributions in binary form must reproduce the above copyright notice.
  * Neither the name of the copyright holder nor contributors may be used to
    endorse or promote products derived from this software without permission.
 THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS "AS IS".
EOF

cat > "$WORK/usr/share/man/man1/legsbreaker.1" <<'EOF'
.TH LEGSBREAKER 1 "2026" "LegsBreaker 158"
.SH NAME
legsbreaker \- персональный браузер в стиле 1998-2006
.SH SYNOPSIS
.B legsbreaker
.RI [ URL ]
.SH DESCRIPTION
.B LegsBreaker
— браузер на базе Chromium 158 с темой Windows 98/IE6.
Стартовая страница зафиксирована: https://gsbtz.site.
.SH FILES
.I ~/.config/legsbreaker
\- каталог профиля по умолчанию.
.SH SEE ALSO
https://gsbtz.site
EOF
gzip -9 "$WORK/usr/share/man/man1/legsbreaker.1"

echo "==> Права"
find "$WORK" -type d -exec chmod 0755 {} +
find "$WORK/usr/lib/legsbreaker" -type f -exec chmod 0644 {} +
chmod 0755 "$WORK/usr/lib/legsbreaker/chrome" 2>/dev/null || true
chmod 0755 "$WORK/usr/lib/legsbreaker/chrome_crashpad_handler" 2>/dev/null || true
chmod 4755 "$WORK/usr/lib/legsbreaker/chrome-sandbox" 2>/dev/null || true

echo "==> Сборка .deb"
mkdir -p "$DEST"
if command -v dpkg-deb >/dev/null 2>&1; then
  dpkg-deb --build --root-owner-group "$WORK" "$DEST/${PKG}.deb"
else
  # Ручная сборка .deb без dpkg (ar + tar), для систем без dpkg-deb.
  cd "$WORK"
  tar --numeric-owner --owner=0 --group=0 -czf /tmp/opencode/deb-build/control.tar.gz ./DEBIAN
  find usr -type f -o -type l | sort > /tmp/opencode/deb-build/data.list
  tar --numeric-owner --owner=0 --group=0 -czf /tmp/opencode/deb-build/data.tar.gz -T /tmp/opencode/deb-build/data.list
  printf '2.0\n' > /tmp/opencode/deb-build/debian-binary
  cd /tmp/opencode/deb-build
  rm -f "$DEST/${PKG}.deb"
  ar r "$DEST/${PKG}.deb" debian-binary control.tar.gz data.tar.gz
fi

echo "==> Готово: $DEST/${PKG}.deb"
ls -lh "$DEST/${PKG}.deb"
