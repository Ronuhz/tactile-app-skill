#!/bin/bash
# Lays a screen recording out as one picture, so a movement can be checked frame by frame:
#   ./frames.sh run.mp4 sheet.png [start seconds] [length] [frames per second]
set -euo pipefail
in=$1 out=$2 from=${3:-0} long=${4:-2} fps=${5:-12}
n=$(awk "BEGIN { print int($long * $fps + 0.999) }"); rows=$(( (n + 7) / 8 ))
ffmpeg -v error -y -ss "$from" -t "$long" -i "$in" -vf "fps=$fps,scale=240:-1,tile=8x$rows" -frames:v 1 "$out"
echo "$out: $n frames, left to right, top to bottom"
