#!/bin/bash
. .github/mac-tools.sh; set +u
P=.github/probe; for x in spot listen wins; do swiftc -o /tmp/$x $P/$x.swift 2>&1 | grep error; done; swiftc -o /tmp/things .github/mac-things.swift 2>&1 | grep error
cp $P/in.html $P/compare.html site/; printf 'some text in a file' > site/second.txt; make_app; A=$PWD/out/Hemoglobin.app; rm -rf "$HOME/Library/Application Support/hemo"
echo '<!doctype html><title>From</title><a href="/second.html" style="font: 60px system-ui; display: block; padding: 40px">A large link</a>' > site/from.html
go() { hands key 37 cmd wait 300 type "$1" key 36 wait ${2:-1500}; }
now() { sleep 0.5; events "get name of window 1 of $US" | sed 's/ — Hemoglobin//'; }
says() { local s; s=$(now); if grep -qE -- "$2" <<< "$s"; then echo "  ok    $1"; else echo "  WRONG $1: “${s}”, without $2"; fi; }
front() { events "set frontmost of $US to true" > /dev/null; sleep 0.8; }
who() { local w; w=$(ioreg -l -w 0 | grep -o 'kCGSSessionSecureInputPID"=[0-9]*' | head -1 | cut -d= -f2); [ -n "$w" ] && ps -p $w -o command= || echo nobody; }
drag() { hands move $1 $2 wait 250 down $1 $2 wait 350 drag $(($1 + 4)) $(($2 + 4)) wait 60 drag $((($1 + $3) / 2)) $((($2 + $4) / 2)) wait 120 drag $(($3 - 6)) $4 wait 150 drag $3 $4 wait 500 up $3 $4 wait 1000; }
tabs() { events "tell $US to get name of every menu item of menu 1 of menu bar item \"Window\" of menu bar 1" | tr ',' '\n' | sed -n '/New Window/,/Bring All/p' | grep -c 'Second\|^ In\|Hemoglobin\|New tab'; }
open $A; sleep 5; events "set position of window 1 of $US to {25, 40}"; events "set size of window 1 of $US to {760, 640}"; sleep 1; go http://127.0.0.1:8765/in.html; says 'the page' '^In: y0'
echo '--- Three fingers sideways'
swiftc -o /tmp/swipes $P/swipes.swift 2>&1 | grep error; /tmp/swipes > /tmp/swipes.txt 2>&1 & s=$!; sleep 2; hands move 400 400 wait 300; osascript -l JavaScript $P/swipe.js left; osascript -l JavaScript $P/swipe.js right; kill $s; echo "  what a program hears of them:"; cat /tmp/swipes.txt; front
go http://127.0.0.1:8765/second.html; hands move $(at 500 400) wait 200; osascript -l JavaScript $P/swipe.js left; says 'to the left goes back' '^In'; osascript -l JavaScript $P/swipe.js right; says 'to the right goes forward' '^Second'; osascript -l JavaScript $P/swipe.js left; says 'and back again' '^In'
echo '--- Option and a click on a link'
rm -f ~/Downloads/second*; go http://127.0.0.1:8765/in.html; hands press $(at 45 482) alt wait 2500; ls ~/Downloads; says 'the page stays' '^In'; shot 'option-click'; hands press $(at 45 482) wait 1500; says 'and without Option it goes there' '^Second'
echo '--- Files that hold an address'
printf '<?xml version="1.0" encoding="UTF-8"?><plist version="1.0"><dict><key>URL</key><string>http://127.0.0.1:8765/second.html?of=webloc&amp;more</string></dict></plist>' > ~/Desktop/place.webloc
printf '[InternetShortcut]\r\nURL=http://127.0.0.1:8765/second.html?of=url\r\n' > ~/Desktop/other.url; plutil -convert binary1 -o ~/Desktop/tight.webloc ~/Desktop/place.webloc; printf 'a file from the desktop' > ~/Desktop/note.txt; sleep 3
for f in place.webloc tight.webloc other.url; do
  read -r x y w h <<< "$(/tmp/spot Finder ${f%.*} AXImage)"; [ "$x" = 0 ] && { echo "  Finder does not say where $f is"; shot 'desktop'; continue; }
  go http://127.0.0.1:8765/in.html; b=$(tabs); drag $x $y $(at 500 18); echo "  $f on the tabs: $(now | cut -c1-60), $b tabs and then $(tabs)"; front; hands key 13 cmd wait 500
