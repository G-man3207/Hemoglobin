#!/bin/bash
. .github/mac-tools.sh; set +u; cp .github/probe/pastes.html site/; mkdir -p /tmp/one /tmp/more/folder; printf 'some words\n' > /tmp/more/notes.txt; printf 'inside\n' > /tmp/more/folder/deep.txt; cp /System/Library/CoreServices/DefaultDesktop.heic /tmp/more/ 2>/dev/null; screencapture -x -R 0,0,40,30 -t png /tmp/one/holiday.png; cp /tmp/one/holiday.png /tmp/more/
printf '{\\rtf1\\ansi{\\fonttbl\\f0 Helvetica;}\\f0\\fs24 plain \\b bold\\b0  end}' > /tmp/rich.rtf; [ -f hemo ] && make_app; C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'
for who in ours chrome safari; do
  case $who in ours) [ -d out/Hemoglobin.app ] || continue; p=hemo; rm -rf "$HOME/Library/Application Support/hemo"; open $PWD/out/Hemoglobin.app; sleep 5;; chrome) p='Google Chrome'; ("$C" --user-data-dir=/tmp/c-p --no-first-run --no-default-browser-check --disable-search-engine-choice-screen "http://127.0.0.1:8765/second.html" > /dev/null 2>&1 < /dev/null) & sleep 10;; safari) p=Safari; open -a Safari "http://127.0.0.1:8765/second.html"; sleep 8;; esac
  W="window 1 of (first process whose name is \"$p\" and background only is false)"; events "set position of $W to {25, 40}" > /dev/null; events "set size of $W to {900, 600}" > /dev/null
  for what in one more rich screen; do
    case $what in one|more) open /tmp/$what; sleep 2.5; hands key 0 cmd wait 500 key 8 cmd wait 700; [ $who = chrome ] && osascript -l JavaScript -e 'ObjC.import("AppKit"); "    on the clipboard: " + ObjC.deepUnwrap($.NSPasteboard.generalPasteboard.types).join(" ")'; hands key 13 cmd wait 500;; rich) open -a TextEdit /tmp/rich.rtf; sleep 3; hands key 0 cmd wait 300 key 8 cmd wait 500 key 13 cmd wait 500;; screen) screencapture -x -c -R 0,0,60,40; sleep 1;; esac
    events "set frontmost of process \"$p\" to true" > /dev/null; sleep 1; hands key 37 cmd wait 400 type "http://127.0.0.1:8765/pastes.html?$RANDOM" key 36 wait 2000; read -r x y w h <<< "$(events "get {position, size} of $W" | tr -d ,)"; hands click $((x + 200)) $((y + 190)) wait 500 key 9 cmd wait 1800; echo "  $who, $what: $(events "get name of $W" | sed 's/ — Hemoglobin//; s/ - Google Chrome//')"
  done; screencapture -x -t jpg out/pastes-$who.jpg
  case $who in ours) hands key 12 cmd;; chrome) pkill -f 'Google Chrome';; safari) pkill Safari;; esac; sleep 3
done; pkill -x TextEdit; true
