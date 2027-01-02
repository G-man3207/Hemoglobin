#!/bin/bash
. .github/mac-tools.sh; set +u; P=.github/probe; cp $P/busy.html $P/soon.html site/; C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'; sysctl -n hw.ncpu
cc -O2 -fobjc-arc -framework Cocoa -framework ScreenCaptureKit -framework CoreMedia -framework CoreVideo -o /tmp/soon $P/soon.m 2>&1 | grep -A3 error
[ -f /tmp/trial.zip ] || [ ! -f hemo ] || { make_app; ditto -ck --keepParent out/Hemoglobin.app /tmp/trial.zip; rm -rf out/Hemoglobin.app; }; [ "$OLD" = none ] || curl -fsSL -o /tmp/old.zip https://github.com/G-man3207/Hemoglobin/releases/download/v${OLD:-0.6.5}/Hemoglobin-macos-arm64.zip
defaults write com.apple.universalaccess reduceMotion -bool false; killall cfprefsd 2> /dev/null; sleep 1
for round in ${ROUNDS:-1 2}; do for which in ${WHO:-old trial chrome}; do
  case $which in chrome) who='Google Chrome'; ("$C" --user-data-dir=/tmp/c-busy --no-first-run --no-default-browser-check --disable-search-engine-choice-screen "http://127.0.0.1:8765/second.html" > /dev/null 2>&1 < /dev/null) & sleep 10;;
    *) [ -f /tmp/$which.zip ] || continue; who=hemo; rm -rf "$HOME/Library/Application Support/hemo" ~/Library/Caches/hemo /tmp/m; mkdir /tmp/m; ditto -xk /tmp/$which.zip /tmp/m; open /tmp/m/Hemoglobin.app; sleep 5;; esac
  W="window 1 of (first process whose name is \"$who\" and background only is false)"; events "set frontmost of process \"$who\" to true" > /dev/null; events "set position of $W to {25, 40}" > /dev/null; events "set size of $W to {1000, 680}" > /dev/null; sleep 1
  for load in ${LOADS:-0 8}; do for i in $(seq $load); do yes > /dev/null & done
    for kind in "" css; do hands key 37 cmd wait 400 type "http://127.0.0.1:8765/busy.html?$kind" key 36 wait 3500 move 500 400 wait 300 key 1 wait 6000 key 2 wait 700; s=$(events "get name of $W" | sed 's/ — Hemoglobin//; s/ - Google Chrome//')
      hands key 1 wait 100 $(for k in $(seq 25); do printf 'wheel 0 -3 wait 60 '; done) key 2 wait 700; echo "  $round, $which, load $load, ${kind:-script}: $s; under the wheel $(events "get name of $W" | sed 's/ — Hemoglobin//; s/ - Google Chrome//')"; done
    for how in key click; do hands key 37 cmd wait 400 type "http://127.0.0.1:8765/soon.html?how=$how" key 36 wait 2500; [ $how = key ] && hands click 300 300 wait 500; echo "  $round, $which, load $load, $(/tmp/soon 200 250 300 150 20 $how 2>&1 | tail -1)"; done
    [ $load = 0 ] || killall yes; sleep 1; done
  [ $which = old ] && [ $round = 1 ] && { for p in $(pgrep -x hemo); do k=$(ps -o args= -p $p | grep -o -- '--cocoa\|--page' | head -1); echo "    ${k:-the browser}: $(ps -M -p $p 2>/dev/null | awk 'NR > 1 { print $5 }' | sort | uniq -c | tr '\n' ' ')"; done; }
  case $which in chrome) pkill -f 'Google Chrome';; *) hands key 12 cmd wait 1500; pkill -x hemo;; esac; sleep 3
done; done; rm -rf /tmp/m "$HOME/Library/Application Support/hemo" ~/Library/Caches/hemo; true
