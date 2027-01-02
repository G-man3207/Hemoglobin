#!/bin/bash
. .github/mac-tools.sh; set +u; P=.github/probe; swiftc -o /tmp/usage $P/usage.swift 2>&1 | grep error; cp $P/rest.html $P/raf.html site/; echo '<!doctype html><title>a caret</title><body style="font: 20px system-ui"><textarea rows=5 cols=40 autofocus>Some words</textarea><p>Nothing else.' > site/caret.html
[ -f /tmp/trial.zip ] || { make_app; ditto -ck --keepParent out/Hemoglobin.app /tmp/trial.zip; rm -rf out/Hemoglobin.app; }; curl -fsSL -o /tmp/old.zip https://github.com/G-man3207/Hemoglobin/releases/download/v${OLD:-0.6.4}/Hemoglobin-macos-arm64.zip
defaults write com.apple.universalaccess reduceMotion -bool false; killall cfprefsd 2> /dev/null; sleep 1
go() { hands key 37 cmd wait 400 type "$1" key 36 wait 2500; }
for scene in ${SCENES:-quiet scrolled spinner covered minimised hidden behind}; do for which in ${WHO:-old trial}; do
  if [ $which = chrome ]; then who='Google Chrome'; US="(first process whose name is \"$who\" and background only is false)"; ("/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" --user-data-dir=/tmp/c-rests --no-first-run --no-default-browser-check --disable-search-engine-choice-screen "http://127.0.0.1:8765/second.html" > /dev/null 2>&1 < /dev/null) & sleep 10
  else who=hemo; US='(first process whose name is "hemo" and background only is false)'; rm -rf "$HOME/Library/Application Support/hemo" ~/Library/Caches/hemo /tmp/m; mkdir /tmp/m; ditto -xk /tmp/$which.zip /tmp/m; open /tmp/m/Hemoglobin.app; sleep 5; fi; events "set position of window 1 of $US to {25, 40}" > /dev/null; events "set size of window 1 of $US to {973, 640}" > /dev/null
  case $scene in quiet) go "http://127.0.0.1:8765/rest.html?quiet";; scrolled) go "http://127.0.0.1:8765/index.html"; for i in 1 2 3 4 5 6; do hands wheel 0 -5; done;; caret) go "http://127.0.0.1:8765/caret.html";; *) go "http://127.0.0.1:8765/raf.html?css";; esac
  case $scene in covered) open -a TextEdit; sleep 2; events 'key code 45 using command down' > /dev/null; sleep 1; events 'tell process "TextEdit" to set position of window 1 to {0, 26}' > /dev/null; events 'tell process "TextEdit" to set size of window 1 to {1920, 1050}' > /dev/null;;
    minimised) events "set value of attribute \"AXMinimized\" of window 1 of $US to true" > /dev/null;; hidden) hands key 4 cmd;; behind) hands key 17 cmd wait 1500;; esac
  hands move 1 760; sleep ${WARM:-14}; echo "--- $scene, $which: $(events "get name of window 1 of $US" | cut -c1-60)"; [ $which = trial ] && screencapture -x -t jpg out/rests-$scene.jpg; /tmp/usage ${MEASURE:-15} "$who" | cut -c1-300
  pkill -x TextEdit; [ $which = chrome ] && pkill -f 'Google Chrome'; pkill -x hemo; sleep 2; pkill -9 -x hemo; sleep 1
done; done; rm -rf /tmp/m "$HOME/Library/Application Support/hemo" ~/Library/Caches/hemo; true
