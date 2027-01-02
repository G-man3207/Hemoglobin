#!/bin/bash
. .github/mac-tools.sh; set +u
P=.github/probe; swiftc -o /tmp/things .github/mac-things.swift 2>&1 | grep error; cp $P/book.html $P/live.html $P/values.html site/
go() { hands key 37 cmd wait 300 type "$1" key 36 wait ${2:-1800}; }
limit() { perl -e 'alarm shift; exec @ARGV' "$@"; }
make_app; rm -rf "$HOME/Library/Application Support/hemo"; open out/Hemoglobin.app; sleep 5; events "set position of window 1 of $US to {25, 40}"; events "set size of window 1 of $US to {973, 653}"; sleep 1; go http://127.0.0.1:8765/book.html
defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys -dict-add 164 '{ enabled = 0; }'; defaults write com.apple.HIToolbox AppleDictationAutoEnable -int 0
defaults write com.apple.VoiceOver4/default SCREnableAppleScript -bool YES
for d in com.apple.VoiceOverTraining com.apple.VoiceOver4/default; do defaults write $d doNotShowSplashScreen -bool true; done
sudo -n bash -c 'mkdir -p /private/var/db/Accessibility; printf a > /private/var/db/Accessibility/.VoiceOverAppleScriptEnabled'
vo() { limit 10 osascript -e "tell application \"VoiceOver\" to $1" 2>&1; }
/System/Library/CoreServices/VoiceOver.app/Contents/MacOS/VoiceOverStarter > /dev/null 2>&1 || osascript -e 'tell application "VoiceOver" to activate' &
(for i in $(seq 200); do events 'tell process "UserNotificationCenter" to click button "Allow" of window 1' > /dev/null; sleep 2.5; done) & yes=$!
sleep 8; vo 'get content of last phrase'; sleep 6; vo 'get content of last phrase'
events "set frontmost of $US to true"; sleep 1; hands click $(at 800 500) wait 1500
last() { vo 'get content of last phrase'; }
said() {
  local code=${1%% *} held=
  for m in ${1#"$code"}; do case $m in ctrl) held+=', control down';; alt) held+=', option down';; cmd) held+=', command down';; shift) held+=', shift down';; esac; done
  for ((i = 0; i < ${2:-1}; i++)); do
    if [[ $1 == *'ctrl alt'* ]]; then events "key code $code using {${held:2}}"; sleep ${3:-1.2}; else hands key $1 wait ${4:-900}; fi
    echo "  $(last)"
  done
}
echo '--- A form with something missing'; hands key 48 wait 1000; echo "  Tab: $(last)"; hands key 36 wait 1800; echo "  Enter: $(last)"; shot 'form-missing'; hands type 'ab' wait 500; said 36 1 1.2 1800; shot 'form-wrong'; hands key 0 cmd wait 200 type '123' wait 500; echo ' the date'; for k in 48 126 124 126 124 126 48 49; do said $k; done; shot 'form-date'; hands key 53 wait 500
echo '--- Values in names'; go http://127.0.0.1:8765/values.html; hands click $(at 800 500) wait 500; said 48 3
echo '--- Texts that come by themselves'; go http://127.0.0.1:8765/live.html; hands click $(at 800 500) wait 500 key 48 wait 900; echo "  Tab: $(last)"; for i in 1 2 3 4 5 6 7 8 9; do hands key 49 wait 1700; echo "  $i: $(last)"; done; shot 'live'
echo '--- Our notices'; go http://127.0.0.1:8765/second.html; hands key 1 cmd shift wait 1500; echo "  $(last)"; hands key 1 cmd shift wait 1800; echo "  the side goes: $(last)"; shot 'notice'; /tmp/things tree 30 | grep -i 'comes back\|keep it'; sleep 7; hands key 2 cmd wait 1500; echo "  a bookmark: $(last)"; shot 'bookmark'; hands key 53 wait 500 key 1 cmd shift wait 800
echo '--- A whole website'; go https://en.wikipedia.org/wiki/Tea 7000; hands click $(at 600 500) wait 800; echo "  $(last)"; said '115 ctrl alt'; said '124 ctrl alt' 25 0.9; shot 'site-start'; echo ' by headings'; said '4 ctrl alt cmd' 12 1; shot 'site-headings'; echo ' into the text'; said '124 ctrl alt' 15 1; echo ' links'; said '37 ctrl alt cmd' 6 1; echo ' tables'; said '17 ctrl alt cmd' 2 1; shot 'site-table'
echo '  and all of it read aloud for 12 s:'; events 'key code 0 using {control down, option down}'; for i in 1 2 3 4 5 6; do sleep 2; echo "    $(last | cut -c1-160)"; done; shot 'site-reads'; hands key 59 wait 300
top -l 2 -s 4 -stats pid,cpu,mem,command | grep hemo | tail -n $(pgrep hemo | wc -l)
kill $yes; vo quit; sleep 2; hands key 12 cmd wait 2500; echo "so many are left: $(pgrep hemo | wc -l)"; ls ~/Library/Logs/DiagnosticReports 2>/dev/null | grep -i hemo; rm -rf out/Hemoglobin.app; true
