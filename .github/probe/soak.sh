#!/bin/bash
. .github/mac-tools.sh; set +u; P=.github/probe; cp $P/raf.html $P/busy.html site/; head -c 2000000 /dev/urandom > site/soak.bin; swiftc -o /tmp/things .github/mac-things.swift 2>&1 | grep error
[ -f /tmp/trial.zip ] || [ ! -f hemo ] || { make_app; ditto -ck --keepParent out/Hemoglobin.app /tmp/trial.zip; rm -rf out/Hemoglobin.app; }; [ "$OLD" = none ] || curl -fsSL -o /tmp/old.zip https://github.com/G-man3207/Hemoglobin/releases/download/v${OLD:-0.6.6}/Hemoglobin-macos-arm64.zip
which=${WHO:-old}; who=hemo; [ $which = chrome ] && { who='Google Chrome'; US='(first process whose name is "Google Chrome" and background only is false)'; }
rm -rf "$HOME/Library/Application Support/hemo" ~/Library/Caches/hemo /tmp/m; mkdir /tmp/m; [ $which = chrome ] || ditto -xk /tmp/$which.zip /tmp/m; defaults write com.apple.universalaccess reduceMotion -bool false; killall cfprefsd 2> /dev/null; if [ $which = chrome ]; then (open -na 'Google Chrome' --args --user-data-dir=/tmp/c-soak --no-first-run --no-default-browser-check --disable-search-engine-choice-screen "http://127.0.0.1:8765/second.html" > /dev/null 2>&1 < /dev/null) & sleep 10; else open /tmp/m/Hemoglobin.app; sleep 5; fi
W="window 1 of $US"; events "set position of $W to {25, 40}" > /dev/null; events "set size of $W to {900, 640}" > /dev/null; hands key 37 cmd wait 400 type "http://127.0.0.1:8765/raf.html" key 36 wait 3000
started=$(date +%s)
one() { local f; f=$(sudo footprint -p $1 2> /dev/null); echo "$(echo "$f" | grep -m1 -o 'Footprint: [0-9.]* [KMG]B' | cut -c12-) surfaces $(echo "$f" | grep -i 'IOSurface' | head -1 | awk '{ print $1 $2 }') ports $(sudo lsmp -p $1 2> /dev/null | grep -c '^0x') files $(sudo lsof -p $1 2> /dev/null | wc -l | tr -d ' ') threads $(ps -M -p $1 | tail -n +2 | wc -l | tr -d ' ')"; }
look() {
  local b=$(pgrep -f 'running/[0-9]*/hemo' | head -1) w=$(pgrep -f -- 'hemo --cocoa' | head -1)
  [ $which = chrome ] && { echo "  $((($(date +%s) - started) / 60)) min, $1: browser $(one $(pgrep -x 'Google Chrome' | head -1)) | WindowServer $(ps -o rss= -p $(pgrep -x WindowServer) | awk '{ printf "%.0f MB", $1 / 1024 }')| $(events "get name of $W")"; return; }
  echo "  $((($(date +%s) - started) / 60)) min, $1: windows $(one $w) | browser $(one $b) | $(pgrep -f -- 'hemo --page' | wc -l | tr -d ' ') pages: $(for p in $(pgrep -f -- 'hemo --page'); do sudo footprint -p $p 2> /dev/null | grep -m1 -o 'Footprint: [0-9.]* [KMG]B' | cut -c12-; done | tr '\n' ' ')| WindowServer $(ps -o rss= -p $(pgrep -x WindowServer) | awk '{ printf "%.0f MB", $1 / 1024 }')| $(events "get name of $W" | sed 's/ — Hemoglobin//')"
}
look 'begun'; for i in $(seq $((${MINUTES:-25} * 8 / 25 / 2))); do sleep 105; look 'only moving'; done
while [ $(($(date +%s) - started)) -lt $((${MINUTES:-25} * 60)) ]; do
  for round in 1 2 3 4; do
    hands $(for k in $(seq 20); do printf 'wheel 0 -4 wait 30 '; done) $(for k in $(seq 20); do printf 'wheel 0 4 wait 30 '; done) key 17 cmd wait 400; hands type "http://127.0.0.1:8765/" key 36 wait 1200 key 13 cmd wait 400
    for s in '800, 560' '1000, 700' '900, 640'; do events "set size of $W to {$s}" > /dev/null; done
    echo -n "round $round" | pbcopy; hands right 400 400 wait 400 key 53 wait 200 key 9 cmd wait 200 key 3 cmd wait 300 type "a" wait 200 key 53 wait 200; events "click menu bar item \"History\" of menu bar 1 of $US" > /dev/null & sleep 0.8; hands key 53 wait 200 key 53
    [ $round = 4 ] && { hands key 3 cmd ctrl wait 1800 key 3 cmd ctrl wait 1800; hands key 37 cmd wait 300 type "http://127.0.0.1:8765/soak.bin" key 36 wait 1200; rm -f ~/Downloads/soak*; hands key 37 cmd wait 300 type "http://127.0.0.1:8765/raf.html" key 36 wait 1200; }
  done; look 'rounds of everything'
done
hands key 13 cmd wait 500; sleep 20; look 'a tab closed, and 20 s of rest'; shot 'soak'; W1=$(pgrep -f -- 'hemo --cocoa' | head -1); sudo leaks $W1 2> /dev/null | grep -m3 'leaks for\|nodes malloced\|total leaked'; sudo footprint -p $W1 2> /dev/null | sed -n '1,22p' | cut -c1-120
hands key 12 cmd; sleep 8; pkill -f 'Google Chrome'; sleep 12; echo "  and once it has quit: WindowServer $(ps -o rss= -p $(pgrep -x WindowServer) | awk '{ printf "%.0f MB", $1 / 1024 }')"; rm -rf /tmp/m "$HOME/Library/Application Support/hemo" ~/Library/Caches/hemo; true
