#!/bin/bash
. .github/mac-tools.sh; set +u; H="$HOME/Library/Application Support/hemo"; U=http://127.0.0.1:8765; A=/tmp/m/Hemoglobin.app; J=com.apple.inputmethod.Kotoeri.RomajiTyping; C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'
cat > site/kana.html <<'PAGE'
<!doctype html><html lang=en><meta charset=utf-8><title>Kana</title><style>body { margin: 0; font: 20px system-ui } input, textarea { position: absolute; left: 40px; width: 400px; height: 40px; font: 20px system-ui; box-sizing: border-box }</style>
<form action=kana.html><textarea id=a style="top: 20px"></textarea><input id=p type=password name=p autocomplete=off style="top: 100px"><input id=b style="top: 180px"></form>
<script>let last = '-'; for (const k of ['compositionstart', 'compositionend']) for (const e of [a, b]) e.addEventListener(k, () => last = k === 'compositionstart' ? 'drafts' : 'done'); setInterval(() => document.title = `Kana ${outerHeight - innerHeight} | a=${a.value} | p=${p.value.length} | b=${b.value} | ${last} | ${document.activeElement.id}`, 100)</script>
PAGE
writes() { osascript -l JavaScript -e 'ObjC.import("Carbon"); ObjC.bindFunction("TISCopyCurrentKeyboardInputSource", ["id", []]); ObjC.bindFunction("TISGetInputSourceProperty", ["id", ["id", "id"]]); ObjC.unwrap($.TISGetInputSourceProperty($.TISCopyCurrentKeyboardInputSource(), $("TISPropertyInputSourceID")))' 2>&1 | tail -1 | sed 's/com.apple.inputmethod.Kotoeri.//'; }
name() { sleep 0.3; events "get name of window 1 of $W1" | grep -o 'Kana [-0-9].*' | sed 's/ — Hemoglobin.*//; s/ - Google Chrome.*//'; }
into() { local x y high; read -r _ high _ <<< "$(name)"; read -r x y <<< "$(events "get position of window 1 of $W1" | tr -d ,)"; hands click $((x + 200)) $((y + ${high:-80} + $1 + 20)) wait 500; }
types() { hands type 'nihongo' wait 1000; local said; said=$(name); echo "  $1: $(grep -q 'drafts' <<< "$said" && echo JAPANESE || echo LATIN) | $(cut -d'|' -f2- <<< "$said") | $(writes)"; shot "$w-$2"; hands key 53 wait 300 key 53 wait 300 key 0 cmd key 51 wait 300; }
for w in ${WHO:-trial safari chrome old}; do case $w in safari) W1='process "Safari"'; open -a Safari $U/kana.html; sleep 8;; chrome) W1='process "Google Chrome"'; ("$C" --user-data-dir=/tmp/c-ka --no-first-run --no-default-browser-check --disable-search-engine-choice-screen $U/kana.html > /dev/null 2>&1 < /dev/null) & sleep 9;;
    *) [ -f /tmp/$w.zip ] || continue; W1=$US; rm -rf /tmp/m "$H"; mkdir /tmp/m; ditto -xk /tmp/$w.zip /tmp/m; open -a $A $U/kana.html; sleep 6;; esac
  events "set position of window 1 of $W1 to {20, 40}" > /dev/null; events "set size of window 1 of $W1 to {960, 640}" > /dev/null; events "set frontmost of $W1 to true" > /dev/null; sleep 1; echo "=== $w: $(name)"
  into 20; hands writes $J wait 3000 > /dev/null; hands key 104 wait 800; types 'the kana key, in the first field' 1; types 'once more' 2
  for i in $(seq ${TIMES:-2}); do into 100; hands type 'geheim' wait 600; echo "    a password: $(name | cut -d'|' -f3) | $(writes)"; into 180; echo "    back in a text field: $(writes)"; types "after the password field, $i" 3$i; [ $i = 1 ] && { hands key 104 wait 800; types 'and after the kana key' 4; }; done
  into 100; hands type 'geheim' wait 300 key 36 wait 2000; into 20; types 'after a sign-in, a new page' 5; hands writes com.apple.keylayout.ABC wait 500 > /dev/null
  case $w in safari) pkill -x Safari;; chrome) pkill -f 'Google Chrome'; rm -rf /tmp/c-ka;; *) hands key 12 cmd wait 1500; pkill -x hemo;; esac; sleep 1.5; done
rm -rf /tmp/m "$H"; true
