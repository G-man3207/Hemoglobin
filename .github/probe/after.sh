#!/bin/bash
. .github/mac-tools.sh
A=~/Applications/Hemoglobin.app; swiftc -o /tmp/things .github/mac-things.swift 2>&1 | grep error; mkdir -p ~/Applications
curl -fsSL -o /tmp/old.zip https://github.com/G-man3207/Hemoglobin/releases/download/v0.4.2/Hemoglobin-macos-arm64.zip && rm -rf $A && ditto -xk /tmp/old.zip ~/Applications; open $A; sleep 6
heard() { echo "--- $1"; /tmp/things all AXButton "$2" 2>&1 | head -30 | cut -c1-160; echo "System Events: $(events "get name of window 1 of $US"), $(events "get {role, name} of every UI element of window 1 of $US" | cut -c1-200)"; }
events "click menu item \"About Hemoglobin\" of menu 1 of menu bar item \"Hemoglobin\" of menu bar 1 of $US" | head -c 60; echo; sleep 3; heard 'before' 'Update to'
/tmp/things press AXButton 'Update to' | tail -1; for i in 1 2 3 4 5 6; do sleep 1; echo "$i s: $(/tmp/things all AXButton 'Close' | sed -n 2p | cut -c1-100)"; done; heard 'after the update' 'Restart with'; shot 'after-update'
sudo log show --last 1m --style compact --predicate 'eventMessage CONTAINS[c] "hemo" AND (eventMessage CONTAINS[c] "access" OR eventMessage CONTAINS[c] "TCC" OR eventMessage CONTAINS[c] "AX")' 2>/dev/null | cut -c1-260 | tail -25
sleep 20; heard '20 s later' 'Restart with'; pkill hemo; rm -rf $A
true
