#!/usr/bin/env bash
# Exporta a camada de texto do reel em PNG com fundo transparente.
# Uso: bash founder/exportar-gancho.sh
set -u
cd "$(dirname "$0")"
CHROME="/c/Program Files/Google/Chrome/Application/chrome.exe"
HERE="$(pwd | sed 's|^/\([a-z]\)|\1:|')"   # /c/... -> c:/...
OUT="imagens/cards"; mkdir -p "$OUT"
"$CHROME" --headless=new --disable-gpu --hide-scrollbars \
  --force-device-scale-factor=1 --virtual-time-budget=5000 \
  --default-background-color=00000000 \
  --window-size=1080,1920 \
  --screenshot="$HERE/$OUT/gancho-reel.png" \
  "file:///$HERE/gancho-reel.html" 2>/dev/null
echo "gancho-reel.png  $(du -h "$OUT/gancho-reel.png" 2>/dev/null | cut -f1)"
