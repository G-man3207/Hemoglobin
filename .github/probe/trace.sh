#!/bin/bash
. .github/mac-tools.sh
go() { hands key 37 cmd wait 300 type "$1" key 36 wait 1200; }
swiftc -o /tmp/hidden .github/probe/hidden.swift 2>&1 | grep error; defaults write com.apple.lookup.shared LookupSuggestionsDisabled -bool true
for v in off once each 'each set'; do
  /tmp/hidden $v > /tmp/said.txt 2>&1 & l=$!; sleep 2.5; hands move 300 400 wait 200 key 0 key 1 key 2 wait 600 move 310 405 wait 300 move 320 410 wait 600 key 2 cmd ctrl wait 600; wait $l; echo "--- $v"; uniq -c /tmp/said.txt | tr '\n' ';'; echo
done
make_app; codesign --force --sign - out/Hemoglobin.app
echo '<!doctype html><title>Words</title><body style="margin: 20px; font: 20px/30px system-ui"><p id=p>Some wonderful text about tea</p>' > site/words.html
try() { hands key 2 cmd ctrl wait 1800; shot "$1"; hands key 53 wait 500; }
wander() { for i in 1 2 3 4 5 6; do echo "move $(at $((150 + i * 9)) $((180 + i * 4))) wait 30"; done; echo "move $(at 112 118) wait 60 move $(at 110 116) wait 400"; }
open -a $PWD/out/Hemoglobin.app http://127.0.0.1:8765/words.html; sleep 6; hands move $(at 110 116) wait 500; try 'never-typed'
go http://127.0.0.1:8765/words.html; hands move $(at 110 116) wait 500; try 'typed-one-move'
go http://127.0.0.1:8765/words.html; hands $(wander); try 'typed-many-moves'; hands $(wander); try 'typed-many-moves-again'
p=$(pgrep -f -- --cocoa | head -1); echo "the window is in process $p"
cat > /tmp/steps.txt <<'S'
breakpoint set -n _routeLookupEvent -G true -C "expression (int)CGCursorIsVisible()"
breakpoint set -n "+[NSCursor setHiddenUntilMouseMoves:]" -G true -C "bt 6"
breakpoint set -n "+[NSCursor hide]" -G true -C "bt 6"
breakpoint set -n "+[NSCursor unhide]" -G true -C "bt 6"
breakpoint set -n CGSObscureCursor -G true -C "bt 6"
breakpoint set -n CGSHideCursor -G true -C "bt 6"
breakpoint set -n CGSShowCursor -G true -C "bt 6"
breakpoint set -n SLSObscureCursor -G true -C "bt 6"
breakpoint set -n SLSRevealCursor -G true -C "bt 6"
breakpoint set -n SLSHideCursor -G true -C "bt 6"
breakpoint set -n SLSShowCursor -G true -C "bt 6"
continue
S
sudo lldb -p $p -s /tmp/steps.txt > out/trace.txt 2>&1 < <(sleep 45) & l=$!; sleep 14
hands key 37 cmd wait 600 key 0 wait 600 key 1 wait 1500 move $(at 200 200) wait 600 move $(at 210 205) wait 1500 key 2 cmd ctrl wait 3000; sleep 14; sudo kill $l 2>/dev/null
grep -v '^ *$\|^Process\|no locations\|WARNING\|^Breakpoint\|libobjc\|->  0x\|^    0x' out/trace.txt | cut -c1-170 | head -170
hands key 12 cmd wait 1500; rm -r out/Hemoglobin.app
