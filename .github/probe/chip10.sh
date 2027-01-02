#!/bin/bash
. .github/mac-tools.sh; set +u; P=$PWD/.github/probe; H="$HOME/Library/Application Support/hemo"; A=/tmp/m/Hemoglobin.app; U=http://127.0.0.1:8765; which ffmpeg > /dev/null || HOMEBREW_NO_AUTO_UPDATE=1 brew install -q ffmpeg > /dev/null 2>&1; mkdir -p site/films; cp $P/vp9chip.html site/
S="-f lavfi -i testsrc2=size=${SIZE:-1280x720}:rate=30 -t 40 -pix_fmt yuv420p -y"; N="-colorspace bt709 -color_primaries bt709 -color_trc bt709 -color_range tv"; M="-movflags frag_keyframe+empty_moov+default_base_moof"
ffmpeg -v error $S $N -c:v libx264 -preset veryfast -g 30 -movflags +faststart site/films/named.mp4; ffmpeg -v error $S -c:v libx264 -preset veryfast -g 30 -movflags +faststart site/films/plain.mp4; ffmpeg -v error $S $N -c:v libx264 -preset veryfast -g 30 $M site/films/namedf.mp4; ffmpeg -v error $S -c:v libx264 -preset veryfast -g 30 $M site/films/plainf.mp4; ffmpeg -v error $S $N -c:v libvpx-vp9 -deadline realtime -cpu-used 8 -g 30 site/films/named.webm
ls -la site/films | tail -n +4 | awk '{ print "    " $9, $5 }'
cat > /tmp/work.py <<'PY'
import subprocess, sys, time
def now():
    d = {}
    for l in subprocess.run(['ps', '-axo', 'pid=,time=,command='], capture_output=True, text=True).stdout.splitlines():
        pid, t, c = l.split(None, 2)
        if 'hemo' not in c or any(x in c for x in ('python', 'bash', 'runner/work')): continue
        m, s = t.rsplit(':', 1); part = 'films' if '--films' in c else 'page' if '--page' in c else 'window' if '--cocoa' in c else 'browser'
        d[pid] = (part, sum(int(x) * 60 ** (i + 1) for i, x in enumerate(reversed(m.split(':')))) + float(s))
    return d
a, t = now(), time.monotonic(); time.sleep(float(sys.argv[1])); b, t = now(), time.monotonic() - t; out = {}
for pid, (part, s) in b.items(): out[part] = out.get(part, 0) + s - a.get(pid, (part, 0))[1]
print('  '.join(f'{k} {out[k] / t * 1000:.0f}' for k in ('page', 'films', 'window', 'browser') if k in out), 'ms a second')
PY
E='video%2Fmp4%3B%20codecs%3D%22avc1.64001f%22'; V='video%2Fwebm%3B%20codecs%3D%22vp9%22'
for w in ${WHO:-trial old}; do [ -f /tmp/$w.zip ] || continue; rm -rf /tmp/m; mkdir /tmp/m; ditto -xk /tmp/$w.zip /tmp/m; echo "=== $w, $($A/Contents/MacOS/hemo --version), macOS $(sw_vers -productVersion)"
  for q in named.mp4 plain.mp4 "mse=$E=namedf.mp4" "mse=$E=plainf.mp4" named.webm "mse=$V=named.webm"; do rm -rf "$H"; open -a $A "$U/vp9chip.html?$q"; sleep 8; echo "    $(echo "$q" | sed "s/mse=.*=/by a script: /"): $(python3 /tmp/work.py ${FOR:-10}) | $(events "get name of window 1 of $US" | sed 's/ — Hemoglobin//' | cut -c1-90)"; shot "$w-$(echo "$q" | tr -dc 'a-z0-9' | tail -c 12)"; events "set frontmost of $US to true" > /dev/null; hands key 12 cmd wait 2000; pkill -x hemo; sleep 1; done; done
rm -rf site/films /tmp/m "$H"; true
