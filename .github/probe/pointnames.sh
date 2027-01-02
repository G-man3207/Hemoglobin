#!/bin/bash
. .github/mac-tools.sh; set +u; C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'; P=$PWD/.github/probe; cc -O1 -fobjc-arc -w -framework Cocoa -o /tmp/point-is $P/points.m 2>&1 | grep -A3 error
N=(auto default none context-menu help pointer progress wait cell crosshair text vertical-text alias copy move no-drop not-allowed grab grabbing e-resize n-resize ne-resize nw-resize s-resize se-resize sw-resize w-resize ew-resize ns-resize nesw-resize nwse-resize col-resize row-resize all-scroll zoom-in zoom-out)
{ echo '<!doctype html><title>pointnames</title><style>body { margin: 0; font: 12px/16px system-ui } div { height: 16px; padding-left: 300px }</style>'; for x in "${N[@]}"; do echo "<div style='cursor: $x'>$x</div>"; done; } > site/pointnames.html
[ -f /tmp/trial.zip ] || [ ! -f hemo ] || { make_app; ditto -ck --keepParent out/Hemoglobin.app /tmp/trial.zip; rm -rf out/Hemoglobin.app; }
for which in ${WHO:-safari chrome trial}; do
  case $which in chrome) W='process "Google Chrome"'; top=87; ("$C" --user-data-dir=/tmp/c-names --no-first-run --no-default-browser-check --disable-search-engine-choice-screen "http://127.0.0.1:8765/pointnames.html" > /dev/null 2>&1 < /dev/null) & sleep 10;;
    safari) W='process "Safari"'; top=52; open -a Safari http://127.0.0.1:8765/pointnames.html; sleep 8;;
    *) [ -f /tmp/$which.zip ] || continue; W=$US; top=81; rm -rf "$HOME/Library/Application Support/hemo" /tmp/m; mkdir /tmp/m; ditto -xk /tmp/$which.zip /tmp/m; open /tmp/m/Hemoglobin.app; sleep 6; hands key 37 cmd wait 300 type "http://127.0.0.1:8765/pointnames.html" key 36 wait 1500;; esac
  events "set position of window 1 of $W to {0, 25}" > /dev/null; events "set size of window 1 of $W to {1000, 735}" > /dev/null; sleep 1; events "set frontmost of $W to true" > /dev/null; sleep 0.5; echo "  $which"; y=$((25 + top + 8))
  for x in "${N[@]}"; do hands move 100 $((y - 3)) move 102 $y wait 350; echo "    $x: $(/tmp/point-is out/$which-$x.png)"; y=$((y + 16)); done; shot "names-$which"
  case $which in chrome) pkill -f 'Google Chrome'; sleep 1; rm -rf /tmp/c-names;; safari) pkill Safari;; *) pkill -x hemo;; esac; sleep 2
done; rm -rf /tmp/m "$HOME/Library/Application Support/hemo"; true
