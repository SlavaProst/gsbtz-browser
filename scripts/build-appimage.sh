#!/bin/bash
# Сборка AppImage из готового .deb (исходники Chromium не нужны).
set -euo pipefail

P=/home/slava_prost/Проекты/GSBTZ-Browser
VERSION=158.0.8127.88
DEB="$P/dist/legsbreaker_${VERSION}_amd64.deb"
WORK=/tmp/opencode/appimage-build
APPDIR="$WORK/LegsBreaker.AppDir"
OUT="$P/dist/LegsBreaker-${VERSION}-x86_64.AppImage"
TOOL="${APPIMAGETOOL:-/tmp/opencode/appimagetool/appimagetool}"

if [ ! -f "$DEB" ]; then
  echo "Нет $DEB — сначала соберите deb: bash scripts/build-deb.sh" >&2
  exit 1
fi

if [ ! -x "$TOOL" ]; then
  echo "==> Скачивание appimagetool"
  mkdir -p "$(dirname "$TOOL")"
  curl -fL --retry 2 -o "$TOOL" \
    https://github.com/AppImage/appimagetool/releases/download/continuous/appimagetool-x86_64.AppImage
  chmod +x "$TOOL"
fi

echo "==> Распаковка .deb"
rm -rf "$WORK"
mkdir -p "$WORK/deb" "$APPDIR"
cd "$WORK/deb"
ar x "$DEB"
tar -xzf data.tar.gz -C "$APPDIR"

echo "==> AppRun"
cat > "$APPDIR/AppRun" <<'EOF'
#!/bin/sh
HERE="${APPDIR:-$(dirname "$(readlink -f "$0")")}"
exec "$HERE/usr/lib/legsbreaker/chrome" \
  --no-default-browser-check \
  --user-data-dir="${XDG_CONFIG_HOME:-$HOME/.config}/legsbreaker" \
  "$@"
EOF
chmod 0755 "$APPDIR/AppRun"

echo "==> Desktop-файл и иконка"
cp "$APPDIR/usr/share/applications/legsbreaker.desktop" "$APPDIR/legsbreaker.desktop"
cp "$APPDIR/usr/share/icons/hicolor/256x256/apps/legsbreaker.png" "$APPDIR/legsbreaker.png"

echo "==> Сборка AppImage"
cd "$P"
ARCH=x86_64 "$TOOL" --no-appstream "$APPDIR" "$OUT"

echo "==> Готово: $OUT"
ls -lh "$OUT"
sha256sum "$OUT"
