#!/bin/bash
. .github/mac-tools.sh; set +u; H="$HOME/Library/Application Support/hemo"; U=http://127.0.0.1:8765; A=/tmp/m/Hemoglobin.app; F=~/Library/Fonts; C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'; G=/System/Library/Fonts/Supplemental
cat > site/fonts.html <<'PAGE'
<!doctype html><html lang=en><meta charset=utf-8><title>Fonts</title><body style="font: 20px system-ui"><div id=o></div>
<script>
const [when, have, many] = location.search.slice(1).split(','), began = +when, since = () => Math.round(Date.now() - began), text = 'Hamburgefonstiv quick brown fox'
const line = name => { const s = document.createElement('span'); s.style = `font: 40px '${name}', monospace; white-space: nowrap`; s.textContent = text; o.append(s, document.createElement('br')); return s }
const own = line('Georgia'), plain = line('Nobody Has This'), here = line(have || 'Georgia'), t0 = performance.now()
for (let i = 0; i < +(many || 0); i++) line(i % 2 ? `Studio ${i} Sans` : `F${String(1000000 + i * 3).slice(1)}`)
let first = 0, shown = 0
const look = () => { const w = [own, plain, here].map(e => e.getBoundingClientRect().width); if (!first) first = since(); if (!shown && Math.abs(w[2] - w[0]) < 1 && Math.abs(w[0] - w[1]) > 5) shown = since()
  document.title = `Fonts: first picture ${first}, its font ${shown || 'not there'} (the lines took ${Math.round(laid)} ms) ${w.map(x => Math.round(x))}`; setTimeout(() => requestAnimationFrame(look), 50) }
o.offsetHeight; const laid = performance.now() - t0; requestAnimationFrame(look)
</script>
PAGE
cat > /tmp/more.py <<'PY'
import glob, os, sys
base = [(s, open(f'/System/Library/Fonts/Supplemental/Georgia{s}.ttf', 'rb').read()) for s in ['', ' Bold', ' Italic', ' Bold Italic']]
wide = lambda s: b''.join(b'\0' + bytes([c]) for c in s.encode())
for n in range(int(sys.argv[1]), int(sys.argv[2])):
    name = f'F{n:06d}'
    for s, b in base: open(f'{sys.argv[3]}/{name}{s}.ttf', 'wb').write(b.replace(b'Georgia', name.encode()).replace(wide('Georgia'), wide(name)))
PY
ms() { python3 -c 'import time; print(int(time.time() * 1000))'; }
begin() { case $w in safari) W1='process "Safari"'; open -a Safari "$1";; chrome) W1='process "Google Chrome"'; ("$C" --user-data-dir=/tmp/c-fo --no-first-run --no-default-browser-check --disable-search-engine-choice-screen "$1" > /dev/null 2>&1 < /dev/null) &;; *) W1=$US; open -a $A "$1";; esac; }
over() { case $w in safari) pkill -x Safari;; chrome) pkill -f 'Google Chrome';; *) hands key 12 cmd wait 1500; pkill -x hemo;; esac; sleep 2; }
name() { events "get name of window 1 of $W1" | grep -o 'Fonts: .*' | sed 's/ — Hemoglobin.*//; s/ - Google Chrome.*//'; }
once() { begin "$U/fonts.html?$(ms),$2"; sleep ${3:-7}; echo "    $1: $(name) | the browser itself: $(ps -axo rss,command | grep '[h]emo$\|[h]emo http\|MacOS/[h]emo' | grep -v ' --' | sort -n | tail -1 | awk '{ print int($1 / 1024) " MB" }')"; }
round() { # $1: what the font is that it asks for
  for w in ${WHO:-trial safari chrome}; do case $w in safari|chrome) rm -rf /tmp/c-fo;; *) [ -f /tmp/$w.zip ] || continue; rm -rf /tmp/m "$H" ~/Library/Caches/hemo; mkdir /tmp/m; ditto -xk /tmp/$w.zip /tmp/m; /tmp/m/Hemoglobin.app/Contents/MacOS/hemo --version > /dev/null;; esac
    echo "  $w"; once 'the first start' $1 12; over; for i in $(seq ${TIMES:-3}); do once "start $((i + 1))" $1; [ $i = ${TIMES:-3} ] || over; done
    if [ -n "$2" ]; then python3 /tmp/more.py $2 $(($2 + 1)) $F; sleep 3; n0=$(printf 'F%06d' $2); hands key 37 cmd wait 300 type "$U/fonts.html?$(ms),$n0" key 36 wait 4000; echo "    a font that came just now: $(name)"; hands key 15 cmd wait 3000; echo "    after a reload: $(name)"
      hands key 37 cmd wait 300 type "$U/fonts.html?$(ms),F000007,60" key 36 wait 5000; echo "    60 names on one page: $(name)"; shot "$w-many"; rm -f $F/$n0*; fi
    over; done; }
mkdir -p $F; echo "fonts of this Mac: $(find /System/Library/Fonts /Library/Fonts $F -name '*.[to]t[fc]' | wc -l | tr -d ' ')"
echo '=== as it is'; round Georgia
N=${MORE:-4000}; python3 /tmp/more.py 0 $((N / 4)) $F; echo "=== $(ls $F | wc -l | tr -d ' ') more, $(du -sm $F | cut -f1) MB"
for i in $(seq 60); do b=$(ps -axo %cpu,comm | grep -i 'font' | awk '{ s += $1 } END { print int(s) }'); [ "${b:-0}" -lt 5 ] && [ $i -gt 6 ] && break; sleep 3; done; echo "macOS has looked at them after $((i * 3)) s"
round F000007 900000
rm -rf $F/F[0-9]* /tmp/m /tmp/c-fo "$H" ~/Library/Caches/hemo; true
