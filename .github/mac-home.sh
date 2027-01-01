#!/bin/bash
# What people who know Macs expect of an app besides its windows, tried with the hemo in this folder. Pictures of the screen go to out/.
. .github/mac-tools.sh
count() { echo "$1: $(events "count windows of $US") windows, $(events "get name of every window of $US")"; }
# What a menu of the menu bar offers right now, and what is grey there.
offers() { events "tell $US to get {name, enabled} of every menu item of menu 1 of menu bar item \"$1\" of menu bar 1"; }
costs() { top -l 2 -s 4 -stats pid,ppid,cpu,mem,command | grep hemo | tail -n $(($(pgrep hemo | wc -l))); }
pick() { events "click menu item \"$2\" of menu \"$1\" of menu bar item \"$1\" of menu bar 1 of $US" > /dev/null; }
dock() { events "tell process \"Dock\" to click UI element \"Hemoglobin\" of list 1" > /dev/null; }
make_app; open out/Hemoglobin.app; sleep 5; count 'at first'

echo '--- The app stays without a window'
hands type 'http://127.0.0.1:8765/' key 36 wait 1500 key 17 cmd wait 500 type 'http://127.0.0.1:8765/second.html' key 36 wait 1500; title 'two tabs'
from=$(place); hands click $(at 20 18) wait 1500; count 'after its red button'; shot nothing
for menu in Hemoglobin File Edit View History Window; do echo "$menu: $(offers $menu)"; done
costs; ps -axo pid,ppid,command | grep '[h]emo'
hands key 45 cmd wait 2500; count 'after Command+N'; shot again; echo "it was at $from and is at $(place)"
hands key 13 cmd wait 1200; count 'after Command+W'; dock; sleep 2.5; count 'after a click in the Dock'
hands key 13 cmd wait 1200; open -b io.hemoglobin.hemo http://127.0.0.1:8765/second.html; sleep 3; count 'after a link from elsewhere'
hands key 13 cmd wait 1200 key 37 cmd wait 2500 type 'example' wait 500; count 'after Command+L'; shot place; hands key 53 key 53
hands key 13 cmd wait 1200; pick History 'Show All History'; sleep 3; count 'after the history'; shot history; hands key 53
hands key 13 cmd wait 1200 key 17 cmd shift wait 3000; title 'the last tab again'; hands key 13 cmd wait 1200
pick File 'Open File…'; sleep 4; shot panel; hands key 53 wait 800 key 13 cmd wait 1200
out/Hemoglobin.app/Contents/MacOS/hemo http://127.0.0.1:8765/second.html; sleep 3; count 'after hemo at a terminal'
hands click $(at 20 18) wait 1500 key 12 cmd wait 2500; echo "so many are left after Command+Q without a window: $(pgrep hemo | wc -l)"
open out/Hemoglobin.app; sleep 5; count 'and once more'; shot 'last-time'

echo '--- Private windows are one app with the others'
echo '<!doctype html><script>document.title = document.cookie || "no cookie"; document.cookie = "seen=1"</script>' > site/cookie.html
apps() { echo "in the Dock: $(events 'get name of every process whose background only is false')"; }
go() { hands key 37 cmd wait 300 type "$1" key 36 wait 1200; }
go http://127.0.0.1:8765/cookie.html; hands key 15 cmd wait 800; title 'the cookie of a page'
hands key 45 cmd shift wait 3500; count 'after Shift+Command+N'; shot private; apps; ps -axo pid,ppid,command | grep '[h]emo'
go http://127.0.0.1:8765/cookie.html; title 'the same page in private'; for menu in File Window; do echo "$menu: $(offers $menu)"; done
hands key 50 cmd wait 600; title 'the other window'; hands key 50 cmd wait 600; title 'and back'
hands key 45 cmd wait 2500; count 'after Command+N in a private window'; shot three; hands key 13 cmd wait 1200
open -b io.hemoglobin.hemo http://127.0.0.1:8765/second.html; sleep 2; count 'after a link from elsewhere'
open -a TextEdit; sleep 2; open -g -b io.hemoglobin.hemo http://127.0.0.1:8765/second.html; sleep 2; echo "after a link that wants to stay in the background $(events 'get name of first process whose frontmost is true') is in front"; pkill -x TextEdit; events "set frontmost of $US to true"; sleep 1
hands key 45 cmd shift wait 3500; count 'with one more private window'; pkill -9 -n -f -- --guest; sleep 1; count 'after that crashed'
out/Hemoglobin.app/Contents/MacOS/hemo --private http://127.0.0.1:8765/cookie.html; sleep 3; count 'after hemo --private'; title 'a third browser'; ps -axo pid,ppid,etime,command | grep '[g]uest'
costs; hands key 12 cmd wait 3000; echo "so many are left after Command+Q: $(pgrep hemo | wc -l)"; ps -axo pid,ppid,command | grep '[h]emo'
out/Hemoglobin.app/Contents/MacOS/hemo --private http://127.0.0.1:8765/cookie.html & sleep 5; count 'hemo --private alone'; apps; shot 'private-alone'; ps -axo pid,ppid,etime,command | grep '[g]uest'
hands key 45 cmd wait 2500; count 'and Command+N'; apps
pkill -9 -f 'running/[0-9]*/hemo --private'; sleep 1; count 'when the browser of the app crashed'; hands key 45 cmd wait 5000; count 'and Command+N'; apps; shot 'after-a-crash'
pkill hemo; sleep 1

