#!/bin/bash
# Проверка release-сборки LegsBreaker перед упаковкой.
set -euo pipefail
P=/home/slava_prost/Проекты/GSBTZ-Browser
CHROME="$P/chromium/src/out/Release/chrome"

echo "==> Версия"
"$CHROME" --version

echo "==> Зависимости (ldd missing)"
ldd "$CHROME" 2>/dev/null | grep -i 'not found' || echo "OK: все lib найдены"

echo "==> Ресурсы"
for f in chrome_100_percent.pak chrome_200_percent.pak resources.pak icudtl.dat v8_context_snapshot.bin; do
  test -f "$P/chromium/src/out/Release/$f" && echo "  OK $f" || echo "  MISSING $f"
done

echo "==> Запуск с временным профилем"
TMP=$(mktemp -d /tmp/opencode/legsbreaker-release-XXXXXX)
trap 'kill "${PID:-}" 2>/dev/null || true; rm -rf "$TMP"' EXIT
env DISPLAY=:0 "$CHROME" --ozone-platform=x11 --no-first-run \
  --no-default-browser-check --remote-debugging-port=9223 \
  --user-data-dir="$TMP" > /tmp/opencode/release-verify.log 2>&1 &
PID=$!
sleep 6
curl -s http://127.0.0.1:9223/json/list | python3 -c '
import json,sys
d=json.load(sys.stdin)
for x in d:
    if x["type"]=="page": print("  target:",x["url"],"|",x["title"])
'
echo "==> Проверено"
