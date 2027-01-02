#!/bin/bash
. .github/mac-tools.sh; set +u; P=.github/probe; swiftc -o /tmp/things .github/mac-things.swift 2>&1 | grep error; swiftc -o /tmp/appkit $P/px-appkit.swift 2>&1 | grep error; clang -fobjc-arc -framework Cocoa -Wno-objc-method-access -o /tmp/screen2 $P/screen2.m 2>&1 | grep error
cp $P/px-native.html site/; H="$HOME/Library/Application Support/hemo"; os=mac$(sw_vers -productVersion | cut -d. -f1); mkdir -p ~/Letters/{Reports,Pictures,Tea}; echo tea > ~/Letters/note.txt; limit() { perl -e 'alarm shift; exec @ARGV' "$@"; }
rm -rf /tmp/m; mkdir /tmp/m; ditto -xk /tmp/trial.zip /tmp/m; A=/tmp/m/Hemoglobin.app; echo "$($A/Contents/MacOS/hemo --version), $os"
look() { screencapture -x -R$2 "out/$os-$scale-$dark-$1.png"; echo "  $1: $(sips -g pixelWidth -g pixelHeight "out/$os-$scale-$dark-$1.png" 2>/dev/null | awk '/pixel/ {printf "%s ", $2}')"; }
put() { events "set position of window 1 of $1 to {$2, $3}" > /dev/null; events "set size of window 1 of $1 to {$4, $5}" > /dev/null; sleep 0.6; }
for scale in ${SCALES:-1 2}; do /tmp/screen2 1600 1000 $((scale - 1)) 0 0 main & screen=$!; sleep 7; /tmp/screen2
  for dark in ${LOOKS:-light dark}; do echo "=== $os, $scale, $dark"; events "tell appearance preferences to set dark mode to $([ $dark = dark ] && echo true || echo false)" > /dev/null; sleep 2.5; hands move 1500 900
    /tmp/appkit $([ $dark = dark ] && echo dark) & k=$!; sleep 4; look gtk 100,60,1200,700; kill $k; wait $k 2>/dev/null
    rm -rf "$H"; open -a $A http://127.0.0.1:8765/px-native.html; sleep 7; put "$US" 100 60 1200 800; hands move 1500 900 wait 700; echo "  ours is at: $(place)"; look hemo 100,60,1200,800
    m=$(limit 15 /tmp/things all AXPopUpButton Menu | sed -n 's/.* at \([0-9]*\),\([0-9]*\) \([0-9]*\)x\([0-9]*\)$/\1 \2 \3 \4/p' | head -1 | awk '{print int($1 + $3 / 2), int($2 + $4 / 2)}'); hands click $m wait 900 move 1500 900 wait 500; look menu 100,60,1200,800; hands key 53 wait 500 key 43 cmd wait 1800 move 1500 900 wait 400; look ours-settings 100,60,1200,800
    hands key 12 cmd wait 1500; pkill -x hemo
    osascript -e 'tell application "Finder" to close every window' > /dev/null 2>&1; open ~/Letters; sleep 2.5; osascript -e 'tell application "Finder" to set bounds of window 1 to {100, 60, 1000, 660}' -e 'tell application "Finder" to activate' 2>&1 | head -2; sleep 1; hands right 760 560 wait 1200; look finder 100,60,1200,800; hands key 53 wait 400; osascript -e 'tell application "Finder" to close every window' > /dev/null 2>&1
    limit 10 open 'x-apple.systempreferences:com.apple.SystemProfiler.AboutExtension'; sleep $([ -n "$been" ] && echo 6 || echo 16); been=1; events 'set position of window 1 of process "System Settings" to {100, 60}' > /dev/null; hands move 1500 900 wait 600; look settings 100,60,1200,800; pkill -x 'System Settings'; sleep 1; done
  kill $screen; wait $screen 2>/dev/null; sleep 3; done
events 'tell appearance preferences to set dark mode to false' > /dev/null; ls ~/Library/Logs/DiagnosticReports 2>/dev/null | grep -i hemo; rm -rf /tmp/m "$H" ~/Letters; true
