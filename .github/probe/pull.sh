#!/bin/bash
. .github/mac-tools.sh; set +u; P=.github/probe; cp $P/pull.html site/; C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'
cc -O2 -fobjc-arc -framework Cocoa -framework ScreenCaptureKit -framework CoreMedia -framework CoreVideo -o /tmp/pull $P/pull.m 2>&1 | grep -A3 error
[ -f /tmp/trial.zip ] || [ ! -f hemo ] || { make_app; ditto -ck --keepParent out/Hemoglobin.app /tmp/trial.zip; rm -rf out/Hemoglobin.app; }; curl -fsSL -o /tmp/old.zip https://github.com/G-man3207/Hemoglobin/releases/download/v${OLD:-0.6.4}/Hemoglobin-macos-arm64.zip
for which in ${WHO:-old trial chrome safari}; do
  case $which in chrome) who='Google Chrome'; ("$C" --user-data-dir=/tmp/c-pull --no-first-run --no-default-browser-check --disable-search-engine-choice-screen "http://127.0.0.1:8765/second.html" > /dev/null 2>&1 < /dev/null) & sleep 10;; safari) who=Safari; open -a Safari "http://127.0.0.1:8765/second.html"; sleep 8;;
    *) [ -f /tmp/$which.zip ] || continue; who=hemo; rm -rf "$HOME/Library/Application Support/hemo" ~/Library/Caches/hemo /tmp/m; mkdir /tmp/m; ditto -xk /tmp/$which.zip /tmp/m; open /tmp/m/Hemoglobin.app; sleep 5;; esac
  W="window 1 of (first process whose name is \"$who\" and background only is false)"; events "set frontmost of process \"$who\" to true" > /dev/null; events "set position of $W to {5, 30}" > /dev/null; events "set size of $W to {600, 400}" > /dev/null; sleep 1
  for kind in little much; do hands key 37 cmd wait 400 type "http://127.0.0.1:8765/pull.html?$kind" key 36 wait 2500; for round in 1 2; do read -r x y w h <<< "$(events "get {position, size} of $W" | tr -d ,)"; hands click $((x + 200)) $((y + h - 60)) wait 300 key 1 wait 300
    s=$(/tmp/pull $((x + w - 2)) $((y + h - 2)) 300 120 3 $((y + h - 150)) 2>&1 | tail -1); hands key 2 wait 500; echo "  $which, $kind: $s; $(events "get name of $W" | sed 's/ — Hemoglobin//; s/ - Google Chrome//')"; done; done
  screencapture -x -t jpg out/pull-$which.jpg; case $which in chrome) pkill -f 'Google Chrome';; safari) pkill Safari;; *) hands key 12 cmd;; esac; sleep 3
done; rm -rf /tmp/m "$HOME/Library/Application Support/hemo" ~/Library/Caches/hemo; true