done
hands key 31 cmd wait 2500; shot 'open-dialog'; hands key 5 cmd shift wait 900 type "$HOME/Desktop/place.webloc" wait 500 key 36 wait 900 key 36 wait 2500; says 'Command+O with a link file' '^Second'
read -r x y w h <<< "$(/tmp/spot Finder note AXImage)"; if [ "$x" != 0 ]; then front; go http://127.0.0.1:8765/in.html; drag $x $y $(at 90 262); says 'a file on a field for files' 'file note.txt:23'; front; fi
echo '--- What can do nothing is grey'
hands key 17 cmd wait 900; for m in File Edit View History; do echo "  $m on an empty tab: $(events "tell $US to get name of every menu item of menu 1 of menu bar item \"$m\" of menu bar 1 whose enabled is false" | sed 's/missing value, //g' | cut -c1-300)"; done; hands click $(at 60 -30) wait 100; hands key 53; shot 'grey'; hands key 13 cmd wait 500; go http://127.0.0.1:8765/in.html
for m in File Edit View History; do echo "  $m on a page: $(events "tell $US to get name of every menu item of menu 1 of menu bar item \"$m\" of menu bar 1 whose enabled is false" | sed 's/missing value, //g' | cut -c1-300)"; done
echo '--- The keyboard while a password is typed'
hands click $(at 100 382) wait 600; echo "  in the field: $(who)"; events 'set frontmost of process "Finder" to true' > /dev/null; sleep 1; echo "  Finder is in front ($(events 'get name of first process whose frontmost is true')): $(who)"; front; sleep 0.5; echo "  back in the field: $(who)"; hands click $(at 100 422) wait 500; echo "  in the next field: $(who)"
echo '--- An emoji with the mouse'
hands click $(at 100 422) wait 300 key 49 ctrl cmd wait 3500; shot 'emoji'; read -r x y <<< "$(/tmp/wins | grep -o 'Emoji & Symbols/@20 [0-9]*,[0-9]* [0-9]*x4[0-9]*' | head -1 | sed 's/.*@20 \([0-9]*\),\([0-9]*\) .*/\1 \2/')"; echo "  the palette is at $x $y"; [ -n "$x" ] && { hands click $((x + 32)) $((y + 68)) wait 1200; now | cut -c1-60; }; shot 'emoji-clicked'; hands key 53 wait 300; front
echo '--- A link out of Chrome'
events "set position of window 1 of $US to {25, 40}" > /dev/null; events "set size of window 1 of $US to {520, 560}" > /dev/null; sleep 1; go http://127.0.0.1:8765/in.html; b=$(tabs); open -na 'Google Chrome' --args --no-first-run --no-default-browser-check --disable-search-engine-choice-screen --window-position=560,300 --window-size=460,400 http://127.0.0.1:8765/from.html; sleep 9; events 'set position of window 1 of process "Google Chrome" to {560, 300}' > /dev/null; sleep 1; shot 'chrome'
drag 700 470 $(at 400 18); echo "  on the tabs: $(now | cut -c1-60), $b tabs and then $(tabs)"; shot 'chrome-link'; drag 700 470 $(at 400 440); echo "  on the page: $(now | cut -c1-60), now $(tabs)"; front; go http://127.0.0.1:8765/in.html; events 'set frontmost of process "Google Chrome" to true' > /dev/null; sleep 1; drag 700 470 $(at 150 320); echo "  on a text: $(now | cut -c1-120)"
echo '--- A link out of ours'
front; go http://127.0.0.1:8765/from.html; events 'set position of window 1 of process "Google Chrome" to {560, 300}' > /dev/null; drag $(at 200 170) 800 318; sleep 2; echo "  on the tabs of Chrome: $(events 'get name of every window of process "Google Chrome"')"; shot 'into-chrome'; osascript -e 'quit app "Google Chrome"'
rm -f ~/Desktop/*.webloc; front; drag $(at 200 170) 800 600; sleep 2; ls ~/Desktop; shot 'onto-desktop'
echo '--- Beside Safari'
front; go http://127.0.0.1:8765/compare.html; shot 'compare-ours'; open -a Safari http://127.0.0.1:8765/compare.html; sleep 25; events 'tell process "Safari" to set position of window 1 to {25, 40}' > /dev/null; events 'tell process "Safari" to set size of window 1 to {760, 640}' > /dev/null; sleep 5; shot 'compare-safari'; pkill -x Safari; sleep 1; front
ls ~/Library/Logs/DiagnosticReports 2>/dev/null | grep -i hemo; hands key 12 cmd wait 2500; echo "so many are left: $(pgrep hemo | wc -l)"; rm -rf out/Hemoglobin.app ~/Desktop/note.txt ~/Desktop/*.webloc ~/Desktop/*.url; true
