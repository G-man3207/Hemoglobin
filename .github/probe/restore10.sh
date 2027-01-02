#!/bin/bash
. .github/mac-tools.sh; set +u; P=.github/probe; R=/tmp/Restore10.app; mkdir -p $R/Contents/MacOS
clang -fobjc-arc -framework Cocoa -Wno-deprecated-declarations -o $R/Contents/MacOS/Restore10 $P/restore10.m 2>&1 | grep -A3 error; clang -fobjc-arc -framework Cocoa -Wno-deprecated-declarations -o /tmp/spaces10 $P/spaces10.m 2>&1 | grep -A3 error
printf '<?xml version="1.0"?><plist version="1.0"><dict><key>CFBundleIdentifier</key><string>example.restore10</string><key>CFBundleName</key><string>Restore10</string><key>CFBundleExecutable</key><string>Restore10</string><key>CFBundlePackageType</key><string>APPL</string><key>NSPrincipalClass</key><string>NSApplication</string></dict></plist>' > $R/Contents/Info.plist; codesign --force --sign - $R 2>&1 | grep -v replacing
defaults write -g AppleSpacesSwitchOnActivate -bool false; killall Dock; sleep 4; osascript -e 'tell application "Finder" to close every window' > /dev/null 2>&1
left() { osascript -e 'tell application "System Events" to key code 123 using control down'; sleep 1.5; }; right() { osascript -e 'tell application "System Events" to key code 124 using control down'; sleep 1.5; }
second() { [ "$(/tmp/spaces10 | grep -c ', 2')" -gt 0 ] && return; open -a 'Mission Control'; sleep 2; hands move 500 10 wait 900 move 990 50 wait 900 click 990 50 wait 1200 key 53 wait 1200; shot desktops; }
second; /tmp/spaces10
for keeps in off on; do echo "  NSQuitAlwaysKeepsWindows $keeps"; defaults write example.restore10 NSQuitAlwaysKeepsWindows -bool $([ $keeps = on ] && echo true || echo false); rm -rf ~/Library/Saved\ Application\ State/example.restore10.savedState /tmp/restore10.said
  left; left; open $R --args 11 two; sleep 2.5; right; sleep 4; echo '    before'; /tmp/spaces10 Restore10; sleep 6; echo "    on the disk: $(ls ~/Library/Saved\ Application\ State/example.restore10.savedState 2>&1 | tr '\n' ' ' | cut -c1-200)"; left; left
  echo '    once more' >> /tmp/restore10.said; open $R --args 6; sleep 4; echo '    after'; /tmp/spaces10 Restore10; shot "keeps-$keeps"; sleep 4; cat /tmp/restore10.said; done
defaults delete -g AppleSpacesSwitchOnActivate; true
