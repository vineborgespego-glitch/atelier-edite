#!/usr/bin/env bash
# Monta o reel do couro a partir do bruto: 6 cortes em 3 enquadramentos + o gancho.
# Uso: bash founder/montar-reel-couro.sh "/caminho/do/bruto.mp4"
set -eu
cd "$(dirname "$0")"
BRUTO="${1:-/d/usuario/Download/WhatsApp Video 2026-12-03 at 14.47.37.mp4}"
GANCHO="imagens/cards/gancho-reel.png"
OUT="pronto/reel-couro/reel-couro-cortes.mp4"

# O bruto e 576x1024. Fechar o quadro e cortar pixel e depois ampliar, entao
# o mais fechado para em 1.22x: alem disso a imagem borra.
#   cheio  z=1.00  576x1024
#   medio  z=1.15  500x890
#   perto  z=1.22  472x838
# corte()  $1=entra  $2=sai  $3=crop w:h:x:y
corte(){ echo "[0:v]trim=$1:$2,setpts=PTS-STARTPTS,crop=$3,scale=1080:1920:flags=lanczos"; }

ffmpeg -v error -i "$BRUTO" -loop 1 -i "$GANCHO" \
  -f lavfi -i anullsrc=channel_layout=stereo:sample_rate=48000 \
  -filter_complex "
    $(corte 8.6  10.1 500:890:38:67)[s1];
    $(corte 0.8  1.9  472:838:52:113)[s2];
    $(corte 4.3  6.2  576:1024:0:0)[s3];
    $(corte 6.6  7.8  500:890:68:67)[s4];
    $(corte 10.6 12.3 500:890:38:67)[s5];
    $(corte 12.8 15.4 576:1024:0:0)[s6];
    [s1][s2][s3][s4][s5][s6]concat=n=6:v=1:a=0,unsharp=5:5:0.55:5:5:0[v];
    [1:v]format=rgba,fade=t=out:st=2.2:d=0.5:alpha=1[ov];
    [v][ov]overlay=0:0:shortest=1,format=yuv420p[out]" \
  -map "[out]" -map 2:a -shortest \
  -c:v libx264 -crf 20 -preset slow -r 30 \
  -c:a aac -b:a 128k -movflags +faststart "$OUT" -y
echo "$OUT  $(du -h "$OUT" | cut -f1)"
