#!/bin/bash
. .github/mac-tools.sh; set +u; P=.github/probe
clang -fobjc-arc -framework Cocoa -Wno-deprecated-declarations -o /tmp/state10 $P/state10.m 2>&1 | grep -A3 error; clang -fobjc-arc -framework Cocoa -Wno-deprecated-declarations -o /tmp/spaces10 $P/spaces10.m 2>&1 | grep -A3 error
defaults write -g AppleSpacesSwitchOnActivate -bool false; killall Dock; sleep 4; osascript -e 'tell application "Finder" to close every window' > /dev/null 2>&1
left() { osascript -e 'tell application "System Events" to key code 123 using control down'; sleep 1.5; }; right() { osascript -e 'tell application "System Events" to key code 124 using control down'; sleep 1.5; }
second() { [ "$(/tmp/spaces10 | grep -c ', 2')" -gt 0 ] && return; open -a 'Mission Control'; sleep 2; hands move 500 10 wait 900 move 990 50 wait 900 click 990 50 wait 1200 key 53 wait 1200; shot desktops; }
second; /tmp/spaces10
for how in two full; do echo "  saved on desktop 2, $how"; left; left; right; /tmp/state10 save /tmp/state-$how $([ $how = full ] && echo full); sleep 2; left; left; left
  for give in load 'load front' 'load back' 'load soon'; do echo "  given back on desktop 1: $give"; set -- $give; /tmp/state10 $1 /tmp/state-$how $2; shot "$how-${give// /-}"; sleep 2; left; left; left; done; done
echo '  without a state'; /tmp/state10 plain x; defaults delete -g AppleSpacesSwitchOnActivate; true
