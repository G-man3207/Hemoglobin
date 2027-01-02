#!/bin/bash
. .github/mac-tools.sh; set +u; P=.github/probe; cp $P/works.html site/; clang -fobjc-arc -framework Cocoa -Wno-objc-method-access -o /tmp/screen2 $P/screen2.m 2>&1 | grep error; cc -O2 -fobjc-arc -framework Cocoa -framework QuartzCore -o /tmp/links $P/links.m 2>&1 | grep error; sysctl -n hw.ncpu
[ -f /tmp/trial.zip ] || [ ! -f hemo ] || { make_app; ditto -ck --keepParent out/Hemoglobin.app /tmp/trial.zip; rm -rf out/Hemoglobin.app; }; [ "$OLD" = none ] || curl -fsSL -o /tmp/old.zip https://github.com/G-man3207/Hemoglobin/releases/download/v${OLD:-0.6.5}/Hemoglobin-macos-arm64.zip
defaults write com.apple.universalaccess reduceMotion -bool false; killall cfprefsd 2> /dev/null; sleep 1; C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'
for rate in ${RATES:-60 120}; do
  RATE=$rate /tmp/screen2 1440 900 1 0 0 main & second=$!; sleep 6; /tmp/screen2; /tmp/links -
  for round in ${ROUNDS:-1 2}; do for which in ${WHO:-old trial chrome safari}; do
    case $which in chrome) who='Google Chrome'; ("$C" --user-data-dir=/tmp/c-works-$rate --no-first-run --no-default-browser-check --disable-search-engine-choice-screen "http://127.0.0.1:8765/second.html" > /dev/null 2>&1 < /dev/null) & sleep 10;; safari) who=Safari; open -a Safari "http://127.0.0.1:8765/second.html"; sleep 8;;
      *) [ -f /tmp/$which.zip ] || continue; who=hemo; rm -rf "$HOME/Library/Application Support/hemo" ~/Library/Caches/hemo /tmp/m; mkdir /tmp/m; ditto -xk /tmp/$which.zip /tmp/m; open /tmp/m/Hemoglobin.app; sleep 5;; esac
    W="window 1 of (first process whose name is \"$who\" and background only is false)"; events "set frontmost of process \"$who\" to true" > /dev/null; events "set position of $W to {25, 40}" > /dev/null; events "set size of $W to {1000, 760}" > /dev/null; sleep 1
    for kind in script paint; do hands key 37 cmd wait 400 type "http://127.0.0.1:8765/works.html?$kind" key 36 wait 15000; [ $kind = script ] && hands wait 5000; echo "  $rate Hz, $round, $which, $kind: $(events "get name of $W" | sed 's/ — Hemoglobin//; s/ - Google Chrome//')"; done
    case $which in chrome) pkill -f 'Google Chrome';; safari) pkill Safari;; *) hands key 12 cmd;; esac; sleep 3
  done; done; kill $second; sleep 4
done; rm -rf /tmp/m "$HOME/Library/Application Support/hemo" ~/Library/Caches/hemo; true
