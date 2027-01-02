#!/bin/bash
. .github/mac-tools.sh; set +u
P=.github/probe; swiftc -o /tmp/things .github/mac-things.swift 2>&1 | grep error; swiftc -o /tmp/walk $P/walk.swift 2>&1 | grep error; cp $P/book.html $P/live.html site/
go() { hands key 37 cmd wait 300 type "$1" key 36 wait ${2:-1800}; }
limit() { perl -e 'alarm shift; exec @ARGV' "$@"; }
note() { printf '=== %s\n' "$1" >> /tmp/hemo-asks.txt; }
make_app; rm -rf "$HOME/Library/Application Support/hemo"; rm -f /tmp/hemo-asks.txt; open out/Hemoglobin.app; sleep 5; events "set position of window 1 of $US to {25, 40}"; events "set size of window 1 of $US to {973, 653}"; sleep 1; go http://127.0.0.1:8765/book.html
echo '--- What is in the window: on top, with the side away, with the mouse over a link'; /tmp/walk children; hands key 1 cmd shift wait 1200 key 1 cmd shift wait 1500; /tmp/walk children; shot 'away'; hands key 1 cmd shift wait 1500 key 1 cmd shift wait 500; hands key 1 cmd shift wait 800; /tmp/walk children
echo '--- Where the time goes while somebody walks through a long page'; go https://en.wikipedia.org/wiki/Tea 8000; rm -f /tmp/hemo-asks.txt; /tmp/things tree 60 > /tmp/tree.txt & walk=$!; sleep 6
for p in $(pgrep hemo); do ps -p $p -o pid=,%cpu=,command= | cut -c1-120; sudo -n sample $p 4 -file out/sample-$p.txt > /dev/null 2>&1; done; wait $walk; tail -1 /tmp/tree.txt; go http://127.0.0.1:8765/book.html
defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys -dict-add 164 '{ enabled = 0; }'; defaults write com.apple.HIToolbox AppleDictationAutoEnable -int 0
defaults write com.apple.VoiceOver4/default SCREnableAppleScript -bool YES
for d in com.apple.VoiceOverTraining com.apple.VoiceOver4/default; do defaults write $d doNotShowSplashScreen -bool true; done
sudo -n bash -c 'mkdir -p /private/var/db/Accessibility; printf a > /private/var/db/Accessibility/.VoiceOverAppleScriptEnabled'
vo() { limit 10 osascript -e "tell application \"VoiceOver\" to $1" 2>&1; }
/System/Library/CoreServices/VoiceOver.app/Contents/MacOS/VoiceOverStarter > /dev/null 2>&1 || osascript -e 'tell application "VoiceOver" to activate' &
(for i in $(seq 200); do events 'tell process "UserNotificationCenter" to click button "Allow" of window 1' > /dev/null; sleep 2.5; done) & yes=$!
sleep 8; vo 'get content of last phrase'; sleep 6; vo 'get content of last phrase'
last() { vo 'get content of last phrase'; }
said() {
  local code=${1%% *} held=
  for m in ${1#"$code"}; do case $m in ctrl) held+=', control down';; alt) held+=', option down';; cmd) held+=', command down';; shift) held+=', shift down';; esac; done
  for ((i = 0; i < ${2:-1}; i++)); do note "$1 $i"; events "key code $code using {${held:2}}"; sleep ${3:-1.2}; echo "  $(last)"; done
}
through() {
  echo "  first: $(last)"; echo ' headings'; said '4 ctrl alt cmd' ${1:-9} 1.5; echo ' back'; said '4 ctrl alt cmd shift' 3 1.5; echo ' into the text'; said '124 ctrl alt' ${2:-30} 1; echo ' links'; said '37 ctrl alt cmd' 5 1.2
  echo ' read aloud'; note 'aloud'; events 'key code 0 using {control down, option down}'; for i in 1 2 3 4 5 6; do sleep 2; echo "    $(last | cut -c1-160)"; done; hands key 59 wait 500
}
events "set frontmost of $US to true"; sleep 1
echo '--- ours'; note 'the page'; go https://en.wikipedia.org/wiki/Tea 8000; hands click $(at 285 560) wait 1200; through; shot 'ours'
echo ' from the first thing of the window into the page, with the tabs at the side'; go http://127.0.0.1:8765/book.html; said '115 ctrl alt' 1; said '124 ctrl alt' 16 0.9; shot 'across-side'; hands key 1 cmd shift wait 1200 key 1 cmd shift wait 500; events "click menu item \"Tabs at the Side\" of menu 1 of menu bar item \"View\" of menu bar 1 of $US" | head -c 60; sleep 1.5; echo ' and with the tabs on top'; said '115 ctrl alt' 1; said '124 ctrl alt' 16 0.9; shot 'across-top'
echo '--- Chrome'; open -na 'Google Chrome' --args --no-first-run --no-default-browser-check --disable-search-engine-choice-screen --window-position=25,40 --window-size=973,653 https://en.wikipedia.org/wiki/Tea; sleep 12; allow; events 'set frontmost of process "Google Chrome" to true'; sleep 1; hands click 32 600 wait 1500; through; shot 'chrome'; osascript -e 'quit app "Google Chrome"'; sleep 2
events "set frontmost of $US to true"; sleep 1; kill $yes; vo quit; sleep 2; hands key 12 cmd wait 2500; ls ~/Library/Logs/DiagnosticReports 2>/dev/null | grep -i hemo; rm -rf out/Hemoglobin.app; true
