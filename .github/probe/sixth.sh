#!/bin/bash
. .github/mac-tools.sh; set +u
P=.github/probe; swiftc -o /tmp/wins $P/wins.swift 2>&1 | grep error; cp $P/in.html site/; make_app; A=$PWD/out/Hemoglobin.app; rm -rf "$HOME/Library/Application Support/hemo"
go() { hands key 37 cmd wait 300 type "$1" key 36 wait ${2:-1500}; }
now() { sleep 0.5; events "get name of window 1 of $US" | sed 's/ — Hemoglobin//'; }
front() { events "set frontmost of $US to true" > /dev/null; sleep 0.8; }
full() { events "get value of attribute \"AXFullScreen\" of window 1 of $US"; }
defaults write -g AppleShowScrollBars -string WhenScrolling
open $A; sleep 5; events "set position of window 1 of $US to {25, 40}"; events "set size of window 1 of $US to {760, 640}"; sleep 1; go http://127.0.0.1:8765/in.html
echo '--- The Globe key'; hands click $(at 100 422) wait 300; echo "  the whole screen before: $(full)"; osascript -l JavaScript $P/globe.js 3; sleep 2.5; echo "  Globe+F: $(full), the page has $(now | cut -c1-40)"; [ "$(full)" = true ] && { osascript -l JavaScript $P/globe.js 3; sleep 2.5; echo "  and once more: $(full)"; }
front; hands click $(at 100 422) wait 300; osascript -l JavaScript $P/globe.js 14; sleep 2.5; /tmp/wins | cut -c1-200; shot 'globe-e'; hands key 53 wait 400; echo "  Globe+E: the page has $(now | cut -c1-40)"
echo "  View: $(events "tell $US to get name of every menu item of menu 1 of menu bar item \"View\" of menu bar 1" | sed 's/missing value/-/g' | cut -c1-300)"
echo '--- Scrollbars that rest'; front; go http://127.0.0.1:8765/in.html; hands move $(at 600 400) wait 1500; read -r x y w h <<< "$(place)"; r="-R$((x + w - 60)),$((y + 80)),60,300"
screencapture -C -x $r out/bars-rest.png; hands fingers 0 -40 6; screencapture -C -x $r out/bars-scrolling.png; hands off wait 300; screencapture -C -x $r out/bars-soon.png; sleep 1.5; screencapture -C -x $r out/bars-after.png
cat > /tmp/says.swift <<'W'
import Cocoa
DistributedNotificationCenter.default().postNotificationName(Notification.Name("AppleShowScrollBarsSettingChanged"), object: nil, userInfo: nil, deliverImmediately: true); RunLoop.main.run(until: Date() + 0.3)
W
swiftc -o /tmp/says /tmp/says.swift 2>&1 | grep error:; says_so() { /tmp/says; sleep 1; }
defaults write -g AppleShowScrollBars -string Always; says_so; screencapture -C -x $r out/bars-at-once.png; events 'set frontmost of process "Finder" to true' > /dev/null; sleep 1; front; screencapture -C -x $r out/bars-always.png; defaults delete -g AppleShowScrollBars; says_so; screencapture -C -x $r out/bars-automatic.png
echo '--- The Zoom lens follows the caret'; swiftc -o /tmp/lens $P/lens.swift 2>&1 | grep error:; /tmp/lens
for d in 'closeViewHotkeysEnabled -bool true' 'closeViewZoomFactor -float 3' 'closeViewNearPoint -float 3' 'closeViewFarPoint -float 0' 'closeViewZoomFocusFollowModeKey -int 1' 'closeViewZoomFocusMovementKey -int 1' 'closeViewZoomIndividualDisplaysKey -int 0' 'closeViewZoomMode -int 0' 'closeViewPanningMode -int 1'; do defaults write com.apple.universalaccess $d 2>&1 | head -1; done; killall universalaccessd 2>/dev/null; sleep 2
go http://127.0.0.1:8765/in.html; hands click $(at 100 422) wait 400 move $(at 700 100) wait 300; for i in 1 2 3 4 5; do /tmp/lens | grep -q 'is on' && break; hands key 28 cmd alt wait 2500; done; echo '  the caret is at the left, the mouse is not:'; /tmp/lens
hands type 'hello' wait 1200; echo "  after typing in ours, $(now | cut -c1-60):"; /tmp/lens; hands key 48 shift key 48 shift wait 300 type 'up here' wait 1200; echo "  after typing two fields further up, $(now | cut -c1-60):"; /tmp/lens
open -a TextEdit; sleep 2; hands key 45 cmd wait 1500; events 'tell process "TextEdit" to set position of window 1 to {500, 400}' > /dev/null; hands move 100 100 wait 800; echo '  TextEdit, the mouse elsewhere:'; /tmp/lens; hands type 'hello' wait 1200; echo '  after typing there:'; /tmp/lens; pkill -x TextEdit; hands key 28 cmd alt wait 1000; /tmp/lens; front
hands key 12 cmd wait 2500; ls ~/Library/Logs/DiagnosticReports 2>/dev/null | grep -i hemo; rm -rf out/Hemoglobin.app; true
