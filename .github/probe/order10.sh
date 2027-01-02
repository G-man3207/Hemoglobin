#!/bin/bash
. .github/mac-tools.sh; set +u; P=.github/probe; H="$HOME/Library/Application Support/hemo"; U=http://127.0.0.1:8765; A=/tmp/m/Hemoglobin.app
clang -fobjc-arc -framework Cocoa -Wno-deprecated-declarations -o /tmp/order10 $P/order10.m 2>&1 | grep -A3 error
for p in One Two Three; do echo "<!doctype html><title>$p</title><h1>$p</h1><textarea></textarea>" > site/$p.html; done
put() { events "set position of window 1 of $US to {$1, $2}" > /dev/null; events "set size of window 1 of $US to {$3, $4}" > /dev/null; sleep 1; }
go() { hands key 37 cmd wait 400 type "127.0.0.1:8765/$1.html" key 36 wait 1500; }
for w in ${WHO:-trial old}; do [ -f /tmp/$w.zip ] || continue; rm -rf /tmp/m "$H"; mkdir -p /tmp/m "$H/default"; ditto -xk /tmp/$w.zip /tmp/m; echo on > "$H/default/reopens"; echo "=== $w, $($A/Contents/MacOS/hemo --version), macOS $(sw_vers -productVersion)"
  open -a $A $U/One.html; sleep 7; go Two; put 20 60 620 520; hands key 45 cmd wait 1500; go Three; put 330 150 680 430
  for i in $(seq ${TIMES:-4}); do /tmp/order10 1 Hemoglobin | tail -1 | sed 's/^ *[0-9]* ms/    before/'; hands key 12 cmd wait 2500; /tmp/order10 7 Hemoglobin > /tmp/order.txt & o=$!; sleep 0.3; open -a $A; wait $o; cat /tmp/order.txt; events "set frontmost of $US to true" > /dev/null; sleep 0.5
    [[ $(events "get name of window 1 of $US") == Three* ]] || { echo "      the wrong one is in front"; hands click 800 400 wait 600; }; done
  hands key 12 cmd wait 1500; pkill -x hemo; sleep 1; done
rm -rf /tmp/m "$H"; true
