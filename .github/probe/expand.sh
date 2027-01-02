#!/bin/bash
. .github/mac-tools.sh; set +u; P=.github/probe; cc -O2 -framework ApplicationServices -o /tmp/expand $P/expand.c 2>&1 | grep -A3 error; C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'; [ -f hemo ] && make_app
cat > site/expand.html <<'PAGE'
<!doctype html><meta charset=utf-8><title>expand</title><body style="margin: 20px"><input id=i style="width: 500px"><br><textarea id=t rows=4 cols=60></textarea><div id=d contenteditable style="border: 1px solid; min-height: 40px; width: 500px"></div><script>
let keys = 0, inputs = 0; onkeydown = e => { if (e.key !== 'Backspace') keys++ }; const show = () => document.title = `[${i.value}] [${t.value.replace(/\n/g, '↩')}] [${d.innerText.replace(/\n/g, '↩')}] ${keys} keys ${inputs} inputs`; oninput = () => { inputs++; show() }; i.focus()
</script>
PAGE
T='Grüße, 100 % + 日本語 😀 (a) "b" @ end'
for who in ours chrome safari; do
  case $who in ours) [ -d out/Hemoglobin.app ] || continue; p=hemo; rm -rf "$HOME/Library/Application Support/hemo"; open $PWD/out/Hemoglobin.app; sleep 5;; chrome) p='Google Chrome'; ("$C" --user-data-dir=/tmp/c-x --no-first-run --no-default-browser-check --disable-search-engine-choice-screen "http://127.0.0.1:8765/second.html" > /dev/null 2>&1 < /dev/null) & sleep 10;; safari) p=Safari; open -a Safari "http://127.0.0.1:8765/second.html"; sleep 8;; esac
  W="window 1 of (first process whose name is \"$p\" and background only is false)"; events "set frontmost of process \"$p\" to true" > /dev/null; events "set position of $W to {25, 40}" > /dev/null; events "set size of $W to {900, 600}" > /dev/null; sleep 1
  hands key 37 cmd wait 400 type "http://127.0.0.1:8765/expand.html" key 36 wait 2500
  for chunk in 1 20; do for where in "300 135 a field" "300 165 a text area" "300 215 an editable part"; do set -- $where; hands click $(($1 + 0)) $(($2 + 20)) wait 400 key 0 cmd wait 200 key 51 wait 200 type ";sig" wait 400; /tmp/expand back 4 $chunk "$T"; sleep 1; echo "  $who, $chunk in each, ${*:3}: $(events "get name of $W" | sed 's/ — Hemoglobin//; s/ - Google Chrome//')"; done; done
  hands key 37 cmd wait 500 key 51 wait 200; /tmp/expand 20 "127.0.0.1:8765/second.html?q=ä+%25"; sleep 0.5; hands key 36 wait 2000; echo "  $who, the address: $(events "get name of $W")"; screencapture -x -t jpg out/expand-$who.jpg
  case $who in ours) hands key 12 cmd;; chrome) pkill -f 'Google Chrome';; safari) pkill Safari;; esac; sleep 3
done; true
