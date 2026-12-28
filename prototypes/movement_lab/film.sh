#!/bin/sh
# film.sh <game> <trial> <out folder> [film.gd args]: normal speed, then a quarter of it, as one mp4.
d=$(cd "$(dirname "$0")" && pwd); game=$1; name=$2; out=$3; shift 3
every=1; for a in "$@"; do case $a in --every=*) every=${a#--every=};; esac; done
left=${LEFT:-VAELORN HOJE}; right=${RIGHT:-EM TESTE}; tmp=$(mktemp -d)
VK_ICD_FILENAMES=${VK_ICD_FILENAMES:-/opt/lavapipe/lvp_icd.json} xvfb-run -a godot --rendering-method forward_plus --path "$game" --script "$d/film.gd" -- \
  --trial="$name" --frames="$tmp" "$@" > "$tmp/log" 2>&1
grep -E "SCRIPT ERROR|Parse" "$tmp/log"
mkdir -p "$out"
word="fontsize=30:fontcolor=0x1a1a1a:y=16:fontfile=$(fc-match -f '%{file}' sans)"
ffmpeg -v error -y -framerate $((60 / every)) -i "$tmp/%04d.jpg" -filter_complex "[0:v]drawtext=text='$left':x=20:$word,drawtext=text='$right':x=820:$word,split[a][b];[b]setpts=$((4 / every))*PTS,drawtext=text='1/$((4 / every))':x=w-70:$word[c];[a][c]concat=n=2:v=1[v]" -map "[v]" -r 60 -c:v libx264 -crf 21 -preset fast -pix_fmt yuv420p "$out/$name.mp4"
rm -r "$tmp"
