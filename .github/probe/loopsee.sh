#!/bin/bash
. .github/mac-tools.sh; set +u; P=$PWD/.github/probe; which ffmpeg > /dev/null || HOMEBREW_NO_AUTO_UPDATE=1 brew install -q ffmpeg > /dev/null 2>&1; csrutil status
mkdir -p site/films; cp $P/loops.html site/; python3 $P/count.py vp9 h264; for f in count-h264.mp4 count-vp9.webm; do ffmpeg -v error -nostdin -y -i site/films/$f -t 5 -c copy site/films/5-$f; done
ffmpeg -v error -nostdin -y -i site/films/count-vp9.webm -t 5 -c copy site/films/5-vp9.mp4; for f in 5-count-vp9.webm 5-count-h264.mp4; do ffprobe -v error -select_streams v -show_entries packet=pts_time,duration_time,flags,size -of csv=p=0 site/films/$f > /tmp/$f.csv; echo "  $f: $(wc -l < /tmp/$f.csv) packets, first $(head -3 /tmp/$f.csv | tr '\n' ' '), last $(tail -4 /tmp/$f.csv | tr '\n' ' '), $(ffprobe -v error -show_entries format=duration -of csv=p=0 site/films/$f)"; done
rm -rf "$HOME/Library/Application Support/hemo"; make_app; open out/Hemoglobin.app; sleep 6; events "set size of window 1 of $US to {960, 660}" > /dev/null
now() { events "get name of window 1 of $US" | sed 's/ — Hemoglobin//'; }
for f in 5-count-vp9.webm 5-vp9.mp4 5-count-h264.mp4; do hands key 37 cmd wait 300 type "http://127.0.0.1:8765/loops.html?$f" key 36 wait 12000; echo "  $f"; F=$(pgrep -f -- '--films' | head -1); [ -n "$F" ] || { echo '    no process for the chip'; continue; }
  python3 - $F <<'PY'
import subprocess, sys, time
pid = sys.argv[1]; begun = time.time(); last = None; still = 0; seen = 0
def used():
    o = subprocess.run(['ps', '-o', 'time=', '-p', pid], capture_output=True, text=True).stdout.strip()
    return o
out = []
while time.time() - begun < 26 and seen < 2:
    u = used(); still = still + 1 if u == last else 0; last = u
    if still == 14:
        seen += 1; t = time.time() - begun
        r = subprocess.run(['sudo', 'sample', pid, '1', '1', '-mayDie'], capture_output=True, text=True).stdout.split('\n')
        i = next((k for k, l in enumerate(r) if l.startswith('Call graph')), 0); print(f'    stands still at {t:.1f} s, its calls:'); print('\n'.join('      ' + l[:150] for l in r[i:i + 46] if l.strip()))
    time.sleep(0.05)
if not seen: print('    never still for 0.7 s')
PY
  echo "    $(now)"; done
hands key 12 cmd wait 2000; pkill hemo; rm -rf out/Hemoglobin.app; true
