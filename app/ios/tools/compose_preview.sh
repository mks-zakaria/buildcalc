#!/bin/zsh
# Edits the App Store preview: raw.mov (tools/record_preview.sh) + stills (make_preview_assets.swift)
# -> preview.mp4, 886×1920, 30 fps, H.264, silent stereo AAC (App Store Connect rejects a preview
# with no audio track), 15–30 s.
#   tools/compose_preview.sh <dir with raw.mov, cuts.txt, assets/>
# cuts.txt: one "start end" (seconds in raw.mov; trimmed in the filter, because -ss seeking in the
# simulator's variable-frame-rate recording lands seconds off) per feature, in caption order. Idle frames inside
# each cut are squeezed out and the last frame is held 1.2 s so the result can be read.
set -e
D=${1:?dir}; cd "$D"
i=0; list=()
while read a b; do
  i=$((i+1))
  ffmpeg -nostdin -v error -y -i raw.mov -vf \
    "trim=start=${a}:end=${b},setpts=PTS-STARTPTS,fps=30,mpdecimate=hi=64*24:lo=64*10:frac=0.2:max=10,setpts=N/30/TB,tpad=stop_mode=clone:stop_duration=1.2,scale=682:1482:flags=lanczos,setsar=1" \
    -an -c:v libx264 -preset slow -crf 14 -pix_fmt yuv420p seg$i.mp4
  list+=(seg$i.mp4)
done < cuts.txt
# timeline of each caption
t=0; enables=()
for s in $list; do
  d=$(ffprobe -v error -show_entries format=duration -of csv=p=0 $s)
  enables+=("between(t,$t,$(python3 -c "print($t+$d)"))"); t=$(python3 -c "print($t+$d)")
done
echo "total $t s"
inputs=(-loop 1 -i assets/bg.png -loop 1 -i assets/mask.png)
for s in $list; do inputs+=(-i $s); done
for k in $(seq 1 $i); do inputs+=(-loop 1 -i assets/cap$k.png); done
n=$i
fc="[0]format=rgb24[bg];[1]format=gray,scale=682:1482[m];"
for k in $(seq 1 $n); do fc+="[$((k+1))]"; done
fc+="concat=n=$n:v=1:a=0,format=rgba[v];[v][m]alphamerge[vm];[bg][vm]overlay=102:380:shortest=1[o0];"
for k in $(seq 1 $n); do
  fc+="[o$((k-1))][$((n+1+k))]overlay=0:0:enable='${enables[$k]}'[o$k];"
done
fc+="[o$n]format=yuv420p,fps=30[out]"
ffmpeg -v error -y "${inputs[@]}" -f lavfi -i anullsrc=channel_layout=stereo:sample_rate=48000 \
  -filter_complex "$fc" -map "[out]" -map $((2+2*n)):a -t $t \
  -c:v libx264 -profile:v high -level 4.0 -preset slow -crf 16 -r 30 -c:a aac -b:a 256k -movflags +faststart preview.mp4
ffprobe -v error -show_entries stream=codec_name,width,height,r_frame_rate:format=duration -of compact preview.mp4
