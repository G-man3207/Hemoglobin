#!/bin/bash
# Opens the window of the hemo in this folder, uses it as a person does, and leaves pictures of the screen in out/.
set -u
mkdir -p out site
sw_vers
cat > site/index.html <<'PAGE'
<!doctype html><html lang=en><title>Tasks</title><style>body { font: 16px system-ui; margin: 24px } p { margin: 6px 0 } .long { height: 3000px; background: linear-gradient(#fff, #9cf) }</style>
<h1 onclick="this.requestPointerLock()">Tasks</h1><form onsubmit="event.preventDefault(); done.textContent = n.value; n.value = ''"><input id=n aria-label=New> <button>Add</button> <b id=done></b></form>
<textarea id=t cols=40 rows=3></textarea> <button onclick="document.documentElement.requestFullscreen()">Fill the screen</button> <a href="/second.html">A link</a> <a href="/second.html" download=second.txt>Keep it</a> <a href="mailto:me@example.com">Write</a>
<p style="font-size: 32px">😀 Grüße, 日本語</p><div class=long></div>
<script>
// The title of the window tells what the page has heard.
let last = [], told = 0
const say = text => { last.push(text); last = last.slice(-6); clearTimeout(told); told = setTimeout(() => { document.title = last.join(' | ') + ` [${n.value}] [${t.value.replace(/\n/g, '↩')}] ${Math.round(scrollY)} ${innerWidth}x${innerHeight}@${devicePixelRatio}` }, 60) }
const mods = e => ['ctrl', 'alt', 'shift', 'meta'].filter(m => e[m + 'Key']).join('+')
for (const type of ['keydown', 'keyup', 'mousedown', 'mouseup', 'contextmenu', 'compositionstart', 'compositionend', 'paste', 'copy']) addEventListener(type, e => say(`${type} ${e.key ?? e.button ?? e.data ?? ''} ${mods(e)}`.trim()), true)
addEventListener('wheel', e => say(`wheel ${e.deltaX},${e.deltaY} ${mods(e)}`.trim()))
for (const type of ['scroll', 'resize', 'fullscreenchange', 'focus', 'blur']) addEventListener(type, () => say(type))
document.addEventListener('visibilitychange', () => say(document.visibilityState))
document.addEventListener('pointerlockchange', () => say(document.pointerLockElement ? 'held' : 'free'))
addEventListener('mousemove', e => { if (document.pointerLockElement) say(`${e.movementX},${e.movementY}`) })
</script>
PAGE
echo '<!doctype html><title>Second</title><h1>Second</h1>' > site/second.html
python3 -m http.server 8765 --directory site > /dev/null 2>&1 &
server=$!
trap 'kill $server; pkill hemo; cp ~/Library/Logs/DiagnosticReports/*hemo* out/ 2>/dev/null' EXIT
sleep 1
n=0
shot() { n=$((n + 1)); screencapture -C -x ${2:-} "out/$(printf %02d $n)-$1.png" || echo "no picture of $1"; }
hands() { osascript -l JavaScript .github/mac-hands.js "$@"; }
events() { osascript -e "tell application \"System Events\" to $1" 2>&1; }
US='(first process whose name is "hemo" and background only is false)'
# What the window in front is called: the page writes there what it heard.
title() { sleep 0.4; echo "$1: $(events "get name of window 1 of $US" | sed 's/ — Hemoglobin//')"; }
place() { events "get {position, size} of window 1 of $US" | tr -d ,; }
# A place in the window in front, wherever that is now.
at() { read -r x y w h <<< "$(place)"; echo $((x + $1)) $((y + $2)); }
corner() { read -r x y w h <<< "$(place)"; echo $((x + w - $1)) $((y + h - $1)); }
./hemo http://127.0.0.1:8765/ > out/hemo.txt 2>&1 &
hemo=$!
sleep 5; shot page; echo "It is at $(place)"
ps -axo pid,ppid,rss,command | grep '[h]emo'

echo '--- Typing'
hands click $(at 100 174) type 'Buy bread' wait 200 key 36 wait 200 type 'Caf' key 14 alt key 14 wait 100 type ' ' key 0 alt; title typed
hands key 0 cmd key 7 cmd wait 200 click $(at 100 230) key 9 cmd wait 200 type ' and more'; title 'cut and pasted'; echo "clipboard: $(pbpaste)"
printf 'from elsewhere' | pbcopy; hands key 9 cmd; title pasted
hands key 36 type 'one two' key 123 cmd type '<' key 124 cmd type '>' key 0 ctrl type '(' key 14 ctrl type ')' key 123 alt type '_'; title 'ends of lines'
hands key 51 alt key 14 ctrl key 51 cmd; title 'deleted'
hands move $(at 500 500) wheel 0 -60 wait 400; title 'the wheel'; hands wheel 0 60
hands type 'e' hold 14 1200 wait 500; shot hold; hands key 19 wait 300; title 'an accent of a key that is held'
hands key 49 cmd ctrl wait 2500; shot emoji; hands key 53 wait 500; title 'emoji and symbols'
hands move $(at 500 500) wheel 0 -60 wait 400; title 'the wheel after that'; hands wheel 0 60
hands key 0 cmd key 51 writes com.apple.inputmethod.Kotoeri.RomajiTyping wait 1500 type 'nihongo' wait 700; title 'a draft in Japanese'; shot japanese
hands key 49 wait 700 key 49 wait 1200; shot japanese-words; hands key 36 wait 500 key 36 wait 700; title 'written in Japanese'; hands move $(at 500 500) wheel 0 -60 wait 400; title 'the wheel after that'; hands wheel 0 60 writes com.apple.keylayout.ABC wait 3000

echo '--- The mouse'
hands move $(at 500 500) wheel 0 -300 wait 600; title wheel; hands wheel 0 900 wait 600; title 'and back'
hands fingers 0 -25 10 off wait 600; title 'two fingers on the touchpad'; hands fingers 0 30 10 off wait 400
hands pinch 0.05 10 wait 600; title 'pinched larger'; hands pinch -0.05 12 wait 600; title 'and smaller'; hands key 29 cmd wait 300
hands move $(at 100 230) wait 200; shot 'pointer-text'; hands move $(at 495 230) wait 200; shot 'pointer-link'
hands right $(at 500 560) wait 400; shot menu; hands key 53 wait 200 press $(at 500 560) ctrl wait 400; shot 'menu-by-control'; hands key 53 wait 200
hands click $(at 60 122) wait 500 by 30 -20 by 10 5 wait 300; title 'the page has the mouse'; hands key 53 wait 500; title 'and gives it back'
echo '--- Shortcuts, tabs and the menu bar'
hands key 17 cmd wait 800 type 'example.com' wait 600; shot address; hands key 53 key 13 cmd wait 500; title 'after a tab came and went'
hands key 3 cmd wait 300 type 'link' wait 500; shot find; hands key 53
hands key 24 cmd key 24 cmd wait 500; title zoomed; hands key 29 cmd wait 300
hands press $(at 495 230) cmd wait 800; title 'a link with Command'; hands key 48 ctrl wait 800; title 'the next tab'; hands key 13 cmd wait 500
hands click $(at 495 230) wait 1000; title 'a link'; hands key 33 cmd wait 1000; title 'back'; hands key 30 cmd wait 1000; title 'forward'
hands move $(at 500 500) fingers 12 0 8 wait 200; shot swipe; hands fingers 12 0 12 wait 200; shot 'swipe-far'; hands off wait 1200; title 'back by two fingers'
hands click $(at 545 230) wait 1500; echo "a download: $(cat ~/Downloads/second.txt), $(xattr -p com.apple.quarantine ~/Downloads/second.txt)"
hands click $(at 600 230) wait 1000; shot outside; hands key 53 wait 300
hands key 31 cmd wait 2500; shot panel; hands key 5 cmd shift wait 1500 type "$PWD/site/second.html" wait 1000 key 36 wait 1500; shot 'panel-file'; hands key 36 wait 2000; title 'a file from the panel'; hands key 33 cmd wait 1000
for menu in Hemoglobin Edit View Window; do events "click menu bar item \"$menu\" of menu bar 1 of $US" > /dev/null & sleep 1; shot "menu-$menu"; hands key 53; wait $!; sleep 0.5; done
events "click menu item \"New Window\" of menu \"File\" of menu bar 1 of $US" > /dev/null; sleep 2; shot 'two-windows'
hands key 50 cmd wait 500; title 'the other window'; hands key 50 cmd wait 300 key 13 cmd wait 800; echo "windows: $(events "get name of every window of $US")"

echo '--- The window'
hands down $(at 500 18) drag $(at 530 48) up $(at 530 48) wait 400; echo "moved by 30, 30: $(place)"
hands click $(at 600 18) 2 wait 1000; echo "double click on the bar: $(place)"; hands click $(at 600 18) 2 wait 1000; echo "and once more: $(place)"
from=$(corner 1); to=$(at 700 500); hands down $from drag $(at 850 580) wait 30; shot pulls; hands drag $to up $to wait 600; echo "smaller: $(place)"; title resized; shot smaller
hands key 3 cmd ctrl wait 2500; title 'full screen'; shot 'full-screen'; hands move 500 0 wait 1200; shot 'full-screen-bar'; hands move 500 400 key 3 cmd ctrl wait 2500; title 'no longer'; place
hands click $(at 420 230) wait 2500; title 'the page fills it'; shot 'page-full'; hands key 53 wait 2500; title 'and leaves'; place
hands key 46 cmd wait 1500; echo "put away: $(events "get value of attribute \"AXMinimized\" of window 1 of $US")"; events "set value of attribute \"AXMinimized\" of window 1 of $US to false" > /dev/null; sleep 1
hands key 4 cmd wait 800; echo "visible after Cmd+H: $(events "get visible of $US")"; events "set visible of $US to true"; events "set frontmost of $US to true"; sleep 1; title 'back again'
events 'tell appearance preferences to set dark mode to true'; sleep 2; shot dark; events 'tell appearance preferences to set dark mode to false'

echo '--- A sharp screen'
osascript -l JavaScript .github/mac-screen.js 25 2> out/screen.txt & sleep 6; cat out/screen.txt; read -r x y <<< "$(sed -n 's/^It is at //p' out/screen.txt)"
events "set position of window 1 of $US to {$((x + 100)), $((y + 60))}"; sleep 2; place; title 'on the sharp one'; shot sharp '-D 2'
hands move $(at 400 400) wheel 0 -120 wait 500; title 'scrolled there'; shot sharp-scrolled '-D 2'; wait $!; sleep 1; echo "the screen is gone: $(place)"; title 'on the other one'

echo '--- An agent on the page of the user, and a window for test suites'
./hemo --window snapshot > out/agent.txt 2>&1 & agent=$!; sleep 2; shot agent; hands click $(at 518 216) wait 2000; shot 'agent-in'; kill $agent 2> /dev/null; head -c 300 out/agent.txt
./hemo --remote-debugging-port=9333 > out/driver.txt 2>&1 & suite=$!; sleep 2; there=http://127.0.0.1:9333/session
id=$(curl -s -X POST $there -d '{"capabilities":{}}' | sed 's/.*"sessionId":"\([^"]*\)".*/\1/'); curl -s -X POST "$there/$id/url" -d '{"url":"http://127.0.0.1:8765/second.html"}'; sleep 1; shot suite
curl -s "$there/$id/title"; curl -s -X DELETE "$there/$id"; kill $suite; sleep 1; cat out/driver.txt
echo '--- A private window, and what all of it costs'
events "click menu item \"New Private Window\" of menu \"File\" of menu bar 1 of $US" > /dev/null; sleep 4; shot private; ps -axo pid,ppid,command | grep '[h]emo'; hands key 13 cmd wait 1500
top -l 2 -s 5 -stats pid,ppid,cpu,mem,command | grep hemo | tail -n $(($(pgrep hemo | wc -l)))

echo '--- The end'
events "set frontmost of $US to true"; hands wait 500 key 12 cmd wait 2000
kill -0 $hemo 2> /dev/null && echo 'still there after Cmd+Q' || { wait $hemo; echo "ended by Cmd+Q with status $?"; }
ps -axo pid,ppid,command | grep '[h]emo'
# Each in a process group of its own, as at a terminal.
set -m
./hemo http://127.0.0.1:8765/ & p=$!; sleep 4; pkill -9 -f 'hemo --cocoa'; wait $p; echo "when the process with the windows was killed, the status was $?, and so many were left: $(pgrep hemo | wc -l)"
./hemo http://127.0.0.1:8765/ & p=$!; sleep 4; kill -INT -- -$p; wait $p; echo "after Control+C the status was $?, and so many were left: $(sleep 1; pgrep hemo | wc -l)"
set +m
echo '--- An app'
app=out/Hemoglobin.app/Contents; mkdir -p $app/MacOS; cp hemo $app/MacOS/hemo
printf '<?xml version="1.0"?><plist version="1.0"><dict><key>CFBundleIdentifier</key><string>io.hemoglobin.hemo</string><key>CFBundleName</key><string>Hemoglobin</string><key>CFBundleExecutable</key><string>hemo</string><key>CFBundlePackageType</key><string>APPL</string><key>NSHighResolutionCapable</key><true/></dict></plist>' > $app/Info.plist
open out/Hemoglobin.app; sleep 5; shot app; ps -axo pid,ppid,command | grep '[h]emo'
events 'get name of every process whose background only is false'; osascript -e 'tell application id "io.hemoglobin.hemo" to quit'; sleep 2; echo "so many are left: $(pgrep hemo | wc -l)"
rm -r out/Hemoglobin.app
cat out/hemo.txt
