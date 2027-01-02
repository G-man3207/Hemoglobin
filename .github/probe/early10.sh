#!/bin/bash
. .github/mac-tools.sh; set +u; P=.github/probe; H="$HOME/Library/Application Support/hemo"; U=http://127.0.0.1:8765; A=/tmp/m/Hemoglobin.app; M=com.apple.inputmethod; L=com.apple.keylayout; C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'; N=${TIMES:-6}
K=${KEYS:-$L.ABC $M.Kotoeri.RomajiTyping.Japanese $M.Korean.2SetKorean $M.SCIM.ITABC}; cc -O2 -framework ApplicationServices -o /tmp/expand $P/expand.c 2>&1 | grep -A3 error
cat > site/early.html <<'PAGE'
<!doctype html><html lang=en><meta charset=utf-8><title>Early</title><style>body { margin: 0 } textarea { position: absolute; left: 40px; top: 20px; width: 400px; height: 40px; font: 20px system-ui; box-sizing: border-box }</style><textarea id=a autofocus></textarea>
<script>const busy = +location.search.slice(1); addEventListener('keydown', e => { for (const end = performance.now() + busy; e.metaKey && performance.now() < end;); }); setInterval(() => document.title = `Early ${outerHeight - innerHeight} [${a.value}]`, 50)</script>
PAGE
cat > /tmp/tongue.js <<'JS'
ObjC.import('Carbon')
ObjC.bindFunction('TISCreateInputSourceList', ['id', ['id', 'bool']]); ObjC.bindFunction('TISGetInputSourceProperty', ['id', ['id', 'id']]); ObjC.bindFunction('TISEnableInputSource', ['int', ['id']]); ObjC.bindFunction('TISSelectInputSource', ['int', ['id']]); ObjC.bindFunction('TISCopyCurrentKeyboardInputSource', ['id', []])
function run([id]) {
  const name = s => ObjC.unwrap($.TISGetInputSourceProperty(s, $('TISPropertyInputSourceID'))) ?? ''
  if (!id) return name($.TISCopyCurrentKeyboardInputSource()).replace(/^com\.apple\.(inputmethod|keylayout)\./, '')
  const all = $.TISCreateInputSourceList($(), true), list = Array.from({ length: all.count }, (_, i) => all.objectAtIndex(i)), own = list.filter(s => id === name(s))
  for (const s of list) if (id.startsWith(name(s) + '.') || id === name(s)) $.TISEnableInputSource(s)
  return own.length ? own.map(s => $.TISSelectInputSource(s)).join(' ') : 'there is none'
}
JS
writes() { osascript -l JavaScript /tmp/tongue.js 2>&1 | tail -1; }
pick() { local r; for i in 1 2 3; do r=$(osascript -l JavaScript /tmp/tongue.js "$1" 2>&1 | tail -1); [ "$r" = 0 ] && break; sleep 0.6; done; [ "$r" = 0 ] || echo "  $1 can't be chosen: $r"; sleep 1; }
page() { events "get name of every window of $W1" | grep -oE 'Early [-0-9]+ \[[^]]*\]' | head -1; }
bar() { osascript -e "tell application \"System Events\" to tell $W1 to get value of attribute \"AXValue\" of (get value of attribute \"AXFocusedUIElement\")" 2>&1 | tr '\n' ' ' | cut -c1-60; }
for w in ${WHO:-trial safari chrome old}; do case $w in safari) W1='process "Safari"'; open -a Safari $U/early.html; sleep 8;; chrome) W1='process "Google Chrome"'; ("$C" --user-data-dir=/tmp/c-ea --no-first-run --no-default-browser-check --disable-search-engine-choice-screen $U/early.html > /dev/null 2>&1 < /dev/null) & sleep 9;;
    *) [ -f /tmp/$w.zip ] || continue; W1=$US; rm -rf /tmp/m "$H"; mkdir /tmp/m; ditto -xk /tmp/$w.zip /tmp/m; open -a $A $U/early.html; sleep 6;; esac
  events "set position of window 1 of $W1 to {20, 40}" > /dev/null; events "set size of window 1 of $W1 to {960, 640}" > /dev/null; events "set frontmost of $W1 to true" > /dev/null; sleep 1.2
  read -r X Y <<< "$(events "get position of window 1 of $W1" | tr -d ,)"; read -r _ HIGH _ <<< "$(page)"; echo "=== $w: $(page), at $X $Y"
  for busy in 0 150; do pick $L.ABC; hands key 37 cmd wait 500 type "127.0.0.1:8765/early.html?$busy" key 36 wait 2500
    for k in $K program; do [ $k = program ] && pick $L.ABC || pick "$k"; lost=0; seen=
      for i in $(seq $N); do hands click $((X + 200)) $((Y + HIGH + 40)) wait 400
        if [ $k = program ]; then hands key 37 cmd; /tmp/expand 20 'words of another program'; else hands key 37 cmd type 'kaki'; fi; sleep 1
        in=$(page | sed 's/^Early [-0-9]* //'); [ "$in" = '[]' ] || lost=$((lost + 1)); seen+=" $in|$(bar)"; [ $i = 1 ] && [ $busy = 150 ] && shot "$w-${k##*.}"
        hands key 53 wait 150 key 53 wait 150 key 53 wait 150 click $((X + 200)) $((Y + HIGH + 40)) wait 300 key 0 cmd key 51 wait 200; done
      echo "  a page that takes $busy ms, $([ $k = program ] && echo program || writes): $lost of $N times the page got letters;$seen"; done; done
  pick $L.ABC; case $w in safari) pkill -x Safari;; chrome) pkill -f 'Google Chrome'; sleep 1; rm -rf /tmp/c-ea;; *) hands key 12 cmd wait 1500; pkill -x hemo;; esac; sleep 1.5; done
rm -rf /tmp/m "$H"; true
