#!/bin/bash
. .github/mac-tools.sh; set +u; WIDE=$([ -n "$SIDE" ] && echo 860 || echo 600); swiftc -o /tmp/tabplaces .github/probe/tabplaces.swift 2>&1 | grep error; C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'
python3 -c '
import struct, zlib
row = lambda y: b"\0" + b"".join(bytes((40 + x, 200 - y, 90)) for x in range(80))
part = lambda kind, data: struct.pack(">I", len(data)) + kind + data + struct.pack(">I", zlib.crc32(kind + data))
open("site/cup.png", "wb").write(b"\x89PNG\r\n\x1a\n" + part(b"IHDR", struct.pack(">2I5B", 80, 60, 8, 2, 0, 0, 0)) + part(b"IDAT", zlib.compress(b"".join(row(y) for y in range(60)))) + part(b"IEND", b""))'
cat > site/from.html <<'PAGE'
<!doctype html><html lang=en><meta charset=utf-8><title>From</title><style>body { margin: 0; font: 20px/28px sans-serif } body > * { position: absolute; left: 30px; margin: 0 }</style>
<a id=link href="/second.html?dragged" style="top: 30px">a link to pull</a><img id=pic src=cup.png style="top: 80px"><span id=words style="top: 170px">marked words</span><div id=card draggable=true style="top: 220px; width: 160px; height: 50px; background: #fd8">a card</div>
<script>
let heard = []; const say = () => document.title = `From ${screenX + outerWidth - innerWidth} ${screenY + outerHeight - innerHeight} | ${heard.join(', ')}`, hear = x => { heard.push(x); heard = heard.slice(-3); say() }
card.ondragstart = e => { e.dataTransfer.setData('text/x-card', 'seven'); e.dataTransfer.setData('text/plain', 'card seven'); e.dataTransfer.effectAllowed = 'copyMove' }
for (const t of ['dragstart', 'dragend']) addEventListener(t, e => hear(`${t} ${t === 'dragend' ? e.dataTransfer.dropEffect + ' ' : ''}${e.target.id || e.target.parentNode?.id || e.target.nodeName}`))
onload = () => { getSelection().selectAllChildren(words); say() }; setInterval(say, 700)
</script>
PAGE
cat > site/to.html <<'PAGE'
<!doctype html><html lang=en><meta charset=utf-8><title>To</title><style>body { margin: 0; font: 20px/28px sans-serif } body > * { position: absolute; left: 30px; margin: 0; box-sizing: border-box }</style>
<textarea id=area style="top: 30px; width: 300px; height: 80px; font: 14px sans-serif"></textarea><div id=zone style="top: 140px; width: 300px; height: 200px; background: #cde">let it go here</div>
<script>
let heard = 'nothing', over = 0; const say = () => document.title = `To ${screenX + outerWidth - innerWidth} ${screenY + outerHeight - innerHeight} | ${heard}`
zone.ondragenter = e => e.preventDefault(); zone.ondragover = e => { over++; e.preventDefault(); e.dataTransfer.dropEffect = 'copy' }
zone.ondrop = e => { e.preventDefault(); const d = e.dataTransfer; heard = `drop at ${Math.round(e.offsetX)},${Math.round(e.offsetY)} after ${over ? 'moves' : 'none'}: [${[...d.types]}] text=${d.getData('text/plain')} uri=${d.getData('text/uri-list')} card=${d.getData('text/x-card')} html=${d.getData('text/html').replace(/<meta[^>]*>/, '').slice(0, 60)} files=${[...d.files].map(f => f.name + ' ' + f.size)}`; over = 0; say() }
area.oninput = e => { heard = `area: ${area.value}`; say() }; setInterval(say, 700); say(); onkeydown = e => { if (e.key === 'Escape') { area.value = ''; heard = 'nothing'; say() } }
</script>
PAGE
[ -f /tmp/trial.zip ] || [ ! -f hemo ] || { make_app; ditto -ck --keepParent out/Hemoglobin.app /tmp/trial.zip; rm -rf out/Hemoglobin.app; }; case " ${WHO:-} " in *' old '*) curl -fsSL -o /tmp/old.zip https://github.com/G-man3207/Hemoglobin/releases/download/v${OLD:-0.7.1}/Hemoglobin-macos-arm64.zip;; esac
said() { events "get name of ${1:-window 1} of $W" | sed 's/ — Hemoglobin//; s/ - Google Chrome.*//' | cut -c1-420; }
for which in ${WHO:-trial chrome safari}; do echo "  $which"
  case $which in chrome) [ -x "$C" ] || continue; W='process "Google Chrome"'; P='Google Chrome'; ("$C" --user-data-dir=/tmp/c-carry --no-first-run --no-default-browser-check --disable-search-engine-choice-screen http://127.0.0.1:8765/from.html http://127.0.0.1:8765/to.html > /dev/null 2>&1 < /dev/null) & sleep 10;;
    safari) W='process "Safari"'; P=Safari; open -a Safari http://127.0.0.1:8765/from.html; sleep 7; open -a Safari http://127.0.0.1:8765/to.html; sleep 3;;
    *) W=$US; P=hemo; D="$HOME/Library/Application Support/hemo"; rm -rf "$D" /tmp/m; mkdir -p "$D/default" /tmp/m; [ -n "$SIDE" ] && echo "$SIDE" > "$D/default/side"; ditto -xk /tmp/$which.zip /tmp/m; open /tmp/m/Hemoglobin.app; sleep 6; hands key 37 cmd wait 300 type http://127.0.0.1:8765/from.html key 36 wait 1300 key 17 cmd wait 700 type http://127.0.0.1:8765/to.html key 36 wait 1300;; esac
  events "set frontmost of $W to true" > /dev/null; events "set position of window 1 of $W to {5, 30}" > /dev/null; events "set size of window 1 of $W to {$WIDE, 640}" > /dev/null; sleep 1; /tmp/tabplaces "$P" | cut -c1-90 | sed 's/^/    a tab: /'
  read -r fx fy _ <<< "$(/tmp/tabplaces "$P" | grep 'From' | head -1)"; read -r tx ty _ <<< "$(/tmp/tabplaces "$P" | grep ' To' | head -1)"
  for goal in zone:120:240 area:120:70; do IFS=: read -r where gx gy <<< "$goal"; for thing in link:80:44 pic:70:110 words:80:184 card:100:245; do IFS=: read -r name x y <<< "$thing"
    hands click ${tx:-1} ${ty:-1} wait 500 key 53 wait 200 click ${fx:-1} ${fy:-1} wait 700; read -r _ px py _ <<< "$(said)"; [ $P = hemo ] && px=$([ -n "$SIDE" ] && echo 245 || echo 5) py=$([ -n "$SIDE" ] && echo 38 || echo 111)
    hands down $((px + x)) $((py + y)) wait 150 drag $((px + x + 8)) $((py + y + 4)) wait 60 drag $((px + x + 30)) $((py + y + 10)) wait 150 drag $((tx - 12)) $ty wait 100 drag $((tx - 4)) $ty wait 80 drag $tx $ty wait 1000; mid=$(said | cut -c1-14)
    hands drag $((px + gx - 20)) $((py + gy)) wait 120 drag $((px + gx - 5)) $((py + gy)) wait 120 drag $((px + gx)) $((py + gy)) wait 350 up $((px + gx)) $((py + gy)) wait 900; got=$(said); [ $name = pic ] && shot "$which-$where-$name"
    hands click ${fx:-1} ${fy:-1} wait 900; echo "    $name over the tab ($mid) into the $where: $got"; echo "        and the first page: $(said | sed 's/^[^|]*| //')"; done; done
  if [ $P = hemo ]; then events "set size of window 1 of $W to {1000, 640}" > /dev/null; /tmp/tabplaces hemo > /tmp/tabs; read -r fx fy _ < <(grep From /tmp/tabs); read -r tx ty _ < <(grep ' To' /tmp/tabs); hands click $fx $fy wait 500 right $tx $ty wait 700; for i in 1 2 3 4; do hands key 125 wait 60; done; shot "$which-beside-menu"; hands key 36 wait 1200
    web() { /tmp/tabplaces hemo web | grep -E '^-?[0-9]+ -?[0-9]+ [0-9]+ [0-9]+ ' | grep "$1" | head -1; }; read -r ax ay aw ah _ < <(web From); hands click $((ax + aw + 200)) $((ay + 450)) wait 800; read -r bx by bw bh _ < <(web To); echo "    beside each other: From at $ax $ay, $aw x $ah; To at $bx $by, $bw x $bh"; shot "$which-beside"
    for goal in zone:120:240 area:120:70; do IFS=: read -r where gx gy <<< "$goal"; for thing in link:80:44 pic:70:110 words:80:184 card:100:245; do IFS=: read -r name x y <<< "$thing"; [ -n "$bx" ] && [ -n "$ax" ] || continue
      hands click $((bx + 60)) $((by + 480)) wait 300 key 53 wait 200 click $((ax + 60)) $((ay + 480)) wait 500; [ $name = words ] && hands click $((ax + 60)) $((ay + 184)) 3 wait 300
      hands down $((ax + x)) $((ay + y)) wait 150 drag $((ax + x + 8)) $((ay + y + 4)) wait 60 drag $((ax + x + 30)) $((ay + y + 10)) wait 150 drag $((bx + gx - 20)) $((by + gy)) wait 200 drag $((bx + gx - 5)) $((by + gy)) wait 120 drag $((bx + gx)) $((by + gy)) wait 350 up $((bx + gx)) $((by + gy)) wait 700
      [ $name = pic ] && shot "$which-beside-$where"; one=$(said); hands click $((bx + 60)) $((by + 480)) wait 600; echo "    $name across into the $where: $(said)"; echo "        and the first page: $(sed 's/^[^|]*| //' <<< "$one")"; done; done
    /tmp/tabplaces hemo > /tmp/tabs; read -r tx ty _ < <(grep ' To' /tmp/tabs); hands right $tx $ty wait 700; for i in 1 2 3 4; do hands key 125 wait 60; done; hands key 36 wait 900; events "set size of window 1 of $W to {$WIDE, 640}" > /dev/null; sleep 0.6; read -r fx fy _ <<< "$(/tmp/tabplaces hemo | grep From | head -1)"; hands click $fx $fy wait 500; fi
  case $which in chrome) "$C" --user-data-dir=/tmp/c-carry --new-window http://127.0.0.1:8765/to.html > /dev/null 2>&1; sleep 3;; *) hands key 45 cmd wait 1500 key 37 cmd wait 300 type http://127.0.0.1:8765/to.html key 36 wait 1800;; esac
  events "set position of window 1 of $W to {520, 60}" > /dev/null; events "set size of window 1 of $W to {500, 600}" > /dev/null; sleep 0.8; read -r _ qx qy _ <<< "$(said)"; [ $P = hemo ] && qx=520 qy=141; echo "    two windows: $(events "get name of every window of $W" | cut -c1-200)"
  hands click 200 $((fy)) wait 700; for goal in zone:120:240 area:120:70; do IFS=: read -r where gx gy <<< "$goal"; for thing in link:80:44 pic:70:110 words:80:184 card:100:245; do IFS=: read -r name x y <<< "$thing"
    hands click $((qx + 400)) $((qy + 450)) wait 300 key 53 wait 200 click $((px + 300)) $((py + 480)) wait 500; [ $name = words ] && hands click $((px + 60)) $((py + 184)) 3 wait 300
    hands down $((px + x)) $((py + y)) wait 150 drag $((px + x + 8)) $((py + y + 4)) wait 60 drag $((px + x + 30)) $((py + y + 10)) wait 150 drag $((qx + gx - 20)) $((qy + gy)) wait 120 drag $((qx + gx - 5)) $((qy + gy)) wait 120 drag $((qx + gx)) $((qy + gy)) wait 350 up $((qx + gx)) $((qy + gy)) wait 900
    [ $name = pic ] && shot "$which-window-$where"; echo "    $name into the other window's $where: $(events "get name of every window of $W" | sed 's/ — Hemoglobin//g; s/ - Google Chrome[^,]*//g' | cut -c1-420)"; done; done
  case $which in chrome) pkill -f 'Google Chrome'; sleep 1; rm -rf /tmp/c-carry;; safari) pkill -x Safari;; *) hands key 12 cmd wait 1500; pkill -x hemo;; esac; sleep 2; done; ls ~/Library/Logs/DiagnosticReports 2>/dev/null | grep -i hemo; rm -rf /tmp/m "$HOME/Library/Application Support/hemo"; true
