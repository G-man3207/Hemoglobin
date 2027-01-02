#!/bin/bash
mkdir -p out films; P=$PWD/.github/probe; T=https://test-videos.co.uk/vids/bigbuckbunny; B=Big_Buck_Bunny_1080_10s_5MB
get() { curl -sfL -m 120 -o films/$1 $T/$2 || echo "no film $1"; }
get h264.mp4 mp4/h264/1080/$B.mp4; get hevc.mp4 mp4/h265/1080/$B.mp4; get av1.mp4 mp4/av1/1080/$B.mp4; get vp9.webm webm/vp9/1080/$B.webm
which ffmpeg > /dev/null || HOMEBREW_NO_AUTO_UPDATE=1 brew install -q ffmpeg > /tmp/brew.txt 2>&1; f() { ffmpeg -v error -nostdin -y "$@" 2>&1 | head -3; }
f -i films/h264.mp4 -t 3 -an -c copy films/a-h264.mp4; f -i films/h264.mp4 -t 1 -an -vf scale=3840:2160 -c:v libx264 -preset veryfast -b:v 24M films/a-h264_4k.mp4; f -i films/hevc.mp4 -t 3 -an -c copy films/a-hevc.mp4; f -i films/vp9.webm -t 3 -an -c copy films/a-vp9.mp4; f -i films/av1.mp4 -t 3 -an -c copy films/a-av1.mp4
S=; for x in h264 h264_4k hevc vp9 av1; do python3 $P/packets.py films/a-$x.mp4 films/$x.pkt 2>&1 | tail -1; S="$S -Wl,-sectcreate,__FILMS,__$x,films/$x.pkt"; done
clang -O2 -fobjc-arc -arch arm64 -mmacosx-version-min=14.0 -Wno-deprecated-declarations -framework Cocoa -framework QuartzCore -framework Metal -framework VideoToolbox -framework CoreMedia -framework CoreVideo -framework IOSurface -framework IOKit -framework Accelerate $S -o out/trymac $P/trymac.m 2>&1 | grep -A3 "error" | head -40
codesign --force --sign - out/trymac 2>/dev/null; ls -la out/trymac; (cd out; ./trymac 8 > report.txt 2>&1); cat out/report.txt | cut -c1-700; rm -rf films; true
