#!/bin/bash
. .github/mac-tools.sh
OLD=${OLD:-0.6.3}; A=~/Applications/Hemoglobin.app; profile="$HOME/Library/Application Support/hemo/default"; P=.github/probe
swiftc -o /tmp/things .github/mac-things.swift 2>&1 | grep error
cp $P/keep.html $P/login.html site/; echo 'onfetch = () => {}' > site/worker.js; K='http://127.0.0.1:8765/keep.html'
go() { hands key 37 cmd wait 300 type "$1" key 36 wait ${2:-1500}; }
tabs() { echo "$1:"; for i in 18 19 20 21 23; do hands key $i cmd wait 1200; echo "  $(title "tab $i")"; done; }
signs() { go http://127.0.0.1:8765/login.html 2000; title "$1, the page to sign in"; hands click $(at $2 $3) wait 1500; shot "$1-offered"; hands key 125 wait 400 key 36 wait 1200; title "$1, after Down and Enter"; }
rm -rf "$HOME/Library/Application Support/hemo" ~/Library/Caches/hemo; mkdir -p "$profile" ~/Applications
printf '%s\n' '[Favourites]' "$K?8 Favourite" '[Pinned]' "$K?9 Pinned one" '[Bookmarks]' "$K?7 A bookmark" > "$profile/bookmarks"
curl -fsSL -o /tmp/old.zip https://github.com/G-man3207/Hemoglobin/releases/download/v$OLD/Hemoglobin-macos-arm64.zip && rm -rf $A && ditto -xk /tmp/old.zip ~/Applications && $A/Contents/MacOS/hemo --version
security delete-generic-password -s 'Hemoglobin: the key for saved passwords' > /dev/null 2>&1; head -c 32 /dev/urandom > /tmp/key; $A/Contents/MacOS/hemo --keep-key < /tmp/key; echo "the old one has the key: $?"
open $A; sleep 5; go "$K?1"; for i in 2 3 4; do hands key 17 cmd wait 500; go "$K?$i"; done
hands key 17 cmd wait 500; go http://127.0.0.1:8765/login.html 2000; hands click $(at 100 156) wait 300 type ada key 48 type secret99 key 36 wait 2500; title 'signed in'; shot 'old-asks'; /tmp/things press AXButton Save | tail -1; sleep 1.5; hands key 13 cmd wait 800
hands key 1 cmd shift wait 1500 key 19 cmd wait 800 move 600 500 wheel 0 -400 wheel 0 -400 wheel 0 -400 wait 800; tabs "with $OLD"; hands key 20 cmd wait 1000; title 'in front'; shot 'old'
hands key 12 cmd wait 3500; ls -la "$profile" | awk '{ print $5, $9, $10 }' | tr '\n' ';'; echo; mv $A /tmp/old.app; ditto -xk /tmp/trial.zip ~/Applications; $A/Contents/MacOS/hemo --version; $A/Contents/MacOS/hemo --keep-key < /tmp/key; echo "the new one has the key: $?"
open $A; sleep 6; shot 'keep-new-start'; hands click $(at 420 317) wait 4000; title 'in front'; shot 'keep-tabs-back'; tabs 'with the trial'; shot 'keep-after-tabs'; cat "$profile/bookmarks"
echo "History has: $(events "tell $US to get name of every menu item of menu 1 of menu bar item \"History\" of menu bar 1" | cut -c1-500)"
echo "Bookmarks has: $(events "tell $US to get name of every menu item of menu 1 of menu bar item \"Bookmarks\" of menu bar 1" | cut -c1-300)"
hands key 17 cmd wait 600; signs 'with the trial' 400 76; hands key 13 cmd wait 600
echo '--- Clear history and data'
events "click menu item \"Clear History and Data…\" of menu 1 of menu bar item \"History\" of menu bar 1 of $US" | head -c 80; echo; sleep 1.5; /tmp/things press AXRadioButton Everything | tail -1; shot 'clear-sheet'
/tmp/things tree 40 | grep "AXButton (button) Clear at" | tail -1 | sed 's/.* at \([0-9]*\),\([0-9]*\) \([0-9]*\)x\([0-9]*\)$/\1 \2 \3 \4/' > /tmp/clear.txt; read -r x y w h < /tmp/clear.txt; hands click $((x + w / 2)) $((y + h / 2)) wait 3500; shot 'cleared'
echo "History has: $(events "tell $US to get name of every menu item of menu 1 of menu bar item \"History\" of menu bar 1" | cut -c1-300)"
hands key 17 cmd wait 600; go "$K?5"; title 'a page after it'; go "$K?6"; title 'and the next one, which finds what that one left'; shot 'after-clearing'
hands key 12 cmd wait 3000; echo "so many are left: $(pgrep hemo | wc -l)"; echo 'what the files still say of the time before:'; grep -rlE 'keep\.html\?[1-4]|seen[1-4]' "$HOME/Library/Application Support/hemo" ~/Library/Caches/hemo 2>/dev/null | sed "s#$HOME/Library/##"; ls ~/Library/Logs/DiagnosticReports 2>/dev/null | grep -i hemo
rm -rf $A /tmp/old.app "$HOME/Library/Application Support/hemo" ~/Library/Caches/hemo; security delete-generic-password -s 'Hemoglobin: the key for saved passwords' > /dev/null 2>&1; true
