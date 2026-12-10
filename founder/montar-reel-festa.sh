#!/usr/bin/env bash
# Monta o reel da peca de festa (post 4) a partir dos sete brutos da Edite:
# oito cortes em tres enquadramentos + o gancho queimado na abertura.
# Uso: bash founder/montar-reel-festa.sh [pasta-dos-brutos]
set -eu
cd "$(dirname "$0")"
B="${1:-/d/usuario/Download}"
P="$B/WhatsApp Video 2026-12-04 at 09.26"
GANCHO="imagens/cards/gancho-festa.png"
OUT="pronto/reel-festa/reel-festa.mp4"
mkdir -p "$(dirname "$OUT")"

# Os brutos sao 576x1024. Fechar o quadro e cortar pixel e depois ampliar,
# entao o mais fechado para em 1.22x: alem disso a imagem borra.
#   cheio  z=1.00  576x1024
#   medio  z=1.15  500x890
#   perto  z=1.22  472x838
# corte()  $1=input  $2=entra  $3=sai  $4=crop w:h:x:y
corte(){ echo "[$1:v]trim=$2:$3,setpts=PTS-STARTPTS,crop=$4,scale=1080:1920:flags=lanczos,setsar=1"; }

# O 09.26.15 entra duas vezes (abre e fecha): repetir o input sai mais barato
# que um split, e o ffmpeg reaproveita o decode.
ffmpeg -v error \
  -i "$P.15.mp4"     -i "$P.16.mp4" -i "$P.12.mp4" -i "$P.11 (1).mp4" \
  -i "$P.03.mp4"     -i "$P.11.mp4" -i "$P.02.mp4" -i "$P.15.mp4" \
  -loop 1 -i "$GANCHO" \
  -f lavfi -i anullsrc=channel_layout=stereo:sample_rate=48000 \
  -filter_complex "
    $(corte 0 0.8  4.3  576:1024:0:0)[s1];
    $(corte 1 5.5  8.0  500:890:50:67)[s2];
    $(corte 2 0.3  2.3  472:838:40:0)[s3];
    $(corte 3 0.05 1.28 472:838:40:40)[s4];
    $(corte 4 0.9  3.3  500:890:30:67)[s5];
    $(corte 5 0.7  3.3  576:1024:0:0)[s6];
    $(corte 6 0.5  3.3  500:890:20:67)[s7];
    $(corte 7 8.6  10.45 576:1024:0:0)[s8];
    [s1][s2][s3][s4][s5][s6][s7][s8]concat=n=8:v=1:a=0,unsharp=5:5:0.55:5:5:0[v];
    [8:v]format=rgba,fade=t=out:st=2.6:d=0.6:alpha=1[ov];
    [v][ov]overlay=0:0:shortest=1,format=yuv420p[out]" \
  -map "[out]" -map 9:a -shortest \
  -c:v libx264 -crf 20 -preset slow -r 30 \
  -c:a aac -b:a 128k -movflags +faststart "$OUT" -y
echo "$OUT  $(du -h "$OUT" | cut -f1)  $(ffprobe -v error -show_entries format=duration -of default=nw=1:nk=1 "$OUT")s"
