#!/bin/bash
. .github/mac-tools.sh; set +u; H="$HOME/Library/Application Support/hemo"; U=http://127.0.0.1:8765; A=/tmp/m/Hemoglobin.app; M=com.apple.inputmethod; L=com.apple.keylayout; C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'
K=${KEYS:-$M.Kotoeri.RomajiTyping.Japanese $M.Kotoeri.RomajiTyping.Japanese.Katakana $M.SCIM.ITABC $M.Korean.2SetKorean $L.Russian $L.Greek $L.Hebrew $L.Arabic $L.German}
cat > site/tongue.html <<'PAGE'
<!doctype html><html lang=en><meta charset=utf-8><title>Tongue</title><style>body { margin: 0; font: 20px system-ui } input, textarea { position: absolute; left: 40px; width: 400px; height: 40px; font: 20px system-ui; box-sizing: border-box }</style>
<form action=tongue.html><textarea id=a style="top: 20px"></textarea><input id=p type=password name=p autocomplete=off style="top: 100px"><input id=b style="top: 180px"></form>
<script>let last = '-'; for (const k of ['compositionstart', 'compositionend']) b.addEventListener(k, () => last = k === 'compositionstart' ? 'drafts' : 'done'); b.addEventListener('focus', () => last = '-'); setInterval(() => document.title = `Tongue ${outerHeight - innerHeight} | a=${a.value} | p=${p.value.length} | b=${b.value} ${last} | ${document.activeElement.id}`, 100)</script>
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
name() { sleep 0.3; events "get name of window 1 of $W1" | grep -o 'Tongue [-0-9].*' | sed 's/ — Hemoglobin.*//; s/ - Google Chrome.*//'; }
into() { hands click $((X + 200)) $((Y + HIGH + $1 + 20)) wait 500; }
front() { events "set frontmost of $1 to true" > /dev/null; sleep 1.2; }
came() { hands type 'ka' wait 700; name | cut -d'|' -f4; hands key 53 wait 200 key 53 wait 200 key 0 cmd key 51 wait 200; }
for w in ${WHO:-trial safari chrome old}; do case $w in safari) W1='process "Safari"'; open -a Safari $U/tongue.html; sleep 8;; chrome) W1='process "Google Chrome"'; ("$C" --user-data-dir=/tmp/c-to --no-first-run --no-default-browser-check --disable-search-engine-choice-screen $U/tongue.html > /dev/null 2>&1 < /dev/null) & sleep 9;;
    *) [ -f /tmp/$w.zip ] || continue; W1=$US; rm -rf /tmp/m "$H"; mkdir /tmp/m; ditto -xk /tmp/$w.zip /tmp/m; open -a $A $U/tongue.html; sleep 6;; esac
  events "set position of window 1 of $W1 to {20, 40}" > /dev/null; events "set size of window 1 of $W1 to {960, 640}" > /dev/null; front "$W1"
  read -r X Y <<< "$(events "get position of window 1 of $W1" | tr -d ,)"; read -r _ HIGH _ <<< "$(name)"; echo "=== $w: $(name), at $X $Y"
  for k in $K; do
    pick $L.ABC; into 20; pick "$k"; into 100; into 20; pick $L.ABC; pick "$k"
    b=$(writes); into 100; i=$(writes); hands type 'ab' wait 300; into 180; a=$(writes); echo "  $b > $i > $a | $(came) | $(name | cut -d'|' -f3)"
    pick $L.ABC; pick "$k"; into 100; front 'process "Finder"'; f=$(writes); front "$W1"; i=$(writes); into 180; a=$(writes); echo "      by way of the Finder, which writes $f: > $i > $a | $(came)"
    pick $L.ABC; pick "$k"; into 100; pick ${HAND:-$L.ABC}; i=$(writes); into 180; a=$(writes); echo "      another one chosen in the field: > $i > $a | $(came)"
    into 100; hands key 0 cmd key 51 wait 200; done
  shot "$w"; pick $L.ABC
  case $w in safari) pkill -x Safari;; chrome) pkill -f 'Google Chrome'; sleep 1; rm -rf /tmp/c-to;; *) hands key 12 cmd wait 1500; pkill -x hemo;; esac; sleep 1.5; done
rm -rf /tmp/m "$H"; true
