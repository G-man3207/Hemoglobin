#!/bin/bash
. .github/mac-tools.sh; set +u; P=.github/probe
clang -fobjc-arc -Wno-deprecated-declarations -Wno-undeclared-selector -framework Cocoa -framework ApplicationServices -o /tmp/cc9 $P/cc9.m 2>&1 | grep error
echo "=== cc9 on $(sw_vers -productVersion)"; (/tmp/cc9 app > out/app.txt 2>&1) & sleep 4; pid=$(pgrep -f "cc9 app" | head -1); /tmp/cc9 $pid
for d in com.apple.VoiceOverTraining com.apple.VoiceOver4/default; do defaults write $d doNotShowSplashScreen -bool true; done; defaults write com.apple.VoiceOver4/default SCREnableAppleScript -bool YES
sudo -n bash -c 'mkdir -p /private/var/db/Accessibility; printf a > /private/var/db/Accessibility/.VoiceOverAppleScriptEnabled'
/System/Library/CoreServices/VoiceOver.app/Contents/MacOS/VoiceOverStarter > /dev/null 2>&1 & (for i in $(seq 60); do events 'tell process "UserNotificationCenter" to click button "Allow" of window 1' > /dev/null; sleep 2.5; done) & yes=$!; sleep 16
osascript -e "tell application \"System Events\" to set frontmost of (first process whose unix id is $pid) to true"; sleep 2; echo "  VoiceOver: $(osascript -e 'tell application "VoiceOver" to get content of last phrase' 2>&1 | tr '\n' ' ')"
for k in 124 124 123; do echo "  VO+arrow $k: $(osascript -l JavaScript $P/phrases.js 2.5 $k ctrl alt)"; done
sort out/app.txt | uniq -c; kill $pid $yes; osascript -e 'tell application "VoiceOver" to quit'; sleep 2; pkill -x VoiceOver; true
