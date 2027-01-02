#!/bin/bash
. .github/mac-tools.sh; set +u
P=$PWD/.github/probe; clang -O2 -fobjc-arc -Wno-deprecated-declarations -framework Cocoa -framework QuartzCore -framework CoreVideo -framework IOSurface -o /tmp/planes $P/planes.m 2>&1 | grep error; swiftc -O -o /tmp/costs $P/costs.swift 2>&1 | grep error; clang -fobjc-arc -framework Cocoa -Wno-objc-method-access -o /tmp/screen2 $P/screen2.m 2>&1 | grep error
for fine in 0 1; do
  if [ $fine = 1 ]; then /tmp/screen2 1512 982 1 0 0 main & second=$!; sleep 7; fi; /tmp/screen2; sudo /tmp/costs 5
  for m in "rgb 60" "planes 60" "wrap 60" "rgb 30" "planes 30" "planes 60 3840 2160"; do set -- $m; echo "--- $m"; /tmp/planes $1 13 ${@:2} & x=$!; sleep 2.5; sudo /tmp/costs 8; wait $x; done
  for t in srgb 709 none; do /tmp/planes colours 5 1 $t & x=$!; sleep 3; screencapture -x -D 1 out/colours-$t-$fine.png; wait $x; python3 - out/colours-$t-$fine.png $t <<'W'
import sys, subprocess, struct, zlib
f = sys.argv[1]; subprocess.run(['sips', '-s', 'format', 'bmp', f, '--out', '/tmp/x.bmp'], capture_output=True); d = open('/tmp/x.bmp', 'rb').read(); o, w, h, b = struct.unpack_from('<I', d, 10)[0], *struct.unpack_from('<ii', d, 18), struct.unpack_from('<H', d, 28)[0] // 8
row = (w * b + 3) & ~3; at = lambda x, y: tuple(d[o + (y if h < 0 else abs(h) - 1 - y) * row + x * b + k] for k in (2, 1, 0)); k = 2 if w > 2000 else 1; y = abs(h) // 2
yuv = [(16,128,128), (235,128,128), (126,128,128), (63,102,240), (173,42,26), (32,240,118), (180,90,140), (80,140,150)]
def rgb(y, u, v): a = 1.164384 * (y - 16); c = lambda x: max(0, min(255, round(x))); return c(a + 1.792741 * (v - 128)), c(a - 0.213249 * (u - 128) - 0.532909 * (v - 128)), c(a + 2.112402 * (u - 128))
line = [at(x, y) for x in range(w)]; left = next((x for x in range(w) if x > 60 * k - 4 and line[x] == line[x + 9]), 0); seen = []
for c in line[60 * k + 8:]:
    if (not seen or c != seen[-1][0]): seen.append([c, 1])
    else: seen[-1][1] += 1
wide = [c for c, n in seen if n > 60 * k][:8]; print(f'  tagged {sys.argv[2]}: shown', wide); print('                 wanted', [rgb(*x) for x in yuv])
W
  done; [ $fine = 1 ] && kill $second
done
clang -O2 -g -fobjc-arc -Wno-deprecated-declarations -framework Foundation -framework VideoToolbox -framework CoreMedia -framework CoreVideo -framework IOSurface -o /tmp/chip $P/chip.m 2>&1 | grep error; curl -sfL -m 90 -o /tmp/h.mp4 https://test-videos.co.uk/vids/bigbuckbunny/mp4/h264/1080/Big_Buck_Bunny_1080_10s_5MB.mp4; python3 $P/packets.py /tmp/h.mp4 /tmp/h.pkt; MOST=30 /tmp/chip /tmp/h.pkt broken | tail -3; for i in $(seq 40); do ls ~/Library/Logs/DiagnosticReports/chip*.ips > /dev/null 2>&1 && break; sleep 1; done; for f in ~/Library/Logs/DiagnosticReports/chip*.ips; do python3 - "$f" <<'W'
import json, sys
t = open(sys.argv[1]).read().split('\n', 1)[1]; j = json.loads(t); print('  why it ended:', j.get('exception'), j.get('termination', {}).get('indicator')); th = next(x for x in j['threads'] if x.get('triggered')); im = j['usedImages']; [print('    ', im[f['imageIndex']].get('name'), f.get('symbol'), f.get('symbolLocation')) for f in th['frames'][:12]]
W
break; done; true
