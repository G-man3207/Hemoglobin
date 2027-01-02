#!/bin/bash
. .github/mac-tools.sh; set +u
P=.github/probe; clang -framework ApplicationServices -o /tmp/pen $P/pen.m 2>&1 | grep error; make_app; A=$PWD/out/Hemoglobin.app; rm -rf "$HOME/Library/Application Support/hemo"
cat > site/pens.html <<'H'
<!doctype html><title>Pens</title><style>body { margin: 0 } canvas { background: #eee; display: block; touch-action: none }</style><canvas id=c width=900 height=500></canvas><input value="a field">
<script>
let all = [], last = null; const x = c.getContext('2d')
const say = e => { const s = `${e.type.slice(7)} ${e.pointerType} b${e.button}/${e.buttons} p${+e.pressure.toFixed(2)} t${Math.round(e.tiltX)},${Math.round(e.tiltY)}`; if (s !== all.at(-1)) all.push(s); all = all.slice(-9); document.title = all.join(' | ') }
for (const t of ['pointerdown', 'pointermove', 'pointerup', 'pointercancel']) c.addEventListener(t, e => { say(e); for (const p of e.getCoalescedEvents?.() ?? [e]) { if (last && e.buttons) { x.lineWidth = 1 + 20 * p.pressure; x.strokeStyle = e.buttons & 32 ? '#eee' : '#22c'; x.lineCap = 'round'; x.beginPath(); x.moveTo(...last); x.lineTo(p.offsetX, p.offsetY); x.stroke() } last = e.buttons ? [p.offsetX, p.offsetY] : null } })
</script>
H
now() { sleep 0.35; events "get name of window 1 of $US" | sed 's/ — Hemoglobin//'; }
strokes() { # at LEFT TOP of the canvas
  /tmp/pen comes move $(($1 + 60)) $(($2 + 60)) 0 0 0 wait 200; $3 'above the tablet'
  /tmp/pen down $(($1 + 60)) $(($2 + 60)) 0.1 0.2 -0.1 drag $(($1 + 160)) $(($2 + 90)) 0.3 0.2 -0.1 drag $(($1 + 260)) $(($2 + 120)) 0.6 0.4 0.3 drag $(($1 + 360)) $(($2 + 150)) 1 0.4 0.3 up $(($1 + 360)) $(($2 + 150)) 0 0.4 0.3 wait 300; $3 'a stroke that gets harder'
  /tmp/pen down $(($1 + 60)) $(($2 + 260)) 0.2 0 0 point $(($1 + 60)) $(($2 + 260)) 0.7 0 0 point $(($1 + 60)) $(($2 + 260)) 0.9 0 0 up $(($1 + 60)) $(($2 + 260)) 0 0 0 wait 300; $3 'harder without moving'
  /tmp/pen goes comes rubber down $(($1 + 200)) $(($2 + 60)) 0.8 0 0 drag $(($1 + 210)) $(($2 + 160)) 0.8 0 0 up $(($1 + 210)) $(($2 + 160)) 0 0 0 goes wait 300; $3 'the rubber'
}
ours() { echo "  $1: $(now)"; }; theirs() { sleep 0.3; echo "  $1: $(events 'get name of window 1 of process "Google Chrome"')"; }
open -a $A http://127.0.0.1:8765/pens.html; sleep 5; events "set position of window 1 of $US to {25, 40}"; events "set size of window 1 of $US to {973, 653}"; sleep 1; echo '--- ours'; strokes $(at 0 80) ours; shot 'ours'
hands move $(at 400 300) wait 200 click $(at 400 300) wait 300; ours 'and the mouse after that'
hands key 12 cmd wait 2500
open -na 'Google Chrome' --args --user-data-dir=/tmp/chrome-pens --no-first-run --no-default-browser-check --disable-search-engine-choice-screen --window-position=25,40 --window-size=973,653 http://127.0.0.1:8765/pens.html; sleep 8; echo '--- Chrome'
y=$(python3 -c 'print(653 + 40 - 565)'); strokes 25 $y theirs; screencapture -x out/chrome.png; "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" --version; pkill -f 'Google Chrome'; rm -rf out/Hemoglobin.app /tmp/chrome-pens; true
