#!/bin/bash
. .github/mac-tools.sh
OLD=${OLD:-0.4.5}; curl -fsSL -o /tmp/old.zip https://github.com/G-man3207/Hemoglobin/releases/download/v$OLD/Hemoglobin-macos-arm64.zip
echo '<!doctype html><title>Cookie</title><h1>Cookie</h1>' > site/cookie.html
now() { events "get name of window 1 of $US" | sed 's/ — Hemoglobin//'; }
go() { hands key 37 cmd wait 300 type "$1" key 36 wait 1200; }
y=$(( $(sw_vers -productVersion | cut -d. -f1) < 26 ? 42 : 48 ))
for which in ${WHICH:-trial old}; do
  rm -rf "$HOME/Library/Application Support/hemo" /tmp/m; mkdir /tmp/m; ditto -xk /tmp/$which.zip /tmp/m; /tmp/m/Hemoglobin.app/Contents/MacOS/hemo --version; open /tmp/m/Hemoglobin.app; sleep 5
  events "set position of window 1 of $US to {161, 70}"; events "set size of window 1 of $US to {701, 501}"; sleep 1; go http://127.0.0.1:8765/second.html; hands key 17 cmd wait 500; go http://127.0.0.1:8765/cookie.html; good=0; all=0; from=$(place)
  is() { local n=$(now); all=$((all + 1)); if [ "$n" = "$2" ]; then good=$((good + 1)); else echo "  WRONG in round $r.$k, $1: $n, not $2"; fi; }
  for r in $(seq ${ROUNDS:-6}); do
    hands key 3 cmd ctrl wait 2200
    for k in 1 2 3; do
      hands move 500 60 move 500 6 move 500 1 move 500 0 wait 1200 click 120 $y wait 500; is 'the first tab below the bars' Second
      hands move 500 400 wait 1300 click 330 18 wait 500; is 'the second one without them' Cookie; hands click 120 18 wait 500; is 'the first one' Second
      hands click 330 18 wait 120 click 120 18 wait 120 click 330 18 wait 500; is 'three quick clicks' Cookie
    done
    hands key 3 cmd ctrl wait 2200 move 500 400 wait 300; n=$(events "count windows of $US"); [ "$n" = 1 ] && [ "$(place)" = "$from" ] || { echo "  WRONG after round $r: $n windows, $(events "get {name, position} of every window of $US"), it was at $from"; shot "$which-flew-$r"; hands key 13 cmd shift wait 800; events "set position of window 1 of $US to {161, 70}" > /dev/null; }
  done
  echo "$which: $good of $all clicks are right"; hands key 12 cmd wait 2500
done; rm -rf /tmp/m "$HOME/Library/Application Support/hemo"; true
