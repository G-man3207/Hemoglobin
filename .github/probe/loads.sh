#!/bin/bash
. .github/mac-tools.sh; set +u; P=.github/probe; C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'; python3 $P/loads.py & slow=$!; trap 'kill $slow $server; pkill hemo' EXIT
cc -O2 -fobjc-arc -framework Foundation -o /tmp/loads $P/loads.m 2>&1 | grep -A3 error; mkdir -p ~/Downloads
[ -f /tmp/trial.zip ] || [ ! -f hemo ] || { make_app; ditto -ck --keepParent out/Hemoglobin.app /tmp/trial.zip; rm -rf out/Hemoglobin.app; }; [ "$OLD" = none ] || curl -fsSL -o /tmp/old.zip https://github.com/G-man3207/Hemoglobin/releases/download/v${OLD:-0.6.5}/Hemoglobin-macos-arm64.zip
awake() { echo "    $1: $(pmset -g assertions | grep -E 'pid [0-9]+\(' | grep -v -i 'powerd\|caffeinate' | sed 's/^ *//' | cut -c1-190 | tr '\n' ';')"; }
echo "  nobody runs"; awake 'kept awake by'
for which in ${WHO:-old trial chrome safari}; do
  case $which in chrome) who='Google Chrome'; ("$C" --user-data-dir=/tmp/c-loads --no-first-run --no-default-browser-check --disable-search-engine-choice-screen "http://127.0.0.1:8765/second.html" > /dev/null 2>&1 < /dev/null) & sleep 10;; safari) who=Safari; open -a Safari "http://127.0.0.1:8765/second.html"; sleep 8;;
    *) [ -f /tmp/$which.zip ] || continue; who=hemo; rm -rf "$HOME/Library/Application Support/hemo" ~/Library/Caches/hemo /tmp/m; mkdir /tmp/m; ditto -xk /tmp/$which.zip /tmp/m; open /tmp/m/Hemoglobin.app; sleep 5;; esac
  P1="(first process whose name is \"$who\" and background only is false)"; W="window 1 of $P1"; events "set frontmost of process \"$who\" to true" > /dev/null; events "set position of $W to {5, 30}" > /dev/null; events "set size of $W to {600, 500}" > /dev/null; sleep 1
  echo "  $which"; awake 'before'; rm -f ~/Downloads/*.bin*; /tmp/loads 75 & hears=$!
  hands key 37 cmd wait 400 type "http://127.0.0.1:8766/$which.bin" key 36 wait 2500; [ $which = safari ] && { screencapture -x -t jpg out/safari-asks.jpg; for b in Allow; do events "click button \"$b\" of sheet 1 of $W" | grep '^button'; events "click button \"$b\" of group 1 of sheet 1 of $W" | grep '^button'; done; }
  open -g ~/Downloads; sleep 1; osascript -e 'tell application "Finder"' -e 'set bounds of window 1 to {610, 60, 1020, 500}' -e 'set current view of window 1 to icon view' -e 'end tell' > /dev/null 2>&1; sleep 6; awake 'while it comes'; ls -la ~/Downloads | grep bin; screencapture -x out/loads-$which.png
  pid=$(pgrep -x "$who" | head -1); hands key 4 cmd wait 1000; sleep 20; echo "    hidden: $(sudo taskinfo $pid 2>/dev/null | grep -i -E 'nap|suppress|role|darwin|latency|throughput' | tr -s ' \t' ' ' | tr '\n' ';' | cut -c1-600)"; awake 'and hidden'
  wait $hears; awake 'after it'; ls -la ~/Downloads | grep bin | cut -c1-100
  events "set frontmost of process \"$who\" to true" > /dev/null; sleep 1; hands key 37 cmd wait 400 type "http://127.0.0.1:8766/nap" key 36 wait 3000 key 4 cmd wait 500; sleep 45; echo "    hidden with nothing to do: $(sudo taskinfo $pid 2>/dev/null | grep -i -E 'nap|suppress|role|darwin|latency|throughput' | tr -s ' \t' ' ' | tr '\n' ';' | cut -c1-600)"
  events "set visible of process \"$who\" to true" > /dev/null; events "set frontmost of process \"$who\" to true" > /dev/null; sleep 2; echo "    hidden for 45 s: $(events "get name of $W" | sed 's/ — Hemoglobin//; s/ - Google Chrome//')"
  case $which in chrome) pkill -f 'Google Chrome';; safari) pkill Safari;; *) hands key 12 cmd;; esac; sleep 3
done; rm -rf /tmp/m "$HOME/Library/Application Support/hemo" ~/Library/Caches/hemo ~/Downloads/*.bin*; true
