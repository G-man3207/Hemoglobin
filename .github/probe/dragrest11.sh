#!/bin/bash
. .github/mac-tools.sh; set +u; C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'; U=http://127.0.0.1:8765/dragrest.html
cat > site/dragrest.html <<'PAGE'
<!doctype html><title>start</title><style>* { margin: 0 } #s { position: absolute; left: 20px; top: 40px; width: 120px; height: 50px; background: #8cf } #t { position: absolute; left: 200px; top: 60px; width: 260px; height: 300px; background: #eee } #l { position: absolute; left: 520px; top: 60px; width: 220px; height: 300px; overflow: auto; background: #fda } #l p { height: 9000px }</style>
<div id=s draggable=true>pull</div><div id=t>here</div><div id=l><p></div><script>
let over = [], drag = [], last = 0; const mid = a => { const g = a.slice(1).map((x, i) => x - a[i]).sort((a, b) => a - b); return g.length ? `${a.length}, ${Math.round(g[g.length >> 1])} ms apart, ${Math.round(g[0])} to ${Math.round(g.at(-1))}` : `${a.length}` }
s.ondragstart = e => { e.dataTransfer.setData('text/plain', 'x'); over = []; drag = [] }; document.ondragover = e => { e.preventDefault(); note(over, e) }; document.ondrag = e => note(drag, e); let x = 0, y = 0
function note(a, e) { const t = performance.now(); if (e.type === 'dragover' && (e.clientX !== x || e.clientY !== y)) { x = e.clientX; y = e.clientY; over = []; drag = []; a = over; l.from = l.scrollTop } a.push(t) }
document.ondrop = e => { e.preventDefault(); document.title = `still at ${x},${y}: dragover ${mid(over)} | drag ${mid(drag)} | the list went ${Math.round(l.scrollTop - (l.from ?? 0))}` }; document.ondragend = () => { if (document.title === 'start') document.title = 'it ended without a drop' }</script>
PAGE
for who in ${WHO:-chrome safari trial old}; do
  case $who in chrome) W='process "Google Chrome"'; ("$C" --user-data-dir=/tmp/c-d --no-first-run --no-default-browser-check --disable-search-engine-choice-screen $U > /dev/null 2>&1 < /dev/null) & sleep 10;;
    safari) W='process "Safari"'; open -a Safari $U; sleep 9;;
    *) [ -f /tmp/$who.zip ] || continue; W=$US; rm -rf "$HOME/Library/Application Support/hemo" /tmp/m; mkdir /tmp/m; ditto -xk /tmp/$who.zip /tmp/m; open -a /tmp/m/Hemoglobin.app $U; sleep 7;; esac
  events "set frontmost of $W to true" > /dev/null; events "set position of window 1 of $W to {20, 40}" > /dev/null; events "set size of window 1 of $W to {960, 660}" > /dev/null; sleep 1; echo "=== $who"
  for to in '350 290 plain' '650 462 20 above the edge' '650 476 at the edge' '650 482 at the very edge'; do set -- $to; hands move 100 190 wait 200 down 100 190 wait 200 drag 130 210 wait 60 drag 200 240 wait 60 drag $1 $2 wait ${STILL:-3000} up $1 $2 wait 700; echo "    ${to#* * }: $(events "get name of window 1 of $W" | sed 's/ — Hemoglobin//; s/ - Google Chrome//' | cut -c1-200)"; done; shot "dragrest-$who"
  case $who in chrome) pkill -f 'Google Chrome'; sleep 1;; safari) pkill -x Safari;; *) hands key 12 cmd wait 1500; pkill -x hemo;; esac; sleep 1; done
rm -rf /tmp/m /tmp/c-d "$HOME/Library/Application Support/hemo"; true
