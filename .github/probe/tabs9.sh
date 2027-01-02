#!/bin/bash
. .github/mac-tools.sh; set +u; H="$HOME/Library/Application Support/hemo"; U=http://127.0.0.1:8765
for p in Tea Coffee Water; do echo "<!doctype html><html lang=en><title>$p</title><h1>$p</h1><p><a href=x>More of it</a></p>" > site/t9-$p.html; done
for d in com.apple.VoiceOverTraining com.apple.VoiceOver4/default; do defaults write $d doNotShowSplashScreen -bool true; done; defaults write com.apple.VoiceOver4/default SCREnableAppleScript -bool YES; defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys -dict-add 164 '{ enabled = 0; }'
defaults write com.apple.VoiceOver4/default SCRCategories_SCRCategorySystemWide_SCRSpeechComponentSettings_SCRSpeakHints -bool false; defaults write com.apple.VoiceOver4/default SCRSpeakHintsEnabled -bool false; defaults write com.apple.VoiceOver4/default SCRVerbosityHintsEnabled -bool false
sudo -n bash -c 'mkdir -p /private/var/db/Accessibility; printf a > /private/var/db/Accessibility/.VoiceOverAppleScriptEnabled'
go() { hands key 37 cmd wait 400 type "$1" key 36 wait 1700; }; press() { osascript -l JavaScript .github/probe/asks10.js "$@"; }
for which in ${WHO:-trial}; do [ -f /tmp/$which.zip ] || continue; rm -rf "$H" /tmp/m; mkdir /tmp/m; ditto -xk /tmp/$which.zip /tmp/m; open -a /tmp/m/Hemoglobin.app "$U/t9-Tea.html"; sleep 7
  events "set position of window 1 of $US to {5, 30}" > /dev/null; events "set size of window 1 of $US to {1000, 700}" > /dev/null
  pgrep -x VoiceOver > /dev/null || { /System/Library/CoreServices/VoiceOver.app/Contents/MacOS/VoiceOverStarter > /dev/null 2>&1 & (for i in $(seq 200); do events 'tell process "UserNotificationCenter" to click button "Allow" of window 1' > /dev/null; sleep 2.5; done) & yes=$!; sleep 12; osascript -e 'tell application "VoiceOver" to get content of last phrase' > /dev/null 2>&1; sleep 4; }
  events "set frontmost of $US to true" > /dev/null; sleep 1.5; echo "=== $which: $(/tmp/m/Hemoglobin.app/Contents/MacOS/hemo --version)"
  press 1.6 'one tab, F6=97' 'one tab, F6 again=97'; hands key 53 wait 300; for p in Coffee Water; do hands key 17 cmd wait 600; go "$U/t9-$p.html"; done; hands click 700 620 wait 400
  press 1.6 'on top, F6=97' 'on top, F6 again=97' 'Left=123' 'Left=123' 'Right=124' 'Return=36'; shot "$which-top"; hands key 1 cmd shift wait 1500 click 700 620 wait 400; press 1.6 'at the side, F6=97' 'at the side, F6 again=97' 'Down=125' 'Up=126' 'Return=36'; shot "$which-side"
  press 1.6 'the next tab, Control+Tab=48+ctrl' 'a new tab, Command+T=17+cmd'; hands key 12 cmd wait 1500; pkill -x hemo; sleep 1.5; done
kill $yes; osascript -e 'tell application "VoiceOver" to quit' > /dev/null 2>&1; sleep 2; pkill -x VoiceOver; rm -rf /tmp/m "$H"; true
