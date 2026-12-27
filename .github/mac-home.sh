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

echo '--- The end'
hands key 12 cmd wait 2500; echo "so many are left: $(pgrep hemo | wc -l)"
rm -r out/Hemoglobin.app
