#!/bin/bash
. .github/mac-tools.sh; set +u; P=.github/probe; C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'; swiftc -o /tmp/wins $P/wins.swift 2>&1 | grep error
echo '<!doctype html><html lang=en><title>t</title><body style="margin: 0"><a id=b href="#there" style="position: absolute; left: 100px; top: 100px; width: 200px; height: 100px; background: #cde">press</a><script>let n = 0, d = 0, o = 0, m = 0; const say = () => document.title = `through: clicks ${n} downs ${d} over ${o} moves ${m} focus ${document.hasFocus() ? 1 : 0} ${location.hash}`; b.onclick = () => { n++; setTimeout(say, 50) }; b.onmousedown = () => { d++; say() }; b.onmouseover = () => { o++; say() }; onmousemove = () => { m++; say() }; onfocus = onblur = say; say()</script>' > site/through.html
[ -f /tmp/trial.zip ] || [ ! -f hemo ] || { make_app; ditto -ck --keepParent out/Hemoglobin.app /tmp/trial.zip; rm -rf out/Hemoglobin.app; }; case " ${WHO:-old} " in *' old '*) curl -fsSL -o /tmp/old.zip https://github.com/G-man3207/Hemoglobin/releases/download/v${OLD:-0.6.6}/Hemoglobin-macos-arm64.zip;; esac
echo note > /tmp/note.txt
said() { echo "    $1: $(events "get name of window 1 of $W" | sed 's/ — Hemoglobin//g; s/ - Google Chrome//g'); in front: $(events 'get name of first process whose frontmost is true')"; }
behind() { open -a TextEdit /tmp/note.txt; for i in 1 2 3 4 5 6 7 8; do sleep 0.7; events 'set position of window 1 of process "TextEdit" to {715, 260}' > /dev/null; [ "$(events 'get position of window 1 of process "TextEdit"')" = '715, 260' ] && break; done; events 'set position of window 1 of process "TextEdit" to {715, 260}' > /dev/null; events 'set size of window 1 of process "TextEdit" to {290, 260}' > /dev/null; events 'set frontmost of process "TextEdit" to true' > /dev/null; sleep 1; }
for which in ${WHO:-old trial chrome safari}; do
  y=18
  case $which in chrome) W='process "Google Chrome"'; app='Google Chrome'; ("$C" --user-data-dir=/tmp/c-through --no-first-run --no-default-browser-check --disable-search-engine-choice-screen "http://127.0.0.1:8765/second.html" > /dev/null 2>&1 < /dev/null) & sleep 10;;
    safari) W='process "Safari"'; app=Safari; y=66; open -a Safari "http://127.0.0.1:8765/second.html"; sleep 8;;
    *) [ -f /tmp/$which.zip ] || continue; W=$US; rm -rf "$HOME/Library/Application Support/hemo" /tmp/m; mkdir /tmp/m; ditto -xk /tmp/$which.zip /tmp/m; app=/tmp/m/Hemoglobin.app; open $app; sleep 6; open -a $app "http://127.0.0.1:8765/second.html"; sleep 2;; esac
  echo "  $which"; open -a "$app" "http://127.0.0.1:8765/through.html"; sleep 2.5; events "set position of window 1 of $W to {5, 30}" > /dev/null; events "set size of window 1 of $W to {700, 600}" > /dev/null; sleep 1
  hands move 150 520 wait 400; behind; said 'another program in front'
  hands move 160 270 move 190 262 move 200 260 wait 700; said 'the mouse over the link'; shot "$which-over"
  hands click 200 260 wait 1000; said 'one click'; /tmp/wins; hands click 210 262 wait 800; said 'and a second'
  behind; hands click 150 $((30 + y)) wait 1200; said 'one click on the first tab'; shot "$which-tab"; events "set frontmost of $W to true" > /dev/null; sleep 0.4; hands key 19 cmd wait 600
  behind; hands right 200 260 wait 1200; said 'the right button'; shot "$which-right"; hands key 53 wait 500
  events "set frontmost of $W to true" > /dev/null; sleep 0.5; hands key 45 cmd wait 1800; events "set position of window 1 of $W to {520, 330}" > /dev/null; events "set size of window 1 of $W to {500, 330}" > /dev/null; sleep 0.8
  if [ $which = safari ] || [ $which = chrome ]; then open -a "$app" "http://127.0.0.1:8765/second.html"; else hands type "http://127.0.0.1:8765/second.html" key 36; fi; sleep 2
  both() { echo "    $1: $(events "get name of every window of $W" | sed 's/ — Hemoglobin//g; s/ - Google Chrome//g'); $(/tmp/wins | grep -o 'In front:.*' | cut -c1-90)"; }
  both 'two windows of its own'; hands move 160 270 move 190 262 move 200 260 wait 700; both 'the mouse over the link of the one behind'; hands click 200 260 wait 1000; both 'one click there'; hands click 210 262 wait 800; both 'and a second'; shot "$which-two"
  case $which in old|trial)
    behind; hands down 620 48 wait 150 drag 640 70 wait 100 drag 660 100 wait 100 drag 670 118 wait 300 up 670 118 wait 900; echo "    pulled by its bar from behind: it is at $(events "get position of window 1 of $W") (50 more each), $(events "get name of window 1 of $W" | cut -c1-40)"; events "set position of window 1 of $W to {5, 30}" > /dev/null
    behind; both 'before a click on the red button of the large one'; hands click 25 48 wait 1200; both 'after it, that window is gone';;
  esac
  case $which in chrome) pkill -f 'Google Chrome'; sleep 1; rm -rf /tmp/c-through;; safari) pkill Safari;; *) pkill -x hemo;; esac; pkill TextEdit; sleep 2
done; rm -rf /tmp/m "$HOME/Library/Application Support/hemo"; true
