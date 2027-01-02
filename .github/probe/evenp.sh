#!/bin/bash
. .github/mac-tools.sh; set +u; P=.github/probe
cp $P/evenp.html site/; cc -O2 -fobjc-arc -framework Cocoa -framework ScreenCaptureKit -framework CoreMedia -framework CoreVideo -o /tmp/xrows $P/xrows.m 2>&1 | grep error; make_app
defaults write com.apple.universalaccess reduceMotion -bool false; killall cfprefsd 2> /dev/null; sleep 1; C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'
for which in ours chrome; do
  case $which in chrome) who='Google Chrome'; ("$C" --user-data-dir=/tmp/c --no-first-run --no-default-browser-check --disable-search-engine-choice-screen "http://127.0.0.1:8765/second.html" > /dev/null 2>&1 < /dev/null) & sleep 10;; *) who=hemo; rm -rf "$HOME/Library/Application Support/hemo"; open $PWD/out/Hemoglobin.app; sleep 5;; esac
  W="window 1 of (first process whose name is \"$who\" and background only is false)"; events "set frontmost of process \"$who\" to true" > /dev/null; events "set position of $W to {25, 40}" > /dev/null; events "set size of $W to {973, 640}" > /dev/null; sleep 1
  for kind in text cards canvas smooth; do for how in 'steady 10 8.333' 'wheel 3 100'; do
    hands key 37 cmd wait 400 type "http://127.0.0.1:8765/evenp.html?kind=$kind" key 36 wait 2500; read -r x y w h <<< "$(events "get {position, size} of $W" | tr -d ,)"
    /tmp/xrows /tmp/rows.bin $x $((y + 150)) $((h - 175)) 32 5 $how 2>&1 | grep -v "pictures$"; sleep 0.6; echo "  $which, $how: $(events "get name of $W" | sed 's/ — Hemoglobin//; s/ - Google Chrome//')"
  done; done
  case $which in chrome) pkill -f 'Google Chrome';; *) hands key 12 cmd;; esac; sleep 3
done; true
