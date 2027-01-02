#!/bin/bash
. .github/mac-tools.sh; set +u; P=$PWD/.github/probe; H="$HOME/Library/Application Support/hemo"; U=http://127.0.0.1:8765; A=/tmp/m/Hemoglobin.app; C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'
clang -O2 -fobjc-arc -framework Cocoa -framework ScreenCaptureKit -framework CoreMedia -framework CoreVideo -framework ImageIO -o /tmp/film9 $P/film9.m 2>&1 | grep -A3 error
cat > site/words.html <<'PAGE'
<!doctype html><html lang=en><meta charset=utf-8><title>Words</title><style>body { margin: 0; font: 20px/30px sans-serif } p { margin: 20px 30px } .badge { background: #246; color: #fff; border-radius: 9px; padding: 2px 10px }</style>
<p>Read <a id=link href=second.html>a link with words</a> and <b id=bold draggable=true>a word in bold</b> or <span id=name draggable=true>somebody</span> <span id=badge class=badge draggable=true>New thing</span> here.
<script>let heard = '-'; addEventListener('dragstart', e => { heard = e.target.id || e.target.nodeName; if (heard !== 'link') e.dataTransfer.setData('text/plain', 'x') })
setInterval(() => document.title = `Words ${outerHeight - innerHeight} ${[link, bold, document.getElementById('name'), badge].map(e => { const r = e.getBoundingClientRect(); return `${Math.round(r.x + 20)},${Math.round(r.y + r.height / 2)}` }).join(' ')} ${heard}`, 100)</script>
PAGE
cat > site/map.html <<'PAGE'
<!doctype html><html lang=en><meta charset=utf-8><title>Map</title><style>body { margin: 0; overflow: hidden; user-select: none } #map { position: absolute; left: -2000px; width: 6000px; height: 2000px; background: repeating-linear-gradient(100deg, #eef, #9bd 70px, #dfd 130px) }</style><div id=map></div>
<script>let at = 0, from = null, want = 0, moves = 0; const how = location.search, put = () => { if (at !== want) { at = want; map.style.transform = `translate(${at}px, 0)` } }
onpointerdown = e => { from = e.clientX - at; moves = 0 }; onpointermove = e => { if (from !== null) { moves++; want = e.clientX - from; if (how !== '?inframes') put() } }; onpointerup = () => { from = null; setTimeout(() => document.title = `Map ${outerHeight - innerHeight} ${moves} moves`, 100) }
if (how) (function go() { put(); requestAnimationFrame(go) })(); document.title = `Map ${outerHeight - innerHeight}`</script>
PAGE
dark() { sips -s format bmp "$1" --out /tmp/dark.bmp > /dev/null 2>&1; python3 -I - <<'PY'
import struct
b = open('/tmp/dark.bmp', 'rb').read(); at, w, h, bits = *struct.unpack('<I', b[10:14]), *struct.unpack('<ii', b[18:26]), *struct.unpack('<H', b[28:30]); n = bits // 8; row = (w * n + 3) // 4 * 4
print(sum(sum(b[at + y * row + x * n:][:3]) < 380 for y in range(abs(h)) for x in range(w)))
PY
}
name() { sleep 0.4; events "get name of window 1 of $W1" | sed 's/ — Hemoglobin.*//; s/ - Google Chrome.*//'; }
goes() { hands key 37 cmd wait 500 type "127.0.0.1:8765/$1" key 36 wait 2200; }
for w in ${WHO:-trial old safari chrome}; do case $w in safari) W1='process "Safari"'; open -a Safari $U/words.html; sleep 8;; chrome) W1='process "Google Chrome"'; ("$C" --user-data-dir=/tmp/c-dr --no-first-run --no-default-browser-check --disable-search-engine-choice-screen $U/words.html > /dev/null 2>&1 < /dev/null) & sleep 9;;
    *) [ -f /tmp/$w.zip ] || continue; W1=$US; rm -rf /tmp/m "$H"; mkdir /tmp/m; ditto -xk /tmp/$w.zip /tmp/m; open -a $A $U/words.html; sleep 6;; esac
  events "set position of window 1 of $W1 to {20, 40}" > /dev/null; events "set size of window 1 of $W1 to {960, 640}" > /dev/null; events "set frontmost of $W1 to true" > /dev/null; sleep 1.2
  read -r X Y <<< "$(events "get position of window 1 of $W1" | tr -d ,)"; read -r _ HIGH places <<< "$(name)"; echo "=== $w: at $X $Y, the page $HIGH below, $places"; i=0
  for what in link bold name badge; do i=$((i + 1)); at=$(cut -d' ' -f$i <<< "$places"); x=$((X + ${at%,*})) y=$((Y + HIGH + ${at#*,})); tx=$((X + 400)) ty=$((Y + HIGH + 300))
    hands down $x $y wait 150 drag $((x + 8)) $((y + 6)) wait 80 drag $((x + 30)) $((y + 40)) wait 150 drag $tx $ty wait 500; screencapture -x -R$((tx - 200)),$((ty - 60)),420,120 "out/$w-words-$what.png"; hands up $tx $ty wait 900
    echo "  $what: $(dark "out/$w-words-$what.png") dark points below the mouse, the page heard of: $(name | awk '{ print $NF }')"; done
  for how in '' '?frames' '?inframes'; do goes "map.html$how"; hands move $((X + 800)) $((Y + HIGH + 250)) wait 300
    KEEP=0 TIMES=${TIMES:-3} /tmp/film9 $X $((Y + HIGH + 20)) 900 300 300 "$w-map" down $((X + 800)) $((Y + HIGH + 250)) mark glide $((X + 300)) $((Y + HIGH + 250)) 2000 up | sed "s/^/  a map${how:+, $how}: /"; echo "      scripts heard: $(name)"; done
  case $w in safari) pkill -x Safari;; chrome) pkill -f 'Google Chrome'; sleep 1; rm -rf /tmp/c-dr;; *) hands key 12 cmd wait 1500; pkill -x hemo;; esac; sleep 1.5; done
rm -rf /tmp/m "$H"; true
