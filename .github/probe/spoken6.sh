#!/bin/bash
. .github/probe/lab6.sh
limit() { perl -e 'alarm shift; exec @ARGV' "$@"; }; vo() { limit 10 osascript -e "tell application \"VoiceOver\" to $1" 2>&1; }; last() { vo 'get content of last phrase' | cut -c1-150; }
defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys -dict-add 164 '{ enabled = 0; }'; defaults write com.apple.HIToolbox AppleDictationAutoEnable -int 0; defaults write com.apple.VoiceOver4/default SCREnableAppleScript -bool YES
for d in com.apple.VoiceOverTraining com.apple.VoiceOver4/default; do defaults write $d doNotShowSplashScreen -bool true; done
sudo -n bash -c 'mkdir -p /private/var/db/Accessibility; printf a > /private/var/db/Accessibility/.VoiceOverAppleScriptEnabled'
said() { local code=${1%% *} held=; for m in ${1#"$code"}; do case $m in ctrl) held+=', control down';; alt) held+=', option down';; cmd) held+=', command down';; shift) held+=', shift down';; esac; done
  for ((i = 0; i < ${2:-1}; i++)); do if [[ $1 == *'ctrl alt'* ]]; then events "key code $code using {${held:2}}" > /dev/null; sleep 1.2; else hands key $1 wait 1000; fi; echo "      $(last)"; done; }
walk() { echo "    $1: with Tab"; said 48 5; echo '     and with its own keys, from the start of the window'; said '115 ctrl alt'; said '124 ctrl alt' 6; shot "$2"; }
begin ~/Applications
/System/Library/CoreServices/VoiceOver.app/Contents/MacOS/VoiceOverStarter > /dev/null 2>&1 || osascript -e 'tell application "VoiceOver" to activate' &
(for i in $(seq 60); do events 'tell process "UserNotificationCenter" to click button "Allow" of window 1' > /dev/null; sleep 2.5; done) & yes=$!
sleep 8; vo 'get content of last phrase'; sleep 6; events "set frontmost of $US to true" > /dev/null; sleep 1; echo "    it runs: $(last)"
about() { events "click menu item \"About Hemoglobin\" of menu 1 of menu bar item \"Hemoglobin\" of menu bar 1 of $US" > /dev/null; sleep 3; }
about; walk 'before the update' 'before'
about; echo '    Tab, and then Space:'; said 48; t=$(perl -MTime::HiRes=time -e 'print time'); hands key 49; came spoken; echo "    what it says by itself: $(last)"; walk 'before the restart' 'between'
about; echo '    Tab, and then Space:'; said 48; hands key 49 wait 8000; echo "    now $("$A/Contents/MacOS/hemo" --version), pages: $(ps -axo command | grep -c '[h]emo --page'), it says $(last)"; walk 'after the restart' 'after'; title '    in front'
kill $yes; vo quit; sleep 2; pgrep -x VoiceOver > /dev/null && pkill -x VoiceOver; hands key 12 cmd wait 2500; echo "    left: $(pgrep -x hemo | wc -l | tr -d ' ')"; ls ~/Library/Logs/DiagnosticReports 2>/dev/null | grep -i hemo; rm -rf "$A" "$H" $C $L; true
