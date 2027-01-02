#!/bin/bash
. .github/mac-tools.sh; set +u; C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'
python3 -c '
import struct, zlib
row = lambda y: b"\0" + b"".join(bytes((40 + x, 200 - y, 90)) for x in range(160))
part = lambda kind, data: struct.pack(">I", len(data)) + kind + data + struct.pack(">I", zlib.crc32(kind + data))
open("site/a cup.png", "wb").write(b"\x89PNG\r\n\x1a\n" + part(b"IHDR", struct.pack(">2I5B", 160, 100, 8, 2, 0, 0, 0)) + part(b"IDAT", zlib.compress(b"".join(row(y) for y in range(100)))) + part(b"IEND", b""))'
cat > site/gives.html <<'PAGE'
<!doctype html><html lang=en><title>x</title><style>body { margin: 0; font: 20px/30px system-ui } body > * { position: absolute; left: 20px; margin: 0 }</style>
<a href="/second.html" style="top: 20px">A link to take</a><p id=p style="top: 80px">Some text to take along</p><img src="a%20cup.png" style="top: 140px"><p id=q style="top: 260px">Other words that nobody has selected yet</p>
<script>
let what = '', clicks = 0
const say = () => document.title = `top ${outerHeight - innerHeight} | selected "${getSelection()}" | clicks ${clicks} | downs ${what} | ${document.hasFocus() ? 'keyboard' : 'no keyboard'}`
onload = () => { getSelection().selectAllChildren(p); say() }; document.onselectionchange = say; onmousedown = e => { what += e.target.tagName[0] + e.button; say() }; onclick = () => { clicks++; say() }; onfocus = onblur = say
</script>
PAGE
[ -f /tmp/trial.zip ] || [ ! -f hemo ] || { make_app; ditto -ck --keepParent out/Hemoglobin.app /tmp/trial.zip; rm -rf out/Hemoglobin.app; }; case " ${WHO:-old} " in *' old '*) curl -fsSL -o /tmp/old.zip https://github.com/G-man3207/Hemoglobin/releases/download/v${OLD:-0.6.6}/Hemoglobin-macos-arm64.zip;; esac
E='process "TextEdit"'
front() { events 'get name of first process whose frontmost is true'; }
has() { events "get value of text area 1 of scroll area 1 of window 1 of $E" | tr '\n' '|'; }
said() { events "get name of window 1 of $W" | sed 's/ — Hemoglobin//g; s/ - Google Chrome//g'; }
clean() { events "set frontmost of $E to true" > /dev/null; sleep 0.5; hands key 0 cmd key 51 wait 300; [ "$(has)" = '|' ] || [ -z "$(has)" ] || echo "      (it wasn't empty before: [$(has)])"; }
drag() { hands down $1 $2 wait 120 drag $(($1 + 20)) $(($2 + 6)) wait 60 drag $(($1 + 60)) $(($2 + 20)) wait 200 drag 800 300 wait 600 drag 805 300 wait 300 up 805 300 wait 1200; }
for which in ${WHO:-old trial chrome safari}; do
  case $which in chrome) W='process "Google Chrome"'; app='Google Chrome'; ("$C" --user-data-dir=/tmp/c-gives --no-first-run --no-default-browser-check --disable-search-engine-choice-screen "http://127.0.0.1:8765/second.html" > /dev/null 2>&1 < /dev/null) & sleep 10;;
    safari) W='process "Safari"'; app=Safari; open -a Safari "http://127.0.0.1:8765/second.html"; sleep 8;;
    *) [ -f /tmp/$which.zip ] || continue; W=$US; rm -rf "$HOME/Library/Application Support/hemo" /tmp/m; mkdir /tmp/m; ditto -xk /tmp/$which.zip /tmp/m; app=/tmp/m/Hemoglobin.app; open $app; sleep 6;; esac
  echo "  $which"; open -a "$app" "http://127.0.0.1:8765/gives.html"; sleep 2.5; events "set position of window 1 of $W to {20, 60}" > /dev/null; events "set size of window 1 of $W to {560, 480}" > /dev/null; sleep 1
  rm -rf /tmp/taken.rtfd; mkdir /tmp/taken.rtfd; printf '{\\rtf1\\ansi }' > /tmp/taken.rtfd/TXT.rtf; open -a TextEdit /tmp/taken.rtfd
  for i in 1 2 3 4 5 6 7 8; do sleep 2; for x in 'position of window 1 to {620, 100}' 'size of window 1 to {380, 500}'; do events "tell $E to set $x" > /dev/null; done; [ "$(events "get position of window 1 of $E")" = '620, 100' ] && break; done; echo "    TextEdit is at $(events "get {position, size} of window 1 of $E")"
  t=$(said | sed -n 's/^top \([0-9]*\).*/\1/p'); t=$((60 + ${t:-60})); echo "    the page begins at $t: $(said)"
  for state in 'the browser' TextEdit; do for thing in 'the link:60:35' 'the text:60:95' 'the picture:100:190'; do
    IFS=: read -r name x y <<< "$thing"; clean; [ "$state" = TextEdit ] || { events "set frontmost of $W to true" > /dev/null; sleep 0.6; }
    was=$(front); drag $((20 + x)) $((t + y)); echo "    $was in front, $name: TextEdit has [$(has)], in front now: $(front), the page: $(said)"
  done; done; shot "$which-given"
  clean; hands down 45 $((t + 275)) wait 100 drag 100 $((t + 276)) wait 100 drag 260 $((t + 277)) wait 200 up 260 $((t + 277)) wait 600; echo "    a pull over other words from behind: $(said), in front: $(front)"
  hands down 45 $((t + 275)) wait 100 drag 100 $((t + 276)) wait 100 drag 260 $((t + 277)) wait 200 up 260 $((t + 277)) wait 600; echo "    and once more: $(said)"
  events "tell $E to set position of window 1 to {620, 100}" > /dev/null; hands key 0 cmd wait 200; clean; hands down 80 $((t + 35)) wait 900 drag 140 $((t + 60)) wait 200 drag 800 300 wait 600 up 800 300 wait 1000; echo "    TextEdit in front, the link held for a second first: TextEdit has [$(has)], in front now: $(front)"
  clean; hands click 80 $((t + 35)) wait 1200; echo "    a click on the link from behind: $(said)"
  case $which in chrome) pkill -f 'Google Chrome'; sleep 1; rm -rf /tmp/c-gives;; safari) pkill Safari;; *) pkill -x hemo;; esac; pkill -9 TextEdit; sleep 2
done; rm -rf /tmp/m "$HOME/Library/Application Support/hemo"; true
