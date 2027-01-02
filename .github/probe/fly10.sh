#!/bin/bash
. .github/mac-tools.sh; set +u; P=$PWD/.github/probe; H="$HOME/Library/Application Support/hemo"; A=/tmp/m/Hemoglobin.app; U=http://127.0.0.1:8765; C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'
which ffmpeg > /dev/null || HOMEBREW_NO_AUTO_UPDATE=1 brew install -q ffmpeg > /dev/null 2>&1; cp $P/fly.html site/; ffmpeg -v error -f lavfi -i testsrc2=size=640x360:rate=30 -t 120 -pix_fmt yuv420p -y -c:v libx264 -preset veryfast -b:v 800k -movflags +faststart site/small.mp4
clang -fobjc-arc -framework Cocoa -Wno-objc-method-access -o /tmp/screen2 $P/screen2.m 2>&1 | grep error; /tmp/screen2 1600 1000 2 0 0 main & screen=$!; sleep 6; /tmp/screen2
cat > /tmp/part.py <<'PY'
import subprocess, sys, time
def now():
    d = {}
    for l in subprocess.run(['ps', '-axo', 'pid=,time=,command='], capture_output=True, text=True).stdout.splitlines():
        pid, t, c = l.split(None, 2)
        if any(x in c for x in ('python', 'bash', 'runner/work', 'osascript')): continue
        if 'WindowServer' in c: part = 'window server'
        elif 'Google Chrome' in c: part = 'chrome'
        elif 'hemo' in c: part = 'films' if '--films' in c else 'page' if '--page' in c else 'window' if '--cocoa' in c else 'browser'
        else: continue
        m, s = t.rsplit(':', 1); d[pid] = (part, sum(int(x) * 60 ** (i + 1) for i, x in enumerate(reversed(m.split(':')))) + float(s))
    return d
a, t = now(), time.monotonic(); time.sleep(float(sys.argv[1])); b, t = now(), time.monotonic() - t; out = {}
for pid, (part, s) in b.items(): out[part] = out.get(part, 0) + s - a.get(pid, (part, 0))[1]
ours = sum(v for k, v in out.items() if k != 'window server')
print(f'{ours / t * 1000:5.0f} ms a second, and the window server {out.get("window server", 0) / t * 1000:.0f} |', '  '.join(f'{k} {out[k] / t * 1000:.0f}' for k in ('page', 'films', 'window', 'browser') if k in out))
PY
for round in $(seq ${ROUNDS:-2}); do for film in no small.mp4; do for zoom in ${ZOOMS:-100 150}; do for w in ${WHO:-old trial chrome}; do
  case $w in chrome) W1='process "Google Chrome"'; rm -rf /tmp/c-fl; ("$C" --user-data-dir=/tmp/c-fl --no-first-run --no-default-browser-check --disable-search-engine-choice-screen "$U/fly.html?film=$film&n=30" > /dev/null 2>&1 < /dev/null) & sleep 7;; *) [ -f /tmp/$w.zip ] || continue; W1=$US; rm -rf /tmp/m "$H"; mkdir /tmp/m; ditto -xk /tmp/$w.zip /tmp/m; open -a $A "$U/fly.html?film=$film&n=30"; sleep 5;; esac
  events "set frontmost of $W1 to true" > /dev/null; events "set position of window 1 of $W1 to {0, 30}" > /dev/null; events "set size of window 1 of $W1 to {1600, 960}" > /dev/null; sleep 0.5; [ $zoom = 150 ] && hands key 24 cmd wait 250 key 24 cmd wait 250 key 24 cmd wait 250; hands move 1590 500; sleep 9
  echo "    round $round, $([ $film = no ] && echo 'no film ' || echo 'a film  '), $zoom %, $w: $(python3 /tmp/part.py ${FOR:-10})"
  [ $round = 1 ] && for i in 1 2 3; do shot "$zoom-${film%.mp4}-$w-$i"; sleep 0.4; done
  case $w in chrome) pkill -f 'Google Chrome'; sleep 1.5;; *) hands key 12 cmd wait 1200; pkill -x hemo; sleep 0.8;; esac; done; done; done; done
kill $screen; rm -rf /tmp/m "$H" /tmp/c-fl site/small.mp4; ls ~/Library/Logs/DiagnosticReports 2> /dev/null | grep -i hemo; true
