#!/bin/bash
. .github/mac-tools.sh
W=${WHICH:-0.4.3}; A=~/Applications/Hemoglobin.app; mkdir -p ~/Applications; rm -rf $A "$HOME/Library/Application Support/hemo"
if [ "$W" = trial ]; then cp /tmp/trial.zip /tmp/w.zip; else curl -fsSL -o /tmp/w.zip https://github.com/G-man3207/Hemoglobin/releases/download/v$W/Hemoglobin-macos-arm64.zip; fi; ditto -xk /tmp/w.zip ~/Applications; $A/Contents/MacOS/hemo --version
for i in 1 2 3 4; do echo "<!doctype html><title>Page $i</title><body style='margin: 0; background: hsl($((i * 80)) 60% 80%)'><h1>Page $i</h1><input id=f value='a field' style='position: absolute; left: 40px; top: 100px; width: 300px; height: 40px'>" > site/p$i.html; done
now() { events "get name of window 1 of $US" | sed 's/ — Hemoglobin//; s/^Page //'; }
good=0; all=0
is() { local where=$1 from=$2 to=$3; shift 3; hands key $((17 + from)) cmd wait 500; local a=$(now); eval "$BEFORE"; hands "$@" wait 500; local b=$(now); all=$((all + 1)); if [ "$a" = "$from" ] && [ "$b" = "$to" ]; then good=$((good + 1)); else echo "  WRONG: $where: from $a to $b, not from $from to $to"; shot "wrong-$all"; fi; }
round() { # NAME, what comes before the key
  BEFORE=$2
  is "$1, next" 2 3 key 48 ctrl; is "$1, before" 2 1 key 48 ctrl shift; is "$1, around the end" 4 1 key 48 ctrl; is "$1, around the beginning" 1 4 key 48 ctrl shift
  is "$1, twice" 1 3 key 48 ctrl wait 150 key 48 ctrl; is "$1, four times quickly" 2 2 key 48 ctrl key 48 ctrl key 48 ctrl key 48 ctrl
  echo "$1: $good of $all right so far"
}
open $A; sleep 5; hands key 37 cmd wait 300 type http://127.0.0.1:8765/p1.html key 36 wait 1200; for i in 2 3 4; do hands key 17 cmd wait 500 key 37 cmd wait 200 type "http://127.0.0.1:8765/p$i.html" key 36 wait 1200; done; shot 'four-tabs'
echo "the menu: $(events "tell $US to get {name, value of attribute \"AXMenuItemCmdChar\", value of attribute \"AXMenuItemCmdModifiers\"} of every menu item of menu 1 of menu bar item \"Window\" of menu bar 1" | cut -c1-500)"
sides() {
  round "$1, nothing before" ''
  round "$1, a click into the page" 'hands click $(at 600 400) wait 300'
  round "$1, a field of the page" 'hands click $(at '"$2"') wait 300'
  round "$1, the address bar" 'hands key 37 cmd wait 300'
  round "$1, words in the address bar" 'hands key 37 cmd wait 200 type abc wait 300'
}
sides 'on top' '150 200'
BEFORE=''; hands click $(at 200 18) wait 500; echo "after a click on the first tab: $(now)"; hands key 48 ctrl wait 500; echo "  Control+Tab: $(now)"; hands key 48 ctrl shift wait 500; echo "  and back: $(now)"
round 'the find bar is open' 'hands key 3 cmd wait 300'; hands key 53 wait 300
hands key 3 cmd ctrl wait 2500; round 'a whole screen' ''; round 'a whole screen, the address bar' 'hands key 37 cmd wait 300'; hands key 53 wait 200 key 3 cmd ctrl wait 2500
hands key 1 cmd shift wait 1500; shot 'at-the-side'; sides 'at the side' '400 120'
echo "IN ALL $good of $all are right on macOS $(sw_vers -productVersion)"
hands key 12 cmd wait 2000; rm -rf $A
