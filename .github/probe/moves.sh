#!/bin/bash
. .github/mac-tools.sh; set +u; P=.github/probe; swiftc -o /tmp/costs $P/costs.swift 2>&1 | grep error; cp $P/raf.html $P/film.mp4 site/; C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'
[ -f /tmp/trial.zip ] || { make_app; ditto -ck --keepParent out/Hemoglobin.app /tmp/trial.zip; rm -rf out/Hemoglobin.app; }; curl -fsSL -o /tmp/old.zip https://github.com/G-man3207/Hemoglobin/releases/download/v${OLD:-0.6.4}/Hemoglobin-macos-arm64.zip
defaults write com.apple.universalaccess reduceMotion -bool false; killall cfprefsd 2> /dev/null; sleep 1; echo "while nobody does anything:"; sudo /tmp/costs 10
for round in ${ROUNDS:-1 2}; do for which in old trial chrome; do
  case $which in chrome) who='Google Chrome'; ("$C" --user-data-dir=/tmp/c-moves --no-first-run --no-default-browser-check --disable-search-engine-choice-screen "http://127.0.0.1:8765/second.html" > /dev/null 2>&1 < /dev/null) & sleep 10;;
    *) who=hemo; rm -rf "$HOME/Library/Application Support/hemo" ~/Library/Caches/hemo /tmp/m; mkdir /tmp/m; ditto -xk /tmp/$which.zip /tmp/m; open /tmp/m/Hemoglobin.app; sleep 5;; esac
  W="window 1 of (first process whose name is \"$who\" and background only is false)"; events "set frontmost of process \"$who\" to true" > /dev/null; events "set position of $W to {25, 40}" > /dev/null; events "set size of $W to {1100, 700}" > /dev/null; sleep 1
  for kind in css "" film; do hands key 37 cmd wait 400 type "http://127.0.0.1:8765/raf.html?$kind" key 36 wait 800 move 1 760 wait 6000; echo "--- $round, $which, ${kind:-script}: $(events "get name of $W" | sed 's/ — Hemoglobin//; s/ - Google Chrome//')"; sudo /tmp/costs 12
    [ "$round $which $kind" = "1 trial css" ] && { for p in $(pgrep -x hemo); do k=$(ps -o args= -p $p | grep -o -- '--cocoa\|--page\|--films' | head -1); sudo sample $p 6 1 -mayDie -file out/spin-${k#--}-$p.txt > /dev/null 2>&1 & done; sleep 16; }; done
  case $which in chrome) pkill -f 'Google Chrome';; *) hands key 12 cmd;; esac; sleep 3
done; done; rm -rf /tmp/m "$HOME/Library/Application Support/hemo" ~/Library/Caches/hemo; true
