#!/usr/bin/env bash
# Exporta a camada de texto do reel em PNG com fundo transparente.
# Uso: bash founder/exportar-gancho.sh [nome-do-html-sem-extensao]   (padrao: gancho-reel)
set -u
cd "$(dirname "$0")"
CHROME="/c/Program Files/Google/Chrome/Application/chrome.exe"
HERE="$(pwd | sed 's|^/\([a-z]\)|\1:|')"   # /c/... -> c:/...
NOME="${1:-gancho-reel}"
OUT="imagens/cards"; mkdir -p "$OUT"
"$CHROME" --headless=new --disable-gpu --hide-scrollbars \
  --force-device-scale-factor=1 --virtual-time-budget=5000 \
  --default-background-color=00000000 \
  --window-size=1080,1920 \
  --screenshot="$HERE/$OUT/$NOME.png" \
  "file:///$HERE/$NOME.html" 2>/dev/null
echo "$NOME.png  $(du -h "$OUT/$NOME.png" 2>/dev/null | cut -f1)"
