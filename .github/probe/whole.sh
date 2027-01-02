#!/bin/bash
. .github/mac-tools.sh; set +u; cp .github/probe/whole.html site/; C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'
[ -f /tmp/trial.zip ] && { mkdir -p /tmp/m; ditto -xk /tmp/trial.zip /tmp/m; A=/tmp/m/Hemoglobin.app; } || { [ -f hemo ] && { make_app; A=$PWD/out/Hemoglobin.app; }; }; [ -n "$A" ] || { curl -fsSL -o /tmp/old.zip https://github.com/G-man3207/Hemoglobin/releases/download/v${OLD:-0.6.4}/Hemoglobin-macos-arm64.zip; mkdir -p /tmp/m; ditto -xk /tmp/old.zip /tmp/m; A=/tmp/m/Hemoglobin.app; }
said() { echo "  $who, $1: $(events "get name of $W" | sed 's/ — Hemoglobin//; s/ - Google Chrome//')"; }
for who in ours chrome safari; do
  case $who in ours) p=hemo; rm -rf "$HOME/Library/Application Support/hemo"; open $A; sleep 6;; chrome) p='Google Chrome'; ("$C" --user-data-dir=/tmp/c-whole --no-first-run --no-default-browser-check --disable-search-engine-choice-screen "http://127.0.0.1:8765/second.html" > /dev/null 2>&1 < /dev/null) & sleep 10;; safari) p=Safari; open -a Safari "http://127.0.0.1:8765/second.html"; sleep 8;; esac
  W="window 1 of (first process whose name is \"$p\" and background only is false)"; events "set frontmost of process \"$p\" to true" > /dev/null; events "set position of $W to {25, 40}" > /dev/null; events "set size of $W to {900, 600}" > /dev/null; sleep 1
  hands key 37 cmd wait 400 type "http://127.0.0.1:8765/whole.html" key 36 wait 2500; hands click 400 400 wait 500
  for round in 1 2; do
    hands key 1 wait 200 key 3 cmd ctrl wait 3500; said 'the window fills the screen'; hands key 1 wait 200 key 3 cmd ctrl wait 3500; said 'and comes back'
    hands key 1 wait 200 key 3 wait 3500; said 'the page fills it'; hands key 1 wait 200 key 3 wait 3500; said 'and leaves'
  done
  hands key 1 wait 200; events "set value of attribute \"AXMinimized\" of $W to true" > /dev/null; sleep 2; events "set value of attribute \"AXMinimized\" of $W to false" > /dev/null; sleep 2; said 'minimised for 2 s'
  hands key 1 wait 200 key 4 cmd wait 2000; open -a "$([ $who = ours ] && echo $A || echo "$p")"; sleep 2; said 'hidden for 2 s'
  screencapture -x -t jpg out/whole-$who.jpg; case $who in ours) hands key 12 cmd;; chrome) pkill -f 'Google Chrome';; safari) pkill Safari;; esac; sleep 3
done
for who in ours chrome; do
  case $who in ours) p=hemo; open $A; sleep 6;; chrome) p='Google Chrome'; ("$C" --user-data-dir=/tmp/c-whole2 --no-first-run --no-default-browser-check --disable-search-engine-choice-screen "http://127.0.0.1:8765/second.html" > /dev/null 2>&1 < /dev/null) & sleep 10;; esac
  W="window 1 of (first process whose name is \"$p\" and background only is false)"; hands key 37 cmd wait 400 type "http://127.0.0.1:8765/whole.html" key 36 wait 2500; hands click 400 400 wait 500 key 1 wait 200; said 'before the screen sleeps'
  pmset displaysleepnow > /dev/null 2>&1; sleep 4; caffeinate -u -t 2; sleep 3; said 'after it slept for 4 s'; case $who in ours) hands key 12 cmd;; chrome) pkill -f 'Google Chrome';; esac; sleep 3
done; true