echo '--- Out of the window with the mouse'
python3 -c '
import struct, zlib
row = lambda y: b"\0" + b"".join(bytes((40 + x, 200 - y, 90)) for x in range(160))
part = lambda kind, data: struct.pack(">I", len(data)) + kind + data + struct.pack(">I", zlib.crc32(kind + data))
open("site/a cup.png", "wb").write(b"\x89PNG\r\n\x1a\n" + part(b"IHDR", struct.pack(">2I5B", 160, 100, 8, 2, 0, 0, 0)) + part(b"IDAT", zlib.compress(b"".join(row(y) for y in range(100)))) + part(b"IEND", b""))'
echo '<!doctype html><title>Drag</title><body style="margin: 20px; font: 20px/30px system-ui"><a href="/second.html">A link to take</a><p id=p>Some text to take along</p><img src="a%20cup.png"><script>onload = () => getSelection().selectAllChildren(p)</script>' > site/drag.html
out() { hands down $(at $1 $2) drag $(at $(($1 + 60)) $(($2 + 20))) wait 200 drag $3 $4 wait 700; [ -n "${5:-}" ] && shot "$5"; hands drag $(($3 + 5)) $4 wait 300 up $(($3 + 5)) $4 wait 1200; }
rm -rf ~/Desktop/*; open out/Hemoglobin.app; sleep 4; events "set position of window 1 of $US to {20, 60}"; events "set size of window 1 of $US to {560, 480}"; go http://127.0.0.1:8765/drag.html; sleep 1
out 60 116 800 160 'drag-link'; out 60 166 800 300 'drag-text'; out 100 260 800 440 'drag-picture'; ls -la ~/Desktop; cmp ~/Desktop/a\ cup.png 'site/a cup.png' && echo 'the picture is the same file'; xattr ~/Desktop/a\ cup.png
# TextEdit is locked in itself: it may only read a file that somebody gives it, if whoever does so may.
printf '{\\rtf1\\ansi }' > /tmp/taken.rtf; open -a TextEdit /tmp/taken.rtf; sleep 3; for what in 'position of window 1 to {620, 100}' 'size of window 1 to {380, 500}'; do events "tell process \"TextEdit\" to set $what"; done; events "set frontmost of $US to true"; sleep 1
out 60 116 800 300 'drag-into-program'; out 60 166 800 320; out 100 260 800 360; echo "TextEdit has: $(events 'get value of text area 1 of scroll area 1 of window 1 of process "TextEdit"' | tr '\n' '|')"
events "set frontmost of $US to true"; sleep 1; hands key 1 cmd wait 1500 key 38 cmd shift wait 800; shot downloads; out 260 110 800 440; shot 'files-in-program'; pkill -9 TextEdit; sleep 1; out 260 110 800 560 'drag-file'; hands key 53; ls -la ~/Desktop
hands key 17 cmd wait 500; go http://127.0.0.1:8765/second.html; out 180 18 760 300 'drag-tab'; sleep 1.5; count 'after a tab went out'; shot 'tab-out'; place; from=$(at 150 18)
hands down $from drag 300 80 wait 600; shot 'drag-tab-back'; hands drag 305 78 wait 200 up 305 78 wait 2500; count 'after it came back'; shot 'tab-back'
hands key 12 cmd wait 2000; rm -rf ~/Desktop/*

echo '--- What the system does with a text, and the menu of the right button'
# That menu is ours, so its entries are pressed as VoiceOver does.
swiftc -o /tmp/things .github/mac-things.swift 2>&1 | grep error
through() { hands right $(at 60 166) wait 700; [ -n "${3:-}" ] && shot "$3"; echo "$1: $(/tmp/things press AXMenuItem "$1" | tail -1)"; sleep 2; shot "$2"; hands key 53 wait 400 key 53 wait 400; }
open out/Hemoglobin.app; sleep 4; go http://127.0.0.1:8765/drag.html; sleep 1; through 'Look up' look-up text-menu; through Services services; through Share share
# The keys for what three fingers do on a word: https://support.apple.com/102650
hands click $(at 300 400) move $(at 98 166) wait 300 key 2 cmd ctrl wait 2500; shot 'look-up-by-fingers'; hands key 53 wait 400
events "click menu bar item \"File\" of menu bar 1 of $US" > /dev/null & sleep 1; shot 'menu-of-the-system'; hands key 53; wait $!; sleep 0.5
go http://127.0.0.1:8765/; title 'a page'; hands move $(at 300 500) taps wait 900; title 'two fingers tapped twice'; hands taps wait 900; title 'and again'; hands key 12 cmd wait 2500

echo '--- Writing, what plays, files, and the languages of the user'
defaults write -g AppleLanguages -array sv-SE en-SE; echo 'some notes' > site/notes.txt
python3 -c '
import math, struct, wave
with wave.open("site/tone.wav", "wb") as w:
    w.setparams((1, 2, 22050, 0, "NONE", "")); w.writeframes(b"".join(struct.pack("<h", int(3000 * math.sin(i / 8))) for i in range(22050 * 30)))'
cat > site/habits.html <<'PAGE'
<!doctype html><title>Habits</title><style>* { font: 20px/30px system-ui } body > * { position: absolute; left: 20px; margin: 0 }</style>
<p style="top: 20px">Some words about tea</p><textarea id=t lang=en style="top: 60px; width: 400px; height: 60px"></textarea>
<input type=file accept="image/*,.txt" style="top: 150px"><button onclick="a.paused ? a.play() : a.pause()" style="top: 200px">Play</button><audio id=a src=tone.wav loop></audio>
<script>
const heard = [], m = navigator.mediaSession
m.metadata = new MediaMetadata({ title: 'A long tone', artist: 'Ada', album: 'Tones' })
m.setActionHandler('nexttrack', () => heard.push('next'))
setInterval(() => { document.title = `${navigator.languages}: [${t.value}] “${getSelection()}” ${a.paused ? 'still' : 'plays'} ${heard}` }, 200)
</script>
PAGE
open out/Hemoglobin.app; sleep 4; go http://127.0.0.1:8765/habits.html; title 'the languages'
hands click $(at 200 160) type 'teh wrold of tea ' wait 1500; shot misspelled; hands right $(at 84 160) wait 800; shot 'better-words'; /tmp/things press AXMenuItem world | tail -1; title 'the word that was meant'
hands right $(at 98 116) wait 800; title 'the right button on a word'; shot 'word-menu'; hands key 53 wait 300
hands click $(at 60 243) wait 2500 key 5 cmd shift wait 1500 type "$PWD/site/" wait 1000 key 36 wait 2000; shot 'files-of-a-kind'; hands key 53 wait 800 key 53 wait 800; shot 'before-it-plays'
hands click $(at 40 296) wait 1500; title 'it plays'; hands media 16 wait 1000; title 'after the key for that'; hands media 16 wait 1000; title 'and once more'; hands media 17 wait 1000; title 'the next one'
echo "so many of Apple's Music: $(pgrep -x Music | wc -l)"; events 'tell process "ControlCenter" to click (first menu bar item of menu bar 1 whose description contains "Control")' > /dev/null; sleep 1.5; shot 'what-plays'; hands key 53 wait 500
hands key 13 cmd wait 1500 media 16 wait 1500; echo "and once nothing plays: $(pgrep -x Music | wc -l)"; pkill -x Music; hands key 12 cmd wait 2500; defaults write -g AppleLanguages -array en-US

echo '--- The bars of the system on a whole screen'
# The menu bar comes over the window as soon as the mouse is at the upper edge, and our tabs go down with it. Nothing else comes.
# How high our tabs are with it, and without it.
whole() {
  open out/Hemoglobin.app; sleep 4; go http://127.0.0.1:8765/second.html; hands key 17 cmd wait 500; go http://127.0.0.1:8765/cookie.html
  hands key 3 cmd ctrl wait 2500; title "$1: the second tab"; shot "$1"; hands move 500 60 move 500 6 move 500 1 move 500 0 wait 1500; shot "$1-bars"
  hands click 120 $2 wait 700; title 'the first tab, clicked where it is now'; shot "$1-clicked"; hands click 500 $(($2 + 40)) wait 700; shot "$1-address"; hands key 53
  hands move 500 400 wait 1500; shot "$1-after"; hands click 330 $3 wait 700; title 'the second tab, without them'; hands click 120 $3 wait 700; title 'and the first one again'
  hands key 3 cmd ctrl wait 2500; title 'back'; shot "$1-back"; place; hands key 12 cmd wait 2500
}
old=$(( $(sw_vers -productVersion | cut -d. -f1) < 26 ))
whole full $((old ? 42 : 48)) 18
defaults write NSGlobalDomain AppleMenuBarVisibleInFullscreen -bool true; whole always $((old ? 42 : 48)) $((old ? 42 : 48)); defaults delete NSGlobalDomain AppleMenuBarVisibleInFullscreen

echo '--- The end'
open out/Hemoglobin.app; sleep 4
hands key 12 cmd wait 2500; echo "so many are left: $(pgrep hemo | wc -l)"
rm -r out/Hemoglobin.app
