#!/bin/bash
echo "=== fullclicks"; sw_vers | tail -2; mkdir -p out; clang -w -fobjc-arc -framework Cocoa -o /tmp/fullclicks .github/probe/fullclicks3.m 2>&1 | grep -A3 error; /tmp/fullclicks > /tmp/clicks.txt 2>&1 & p=$!; sleep 4
hands() { osascript -l JavaScript .github/mac-hands.js "$@"; }; hands move 500 400 wait 1500; screencapture -x out/full.png
for i in $(seq ${ROUNDS:-100}); do [ $((i % 7)) = 0 ] && hands move 500 400 wait 700; if [ $((i % 2)) = 0 ]; then hands click 330 18 wait 150; hands click 120 18 wait 150; else hands move 330 18 down 330 18 wait 90 up 330 18 wait 150; hands move 120 18 down 120 18 wait 90 up 120 18 wait 150; fi; done
osascript -e 'tell application "System Events" to keystroke "q" using command down'; sleep 1; kill $p 2>/dev/null; cat /tmp/clicks.txt | cut -c1-420 | tail -170; echo "=== fullclicks ended: 0"
