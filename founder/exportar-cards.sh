#!/usr/bin/env bash
# Exporta cada card de cards.html em PNG no tamanho do Instagram.
# Uso: bash founder/exportar-cards.sh
set -u
cd "$(dirname "$0")"
CHROME="/c/Program Files/Google/Chrome/Application/chrome.exe"
HERE="$(pwd | sed 's|^/\([a-z]\)|\1:|')"   # /c/... -> c:/...
URL="file:///$HERE/cards.html"
OUT="imagens/cards"; mkdir -p "$OUT"
# o Chrome do Windows nao entende caminho relativo em --screenshot: tem que ser absoluto
OUTWIN="$HERE/$OUT"

shot() { # $1=card  $2=largura  $3=altura
  "$CHROME" --headless=new --disable-gpu --hide-scrollbars \
    --force-device-scale-factor=1 --virtual-time-budget=4000 \
    --window-size="$2,$3" --screenshot="$OUTWIN/$1.png" "$URL#$1" 2>/dev/null
  echo "$1.png  $(du -h "$OUT/$1.png" 2>/dev/null | cut -f1)"
}

for c in c1 c2 c3 c4 c5 c6 c7 c8 c9 c10; do shot "$c" 1080 1350; done
for s in s1 s2 s3 s4; do shot "$s" 1080 1920; done
echo "pronto: $OUT"
