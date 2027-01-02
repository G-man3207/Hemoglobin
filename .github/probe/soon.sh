#!/bin/bash
. .github/mac-tools.sh; set +u; P=.github/probe; cp $P/soon.html site/; C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'
cc -O2 -fobjc-arc -framework Cocoa -framework ScreenCaptureKit -framework CoreMedia -framework CoreVideo -o /tmp/soon $P/soon.m 2>&1 | grep -A3 error
[ -f /tmp/trial.zip ] || [ ! -f hemo ] || { make_app; ditto -ck --keepParent out/Hemoglobin.app /tmp/trial.zip; rm -rf out/Hemoglobin.app; }; curl -fsSL -o /tmp/old.zip https://github.com/G-man3207/Hemoglobin/releases/download/v${OLD:-0.6.4}/Hemoglobin-macos-arm64.zip
for round in ${ROUNDS:-1 2}; do for which in ${WHO:-old trial chrome safari}; do
  case $which in chrome) who='Google Chrome'; ("$C" --user-data-dir=/tmp/c-soon --no-first-run --no-default-browser-check --disable-search-engine-choice-screen "http://127.0.0.1:8765/second.html" > /dev/null 2>&1 < /dev/null) & sleep 10;; safari) who=Safari; open -a Safari "http://127.0.0.1:8765/second.html"; sleep 8;;
    *) [ -f /tmp/$which.zip ] || continue; who=hemo; rm -rf "$HOME/Library/Application Support/hemo" ~/Library/Caches/hemo /tmp/m; mkdir /tmp/m; ditto -xk /tmp/$which.zip /tmp/m; open /tmp/m/Hemoglobin.app; sleep 5;; esac
  W="window 1 of (first process whose name is \"$who\" and background only is false)"; events "set frontmost of process \"$who\" to true" > /dev/null; events "set position of $W to {25, 40}" > /dev/null; events "set size of $W to {900, 640}" > /dev/null; sleep 1
  for how in key click over wheel; do hands key 37 cmd wait 400 type "http://127.0.0.1:8765/soon.html?how=$how$BUSY" key 36 wait 2500; [ $how = key ] && hands click 300 300 wait 500; echo "  $round, $which, $(/tmp/soon 200 250 300 150 ${TIMES:-30} $how 2>&1 | tail -1)"; done
  [ $which = trial ] && screencapture -x -t jpg out/soon.jpg; case $which in chrome) pkill -f 'Google Chrome';; safari) pkill Safari;; *) hands key 12 cmd;; esac; sleep 3
done; done; rm -rf /tmp/m "$HOME/Library/Application Support/hemo" ~/Library/Caches/hemo; true
