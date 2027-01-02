#!/bin/bash
. .github/mac-tools.sh; set +u
P=.github/probe; swiftc -o /tmp/promise $P/promise.swift 2>&1 | grep error; cp $P/in.html site/; make_app; A=$PWD/out/Hemoglobin.app; rm -rf "$HOME/Library/Application Support/hemo"
go() { hands key 37 cmd wait 300 type "$1" key 36 wait ${2:-1500}; }
now() { sleep 0.5; events "get name of window 1 of $US" | sed 's/ — Hemoglobin//'; }
drag() { hands move $1 $2 wait 250 down $1 $2 wait 350 drag $(($1 + 4)) $(($2 + 4)) wait 60 drag $((($1 + $3) / 2)) $((($2 + $4) / 2)) wait 120 drag $(($3 - 6)) $4 wait 150 drag $3 $4 wait 500 up $3 $4 wait 2500; }
defaults write com.apple.screencapture show-thumbnail -bool true; killall SystemUIServer 2>/dev/null
/tmp/promise > /tmp/promise.txt 2>&1 & album=$!; sleep 2; px=900; py=$((768 - 90 - 55)); shot 'album'
open $A; sleep 5; events "set position of window 1 of $US to {25, 40}"; events "set size of window 1 of $US to {760, 640}"; sleep 1; go http://127.0.0.1:8765/in.html
echo '--- Ours'; for spot in '150 210' '90 262' '600 500' '500 18'; do drag $px $py $(at $spot); echo "  to $spot: $(now | cut -c1-160)"; done; cat /tmp/promise.txt; : > /tmp/promise.txt; shot 'ours'
events "set frontmost of $US to true" > /dev/null; go http://127.0.0.1:8765/in.html
echo '  the picture of a screenshot:'; hands key 20 cmd shift wait 1500; shot 'thumbnail'; drag 955 650 $(at 150 210); now | cut -c1-200; shot 'thumbnail-dropped'; ls -t ~/Desktop | head -3; sleep 6
hands key 12 cmd wait 2500
echo '--- Chrome'; open -na 'Google Chrome' --args --no-first-run --no-default-browser-check --disable-search-engine-choice-screen --window-position=25,40 --window-size=760,640 http://127.0.0.1:8765/in.html; sleep 9; allow > /dev/null; shot 'chrome'
C='(first process whose name is "Google Chrome" and background only is false)'; top=$(osascript -e 'tell application "Google Chrome" to execute front window'"'"'s active tab javascript "window.outerHeight - window.innerHeight"' 2>/dev/null || echo 88); top=${top%.*}; [ -n "$top" ] || top=88; echo "  its bar is $top high"
for spot in "150 $((top + 105))" "90 $((top + 182))" "600 $((top + 400))"; do set -- $spot; drag $px $py $((25 + $1)) $((40 + $2)); echo "  to $spot: $(events "get name of window 1 of $C" | cut -c1-160)"; done; cat /tmp/promise.txt; shot 'chrome-dropped'
events "set frontmost of $C to true" > /dev/null; sleep 1; hands key 20 cmd shift wait 1500; drag 955 650 175 $((40 + top + 105)); echo "  the picture of a screenshot: $(events "get name of window 1 of $C" | cut -c1-200)"; shot 'chrome-thumbnail'
osascript -e 'quit app "Google Chrome"'; kill $album; ls ~/Library/Logs/DiagnosticReports 2>/dev/null | grep -i hemo; rm -rf out/Hemoglobin.app; true
