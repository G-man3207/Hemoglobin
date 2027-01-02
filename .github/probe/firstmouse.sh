#!/bin/bash
. .github/mac-tools.sh; set +u; cc -O1 -fobjc-arc -framework Cocoa -o /tmp/firstmouse .github/probe/firstmouse.m 2>&1 | grep -A3 error; echo note > /tmp/note.txt
behind() { open -a TextEdit /tmp/note.txt; sleep 1.2; events 'set position of window 1 of process "TextEdit" to {650, 480}' > /dev/null; events 'set size of window 1 of process "TextEdit" to {290, 200}' > /dev/null; events 'set frontmost of process "TextEdit" to true' > /dev/null; sleep 0.8; }
for how in key always; do echo "  the mouse is watched: $how"; /tmp/firstmouse $how > /tmp/said & sleep 3; read -r x y <<< "$(sed -n 's/^ *one: \([-0-9]*\) \([-0-9]*\) .*/\1 \2/p' /tmp/said)"
  step() { echo "    -- $1" >> /tmp/said; }
  behind; step 'behind TextEdit, the mouse comes over the page'; hands move $((x + 200)) $((y + 390)) move $((x + 200)) $((y + 260)) move $((x + 210)) $((y + 262)) wait 600; step 'a click on the page'; hands click $((x + 210)) $((y + 262)) wait 700; step 'and one more'; hands click $((x + 212)) $((y + 262)) wait 700
  behind; step 'behind TextEdit, a click on the bar'; hands click $((x + 250)) $((y + 14)) wait 900; step 'and one more'; hands click $((x + 252)) $((y + 14)) wait 700
  step 'the other window, which has no keyboard'; hands move $((x + 680)) $((y + 100)) wait 400; hands click $((x + 680)) $((y + 100)) wait 700; step 'back to the first one'; hands click $((x + 210)) $((y + 262)) wait 700; behind; step 'the right button'; hands right $((x + 210)) $((y + 262)) wait 700
  kill %1 2> /dev/null; pkill firstmouse; pkill TextEdit; sleep 1; cat /tmp/said; done; shot last
