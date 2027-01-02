#!/bin/bash
mkdir -p out; sw_vers | tail -2; csrutil status; P=$PWD/.github/probe; clang -O2 -fobjc-arc -Wno-deprecated-declarations -framework Cocoa -framework GameController -framework IOKit -framework QuartzCore -o /tmp/pads $P/pads.m 2>&1 | grep -A3 error
printf '<?xml version="1.0"?><plist version="1.0"><dict><key>com.apple.developer.hid.virtual.device</key><true/><key>com.apple.hid.manager.user-access-device</key><true/><key>com.apple.private.hid.client.event-dispatch</key><true/></dict></plist>' > /tmp/pads.plist
for way in plain rights; do echo "--- $way"; cp /tmp/pads /tmp/pads-$way; [ $way = rights ] && codesign --force --sign - --entitlements /tmp/pads.plist /tmp/pads-$way 2>&1 | grep -v replacing
/tmp/pads see 22 > /tmp/see.txt 2>&1 & sleep 3; sudo /tmp/pads-$way be > /tmp/be.txt 2>&1; echo "it ended with $?"; head -20 /tmp/be.txt; ioreg -c IOHIDUserDevice -r -d 1 2>/dev/null | head -5; wait %1 2>/dev/null; sleep 2; echo "what GameController said:"; head -80 /tmp/see.txt; done
log show --last 2m --style compact --predicate 'process == "gamecontrollerd" OR eventMessage CONTAINS "hid.virtual"' 2>/dev/null | tail -30 | cut -c1-260; true
