#!/bin/bash
. .github/mac-tools.sh
P=.github/probe
swiftc -o /tmp/things .github/mac-things.swift 2>&1 | grep error; swiftc -o /tmp/press-in $P/press-in.swift 2>&1 | grep error
go() { hands key 37 cmd wait 300 type "$1" key 36 wait 1200; }
press() { /tmp/things press AXButton "$1" | tail -1; sleep ${2:-1}; }
defaults write com.apple.lookup.shared LookupSuggestionsDisabled -bool true
make_app
echo '<!doctype html><title>Words</title><body style="margin: 20px; font: 20px/30px system-ui"><p id=p>Some wonderful text about tea</p><p>Another <a href="/second.html">elephant</a> here</p>' > site/words.html
open --stderr $PWD/out/desk-said.txt out/Hemoglobin.app; sleep 5; go http://127.0.0.1:8765/words.html; sleep 1
hands move $(at 110 116) wait 300 key 2 cmd ctrl wait 3500; shot 'word-first'; hands key 53 wait 600
hands move $(at 112 117) wait 300 key 2 cmd ctrl wait 3500; shot 'word-second'; hands key 53 wait 600
/tmp/things at $(at 110 116) | tail -3; hands key 2 cmd ctrl wait 3500; shot 'word-known'; hands key 53 wait 600
hands right $(at 110 116) wait 800; /tmp/things press AXMenuItem 'Look up' | tail -1; sleep 2.5; shot 'word-from-the-menu'; hands key 53 wait 400 key 53 wait 400
hands click $(at 60 116) 2 wait 500; title 'a word is selected'; echo "Services: $(events "tell $US to get name of every menu item of menu 1 of menu item \"Services\" of menu 1 of menu bar item \"Hemoglobin\" of menu bar 1" | head -c 300)"
sleep 3; echo "Services once more: $(events "tell $US to get name of every menu item of menu 1 of menu item \"Services\" of menu 1 of menu bar item \"Hemoglobin\" of menu bar 1" | head -c 300)"
echo '<!doctype html><title>Chosen</title><body style="margin: 20px; font: 20px/30px system-ui"><p id=p>Some wonderful text about tea</p><script>onload = () => getSelection().selectAllChildren(p)</script>' > site/chosen.html; go http://127.0.0.1:8765/chosen.html; sleep 2
echo "Services for what a script selected: $(events "tell $US to get name of every menu item of menu 1 of menu item \"Services\" of menu 1 of menu bar item \"Hemoglobin\" of menu bar 1" | head -c 300)"
echo '--- The button to pause'
python3 -c '
import math, struct, wave
with wave.open("site/song.wav", "wb") as w:
    w.setparams((1, 2, 22050, 0, "NONE", "")); w.writeframes(b"".join(struct.pack("<h", int(2000 * math.sin(i / 8))) for i in range(22050 * 100)))'
echo '<!doctype html><title>Song</title><button onclick="a.play()">Play</button><audio id=a src=song.wav></audio><script>setInterval(() => document.title = `${a.paused ? "stands" : "plays"} at ${a.currentTime.toFixed(1)}`, 200)</script>' > site/song.html
go http://127.0.0.1:8765/song.html; press Play 2; title 'it plays'; /tmp/press-in ControlCenter 'now playing' nowplaying | grep -q ': 0' || hands click 778 14; sleep 1.5
/tmp/press-in ControlCenter pause.fill; sleep 1; title 'after the button to pause'; sleep 1; title 'a second later'; /tmp/press-in ControlCenter play.fill; sleep 1; title 'after the button to play'; hands key 53 wait 300; hands key 13 cmd wait 500
echo '--- Clicks on tabs'
hands key 17 cmd wait 500; go http://127.0.0.1:8765/second.html; hands key 17 cmd wait 500; echo '<!doctype html><title>Cookie</title><h1>Cookie</h1>' > site/cookie.html; go http://127.0.0.1:8765/cookie.html; place
clicks() { local good=0; for i in $(seq 10); do hands click $1 $3 wait 250; a=$(title x | sed 's/x: //'); hands click $2 $3 wait 250; b=$(title x | sed 's/x: //'); [ "$a" != "$b" ] && good=$((good + 1)); done; echo "$4: $good of 10 went there and back, now $a and $b"; }
shot 'before-clicks'; clicks $(at 130 18 | cut -d' ' -f1) $(at 400 18 | cut -d' ' -f1) $(at 130 18 | cut -d' ' -f2) 'in a window'; place
hands key 3 cmd ctrl wait 2500 move 500 400 wait 800; clicks 80 280 18 'on a whole screen'; shot 'after-clicks'; hands key 3 cmd ctrl wait 2500; place; shot 'after-clicks-window'
hands key 12 cmd wait 2500; echo "so many are left: $(pgrep hemo | wc -l)"; ls ~/Library/Logs/DiagnosticReports 2>/dev/null | grep -i hemo; grep -v '^$' out/desk-said.txt | head -150
rm -r out/Hemoglobin.app
