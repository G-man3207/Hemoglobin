#!/bin/bash
. .github/mac-tools.sh; set +u; C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'; P=$PWD/.github/probe
cc -O1 -fobjc-arc -w -framework Cocoa -o /tmp/point-is $P/points.m 2>&1 | grep -A3 error; cp $P/pointers.html site/
[ -f /tmp/trial.zip ] || [ ! -f hemo ] || { make_app; ditto -ck --keepParent out/Hemoglobin.app /tmp/trial.zip; rm -rf out/Hemoglobin.app; }
for which in ${WHO:-chrome trial}; do [ $which = chrome ] || [ -f /tmp/$which.zip ] || continue; echo "  $which"
  case $which in chrome) W='process "Google Chrome"'; ("$C" --user-data-dir=/tmp/c-points --no-first-run --no-default-browser-check --disable-search-engine-choice-screen "http://127.0.0.1:8765/pointers.html" > /dev/null 2>&1 < /dev/null) & sleep 10; top=87;;
    *) W=$US; rm -rf "$HOME/Library/Application Support/hemo" /tmp/m; mkdir /tmp/m; ditto -xk /tmp/$which.zip /tmp/m; open /tmp/m/Hemoglobin.app; sleep 6; hands key 37 cmd wait 300 type "http://127.0.0.1:8765/pointers.html" key 36 wait 1500; top=81;; esac
  events "set position of window 1 of $W to {0, 25}" > /dev/null; events "set size of window 1 of $W to {1000, 700}" > /dev/null; sleep 1; events "set frontmost of $W to true" > /dev/null; sleep 0.5
  y=$((25 + top + 40)); for row in 1 2 3 4 5 6 7; do hands move 100 $((y - 6)) move 101 $y wait 700; echo "    row $row at $y: $(/tmp/point-is out/$which-$row.png)"; shot "points-$which-$row" -R0,$((y - 45)),300,100; y=$((y + 80)); done
  case $which in chrome) pkill -f 'Google Chrome'; sleep 1; rm -rf /tmp/c-points;; *) pkill -x hemo;; esac; sleep 2
done; rm -rf /tmp/m "$HOME/Library/Application Support/hemo"; true
