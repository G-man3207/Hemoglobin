#!/bin/bash
. .github/mac-tools.sh; set +u; swiftc -o /tmp/things .github/mac-things.swift 2>&1 | grep error; H="$HOME/Library/Application Support/hemo"; U=http://127.0.0.1:8765
for i in $(seq 30); do echo "<!doctype html><html lang=en><title>T$i</title><h1>$i</h1>" > site/b9-$i.html; done
limit() { perl -e 'alarm shift; exec @ARGV' "$@"; }; tree() { limit 25 /tmp/things tree 40; }
places() { tree | grep AXRadioButton | sed -E 's/.*\) (T[0-9]+).* at (-?[0-9]+),(-?[0-9]+) ([0-9]+)x([0-9]+)$/\1:\2/' | tr '\n' ' '; }
menu() { tree | grep AXMenuItem | sed -E 's/^ *//; s/ at -?[0-9]+,.*$//; s/AXMenuItem \(menu item\) //' | head -4 | paste -sd'~' - | cut -c1-160; }
for which in ${WHO:-old trial}; do [ -f /tmp/$which.zip ] || continue; rm -rf "$H" /tmp/m; mkdir -p /tmp/m; ditto -xk /tmp/$which.zip /tmp/m; open -a /tmp/m/Hemoglobin.app "$U/b9-1.html"; sleep 7; events "set position of window 1 of $US to {5, 30}" > /dev/null; events "set size of window 1 of $US to {1000, 700}" > /dev/null
  echo "=== $which: $(/tmp/m/Hemoglobin.app/Contents/MacOS/hemo --version)"; for i in 2 3 4; do open -a /tmp/m/Hemoglobin.app "$U/b9-$i.html"; sleep 0.8; done; sleep 1; a=$(places); echo "  four tabs: $a"
  read -r x1 <<< "$(tr ' ' '\n' <<< "$a" | sed -n 's/^T1:\(-*[0-9]*\)$/\1/p' | head -1)"; read -r x3 <<< "$(tr ' ' '\n' <<< "$a" | sed -n 's/^T3:\(-*[0-9]*\)$/\1/p' | head -1)"
  hands down $((x1 + 40)) 50 wait 150 drag $((x1 + 60)) 50 wait 80 drag $((x3 - 20)) 50 wait 80 drag $((x3 + 40)) 50 wait 80 drag $((x3 + 60)) 50 wait 250 up $((x3 + 60)) 50 wait 900; echo "  the first one pulled over the third: $(places), windows: $(events "count windows of $US")"
  hands right 985 50 wait 900; echo "  the right button at the end of the bar: $(menu)"; shot "$which-end"; hands key 53 wait 400
  p=$(place); hands click 985 50 2 wait 1200; echo "  a double click there: the window was $p, is $(place)"; hands click 985 50 2 wait 1200; events "set position of window 1 of $US to {5, 30}" > /dev/null; events "set size of window 1 of $US to {1000, 700}" > /dev/null; sleep 0.8
  for i in $(seq 5 30); do open -a /tmp/m/Hemoglobin.app "$U/b9-$i.html"; sleep 0.35; done; sleep 2; b=$(places); hands move 500 50 wait 300 wheel 0 5 wheel 0 5 wheel 0 5 wait 900; c=$(places); hands wheel 0 -5 wheel 0 -5 wheel 0 -5 wait 900; d=$(places)
  echo "  thirty tabs, the first is at: $(cut -d' ' -f1 <<< "$b"), after the wheel up: $(cut -d' ' -f1 <<< "$c"), and down again: $(cut -d' ' -f1 <<< "$d")"; shot "$which-thirty"
  hands key 12 cmd wait 1500; pkill -x hemo; sleep 1; done
ls ~/Library/Logs/DiagnosticReports 2>/dev/null | grep -i hemo; rm -rf /tmp/m "$H"; true
