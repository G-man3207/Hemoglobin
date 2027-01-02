#!/bin/bash
mkdir -p out films; sw_vers | tail -2; sysctl -n machdep.cpu.brand_string hw.ncpu; P=$PWD/.github/probe; T=https://test-videos.co.uk/vids/bigbuckbunny; B=Big_Buck_Bunny_1080_10s_5MB
clang -O2 -fobjc-arc -Wno-deprecated-declarations -framework Foundation -framework VideoToolbox -framework CoreMedia -framework CoreVideo -framework IOSurface -o /tmp/chip $P/chip.m 2>&1 | grep "error" | head
get() { curl -sfL -m 120 -o films/$1 $T/$2 || echo "no film $1"; }
get h264.mp4 mp4/h264/1080/$B.mp4; get hevc.mp4 mp4/h265/1080/$B.mp4; get av1.mp4 mp4/av1/1080/$B.mp4; get vp9.webm webm/vp9/1080/$B.webm
which ffmpeg > /dev/null || HOMEBREW_NO_AUTO_UPDATE=1 brew install -q ffmpeg > /tmp/brew.txt 2>&1; ffmpeg -version | head -1 | cut -c1-60
f() { ffmpeg -v error -nostdin -y "$@" 2>&1 | head -3; }
f -i films/vp9.webm -an -c copy films/vp9.mp4
f -i films/h264.mp4 -t 3 -an -vf scale=3840:2160 -c:v libx264 -preset veryfast -b:v 16M films/h264-4k.mp4; f -i films/h264.mp4 -t 3 -an -vf scale=1280:720 -c:v libx264 -preset veryfast films/h264-720.mp4
f -i films/h264.mp4 -t 3 -an -pix_fmt yuv420p10le -c:v libx264 -preset veryfast films/h264-10.mp4; f -i films/h264.mp4 -t 3 -an -pix_fmt yuv420p10le -c:v libx265 -tag:v hvc1 -x265-params log-level=error -preset veryfast films/hevc-10.mp4
f -i films/h264.mp4 -t 3 -an -vf scale=1280:720 -c:v libvpx-vp9 -deadline realtime -cpu-used 8 -b:v 2M films/vp9-720.mp4; f -i films/h264.mp4 -t 2 -an -pix_fmt yuv420p10le -c:v libvpx-vp9 -deadline realtime -cpu-used 8 -b:v 4M films/vp9-10.mp4
for x in films/*.mp4; do python3 $P/packets.py $x ${x%.mp4}.pkt 2>&1 | tail -1; done
echo "--- what this Mac has"; /tmp/chip
who() { ps -Ao pid,time,comm | grep -i "VTDecoder\|videocodec\|coremedia\|/chip$" | grep -v grep | awk '{ n = split($2, t, "[:.]"); print $1, (t[n - 2] * 60 + t[n - 1]) * 1000 + t[n] * 10, $3 }'; }
for x in h264 hevc vp9 av1 h264-4k; do echo "--- $x"; who > /tmp/a; /tmp/chip films/$x.pkt; who > /tmp/b; awk 'NR == FNR { a[$1] = $2; next } $2 - a[$1] > 0 { print "  of the processor elsewhere, for all of that:", $2 - a[$1], "ms", $3 }' /tmp/a /tmp/b; done
for x in h264-10 hevc-10 vp9-10; do echo "--- $x, 10 bits"; DEEP=1 MOST=40 /tmp/chip films/$x.pkt; echo "  and asked for 8:"; MOST=20 /tmp/chip films/$x.pkt | grep "one after"; done
for x in h264 hevc vp9 av1; do echo "--- $x, the same pictures as ffmpeg makes?"; MOST=120 /tmp/chip films/$x.pkt sum | grep "^SUM" | sort -k2 -n | cut -d' ' -f3 > /tmp/ours; ffmpeg -v error -nostdin -i films/$x.mp4 -frames:v 120 -pix_fmt nv12 -f framemd5 - 2>/dev/null | grep -v "^#" | awk '{ print $NF }' > /tmp/theirs; echo "  of $(wc -l < /tmp/ours) pictures $(grep -cxFf /tmp/theirs /tmp/ours) are the same"; done
for x in h264 hevc vp9 av1; do echo "--- $x, broken packets"; MOST=60 /tmp/chip films/$x.pkt broken | grep -v session; echo "--- $x, a jump"; MOST=90 /tmp/chip films/$x.pkt jump | grep -v session; done
echo "--- another size: H.264"; /tmp/chip films/h264.pkt sizes films/h264-720.pkt; echo "--- another size: VP9"; /tmp/chip films/vp9.pkt sizes films/vp9-720.pkt
echo "--- what a locked process needs"; python3 $P/rights.py films/h264.pkt films/hevc.pkt films/vp9.pkt films/av1.pkt; ls ~/Library/Logs/DiagnosticReports 2>/dev/null | grep -i "VT\|chip" | head; rm -rf films; true
