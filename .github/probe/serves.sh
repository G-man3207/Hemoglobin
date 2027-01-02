#!/bin/bash
. .github/mac-tools.sh; set +u; C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'; ITEM='Convert Text to Traditional Chinese'
cat > site/serves.html <<'PAGE'
<!doctype html><html lang=en><meta charset=utf-8><title>x</title><style>body > * { position: absolute; left: 0; margin: 0; width: 500px; font: 20px/30px monospace; padding: 0 }</style>
<textarea id=t style="top: 0; height: 60px">two 汉语词 here</textarea><input id=i value="two 汉语词 here" style="top: 80px"><div id=e contenteditable style="top: 140px">two 汉语词 here</div><p id=p style="top: 220px">two 汉语词 here</p>
<script>
const all = [t, i, e, p]; let last = ''
const pick = n => { const x = all[n]; if (x.select) { x.focus(); x.setSelectionRange(4, 7) } else { if (x === e) x.focus(); else document.activeElement.blur(); getSelection().setBaseAndExtent(x.firstChild, 4, x.firstChild, 7) } last = ''; say() }
const say = () => document.title = `serves [${t.value}] [${i.value}] [${e.textContent}] [${p.textContent}] ${last}`
onkeydown = k => { if (/^[1-4]$/.test(k.key) && k.ctrlKey) { k.preventDefault(); pick(k.key - 1) } }; for (const n of ['beforeinput', 'input']) document.addEventListener(n, x => { last += `${n}:${x.inputType}(${x.data ?? x.dataTransfer?.getData('text/plain')}) `; say() }); document.addEventListener('paste', () => { last += 'paste '; say() }); say()
</script>
PAGE
[ -f /tmp/trial.zip ] || [ ! -f hemo ] || { make_app; ditto -ck --keepParent out/Hemoglobin.app /tmp/trial.zip; rm -rf out/Hemoglobin.app; }; case " ${WHO:-old} " in *' old '*) curl -fsSL -o /tmp/old.zip https://github.com/G-man3207/Hemoglobin/releases/download/v${OLD:-0.6.7}/Hemoglobin-macos-arm64.zip;; esac
for which in ${WHO:-textedit safari chrome old}; do
  case $which in chrome) W='process "Google Chrome"'; ("$C" --user-data-dir=/tmp/c-serves --no-first-run --no-default-browser-check --disable-search-engine-choice-screen "http://127.0.0.1:8765/serves.html" > /dev/null 2>&1 < /dev/null) & sleep 10;;
    safari) W='process "Safari"'; open -a Safari http://127.0.0.1:8765/serves.html; sleep 8;;
    textedit) W='process "TextEdit"'; printf '\xef\xbb\xbf汉语词 here' > /tmp/serves.txt; open -a TextEdit /tmp/serves.txt; sleep 4;;
    *) [ -f /tmp/$which.zip ] || continue; W=$US; rm -rf "$HOME/Library/Application Support/hemo" /tmp/m; mkdir /tmp/m; ditto -xk /tmp/$which.zip /tmp/m; open /tmp/m/Hemoglobin.app; sleep 6; hands key 37 cmd wait 300 type "http://127.0.0.1:8765/serves.html" key 36 wait 1500;; esac
  events "set frontmost of $W to true" > /dev/null; sleep 0.8; echo "  $which"
  text() { if [ $which = textedit ]; then events "get value of text area 1 of scroll area 1 of window 1 of $W"; else events "get name of window 1 of $W" | sed 's/ — Hemoglobin//; s/ - Google Chrome//'; fi; }
  serve() { events "tell $W to click menu bar item 2 of menu bar 1" > /dev/null; sleep 0.7; events "tell $W to click menu item \"Services\" of menu 1 of menu bar item 2 of menu bar 1" > /dev/null; sleep 1.2; local n; n=$(events "tell $W to get name of every menu item of menu 1 of menu item \"Services\" of menu 1 of menu bar item 2 of menu bar 1" | tr ',' '\n' | grep -c "$ITEM"); if [ "$n" = 0 ]; then shot "serves-none-$which"; hands key 53 wait 200 key 53 wait 200 key 53 wait 200; else events "tell $W to click menu item \"$ITEM\" of menu 1 of menu item \"Services\" of menu 1 of menu bar item 2 of menu bar 1" | grep -i error | cut -c1-160; sleep 2.5; fi; echo "    $1: in the menu $n; $(text)"; }
  if [ $which = textedit ]; then hands key 126 cmd key 124 shift key 124 shift key 124 shift wait 200; serve 'three words'; shot "serves-$which"
  else for q in '18:a text area' '19:a field' '20:an editable text' '21:plain text'; do hands key ${q%%:*} ctrl wait 400; serve "${q#*:}"; done; shot "serves-$which"; hands key 18 ctrl wait 300 key 6 cmd wait 500; echo "    after Command+Z: $(text)"; fi
  case $which in chrome) pkill -f 'Google Chrome'; sleep 1; rm -rf /tmp/c-serves;; safari) pkill Safari;; textedit) pkill TextEdit;; *) pkill -x hemo;; esac; sleep 2
done; rm -rf /tmp/m "$HOME/Library/Application Support/hemo"; true
