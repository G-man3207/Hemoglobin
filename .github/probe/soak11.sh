#!/bin/bash
. .github/mac-tools.sh; set +u; P=.github/probe; H="$HOME/Library/Application Support/hemo"; A=/tmp/m/Hemoglobin.app; U=http://127.0.0.1:8765; cp $P/raf.html $P/film.mp4 site/; head -c 2000000 /dev/urandom > site/soak.bin
python3 - <<'PY'
import math, struct, wave
with wave.open('site/tone.wav', 'wb') as w: w.setparams((1, 2, 48000, 0, 'NONE', '')); w.writeframes(b''.join(struct.pack('<h', int(2000 * math.sin(2 * math.pi * i / 80))) for i in range(48000 * 5)))
PY
echo '<!doctype html><title>Film</title><video src=film.mp4 autoplay loop muted controls width=640></video><audio id=a src=tone.wav loop></audio><script>onclick = () => a.play()</script>' > site/film11.html
echo '<!doctype html><title>Tone</title><button style="position: fixed; inset: 0; width: 100%">Go</button><script>onclick = () => { const c = new AudioContext(), o = c.createOscillator(), g = c.createGain(); g.gain.value = 0.05; o.connect(g).connect(c.destination); o.start(); o.stop(c.currentTime + 1); document.title = "Tone " + c.state }</script>' > site/tone11.html
echo '<!doctype html><title>News</title><div id=d></div><script>let n = 0; setInterval(() => { const p = document.createElement("p"); p.textContent = "news " + n++ + " " + "words ".repeat(20); d.append(p); if (d.children.length > 300) d.firstChild.remove(); scrollTo(0, 1e9); document.title = "News " + n }, 200)</script>' > site/news11.html
for i in 1 2 3 4 5; do echo "<!doctype html><title>Link $i</title><h1>Link $i</h1><p>$(head -c 9000 /dev/urandom | base64 | head -c 9000)" > site/link11-$i.html; done
swiftc -o /tmp/things .github/mac-things.swift 2>&1 | grep error; rm -rf "$H" /tmp/m; mkdir -p /tmp/m "$H/default"; echo off > "$H/default/newer"; ditto -xk /tmp/${WHO:-trial}.zip /tmp/m; echo "=== ${WHO:-trial}, $($A/Contents/MacOS/hemo --version), macOS $(sw_vers -productVersion)"
open -a $A $U/raf.html; sleep 6; W="window 1 of $US"; events "set position of $W to {25, 40}" > /dev/null; events "set size of $W to {900, 640}" > /dev/null; open -a $A $U/news11.html; sleep 3; started=$(date +%s)
foot() { sudo footprint -p $1 2> /dev/null | grep -m1 -o 'Footprint: [0-9.]* [KMG]B' | cut -c12-; }
one() { local f; f=$(sudo footprint -p $1 2> /dev/null); echo "$(echo "$f" | grep -m1 -o 'Footprint: [0-9.]* [KMG]B' | cut -c12-) surf $(echo "$f" | grep -i 'IOSurface' | head -1 | awk '{ print $1 $2 }') ports $(sudo lsmp -p $1 2> /dev/null | grep -c '^0x') files $(sudo lsof -p $1 2> /dev/null | wc -l | tr -d ' ') threads $(ps -M -p $1 | tail -n +2 | wc -l | tr -d ' ')"; }
look() { local b w; b=$(pgrep -f 'running/[0-9]*/hemo' | head -1); w=$(pgrep -f -- 'hemo --cocoa' | head -1); echo "  $((($(date +%s) - started) / 60)) min, $1: windows $(one $w) | browser $(one $b) | $(pgrep -f -- 'hemo --page' | wc -l | tr -d ' ') pages: $(for p in $(pgrep -f -- 'hemo --page'); do foot $p; done | tr '\n' ' ')| all $(pgrep -x hemo | wc -l | tr -d ' ') | $(events "count windows of $US") windows, $(events "get name of $W" | sed 's/ — Hemoglobin//' | cut -c1-40)"; }
front() { events "set frontmost of $US to true" > /dev/null; }
go() { hands key 37 cmd wait 300 type "$1" key 36 wait ${2:-1500}; }
look 'begun'; next=${EACH:-10}; r=0
while [ $(($(date +%s) - started)) -lt $((${MINUTES:-300} * 60)) ]; do r=$((r + 1)); front
  hands key 45 cmd wait 1200; go $U/film11.html 2500; hands click 500 520 wait 5000 key 13 cmd shift wait 900
  hands key 17 cmd wait 400; go $U/tone11.html; hands click 400 400 wait 1800 key 13 cmd wait 500
  for i in 1 2 3 4 5; do open -a $A $U/link11-$i.html; sleep 0.7; done; for i in 1 2 3 4 5; do hands key 13 cmd wait 350; done
  hands key 45 cmd shift wait 2000; go $U/news11.html 2500; hands key 13 cmd shift wait 1200; front
  for s in '800, 560' '1000, 700' '900, 640'; do events "set size of $W to {$s}" > /dev/null; done; hands $(for k in $(seq 15); do printf 'wheel 0 -4 wait 25 '; done) $(for k in $(seq 15); do printf 'wheel 0 4 wait 25 '; done)
  hands key 46 cmd wait 1200; open -a $A; sleep 1.2; hands key 4 cmd wait 900; open -a $A; sleep 1; front; hands key 3 cmd ctrl wait 1900 key 3 cmd ctrl wait 1900
  echo -n "round $r" | pbcopy; hands right 400 400 wait 400 key 53 wait 200 key 3 cmd wait 300 type news wait 300 key 53 wait 200 key 43 cmd wait 900 type dark wait 500 key 13 cmd wait 400; hands key 17 cmd wait 400; go $U/soak.bin 1300; hands key 13 cmd wait 300; rm -f ~/Downloads/soak*
  while [ "$(events "count windows of $US")" -gt 1 ] 2> /dev/null; do hands key 13 cmd shift wait 800; done
  [ "$(pgrep -x hemo | wc -l | tr -d ' ')" = 0 ] && { echo "  IT IS GONE in round $r, after $((($(date +%s) - started) / 60)) min"; shot gone; break; }
  [ $((($(date +%s) - started) / 60)) -ge $next ] && { look "round $r"; next=$((next + ${EACH:-10})); }; done
shot 'end'; front; hands key 13 cmd wait 600; sleep 60; look 'one tab, and a minute of rest'
w=$(pgrep -f -- 'hemo --cocoa' | head -1); sudo leaks $w 2> /dev/null | grep -m3 'leaks for\|nodes malloced\|total leaked'; sudo footprint -p $w 2> /dev/null | sed -n '1,20p' | cut -c1-110; hands key 12 cmd; sleep 3; echo "  left after quitting: $(pgrep -x hemo | wc -l | tr -d ' ')"; ls ~/Library/Logs/DiagnosticReports 2> /dev/null | grep -i hemo; rm -rf /tmp/m "$H"; true
