#!/usr/bin/env bash
# Flux synthétiques (mire ffmpeg, aucun contenu réel) de l'essai TV (T12).
#
# Usage : tool/essai/flux_de_test.sh <dossier de sortie>
set -euo pipefail

out=${1:?usage: flux_de_test.sh <dossier>}
mkdir -p "$out"
cd "$out"
image=(-f lavfi -i "testsrc2=size=1280x720:rate=25")
son=(-f lavfi -i "sine=frequency=440" -f lavfi -i "sine=frequency=880")
h264=(-c:v libx264 -preset ultrafast -profile:v main -pix_fmt yuv420p -g 50)

# Direct TS, deux pistes audio.
ffmpeg -v error -y "${image[@]}" "${son[@]}" -map 0 -map 1 -map 2 \
  "${h264[@]}" -c:a aac -metadata:s:a:0 language=eng -metadata:s:a:1 language=fra \
  -t 120 direct.ts
# HLS dont l'adresse n'a pas d'extension.
ffmpeg -v error -y -i direct.ts -map 0:v -map 0:a:0 -c copy -hls_time 4 \
  -hls_playlist_type vod -hls_segment_filename 'seg%03d.ts' hls.m3u8
mv hls.m3u8 hls
# Son MP2 (chaînes TNT et satellite), sans décodeur sur l'émulateur.
ffmpeg -v error -y "${image[@]}" -f lavfi -i "sine=frequency=440" -t 60 \
  "${h264[@]}" -c:a mp2 mp2.ts
