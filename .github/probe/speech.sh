#!/bin/bash
. .github/mac-tools.sh; set +u
P=.github/probe; clang -framework CoreAudio -framework CoreFoundation -o /tmp/hear $P/hear.c 2>&1 | grep error; clang -framework CoreAudio -framework CoreFoundation -o /tmp/use-sound $P/use-sound.c 2>&1 | grep error; swiftc -o /tmp/speaks $P/speaks.swift 2>&1 | grep error; make_app; A=$PWD/out/Hemoglobin.app; rm -rf "$HOME/Library/Application Support/hemo"
go() { hands key 37 cmd wait 300 type "$1" key 36 wait ${2:-1500}; }
W='menu 1 of menu item "Speech" of menu 1 of menu bar item "Edit" of menu bar 1'
cat > site/speech.html <<'PAGE'
<!doctype html><title>Speech</title><p id=a style="font: 30px system-ui">Five words are selected here.</p><p>Behind that is another sentence, which is only heard when somebody has the whole page read aloud, and it takes a good while longer than the first one.</p><input style="font: 20px system-ui; width: 500px" value="Some words in a field of the page">
PAGE
pick() { events "click menu item \"$1\" of $W of $US" | cut -c1-60; }
quiet() { [ "$(events "get enabled of menu item \"Stop Speaking\" of $W of $US")" = false ]; }
lasts() { local t=0; sleep 0.4; quiet && { echo "  WRONG $1: nobody speaks"; return; }; while ! quiet && [ $t -lt ${2:-60} ]; do sleep 0.3; t=$((t + 1)); done; echo "  $1: spoke for some $t rounds of half a second"; }
open $A; sleep 5; events "set position of window 1 of $US to {25, 40}" > /dev/null; events "set size of window 1 of $US to {973, 653}" > /dev/null; sleep 1; go http://127.0.0.1:8765/speech.html
echo "  the menu: $(events "tell $US to get name of every menu item of menu 1 of menu bar item \"Edit\" of menu bar 1" | sed 's/missing value/-/g')"; echo "  in it: $(events "get name of every menu item of $W of $US"), $(events "get enabled of every menu item of $W of $US")"
echo '--- What is selected'; hands click $(at 80 140) 3 wait 500; shot 'selected'; /tmp/speaks 'Start Speaking'; /tmp/speaks 'Start Speaking'
echo '--- The whole page'; hands click $(at 800 500) wait 500; /tmp/speaks 'Start Speaking' 30; /tmp/speaks 'Start Speaking' 30
echo '--- All of it selected'; hands key 0 cmd wait 500; /tmp/speaks 'Start Speaking' 30
(/tmp/speaks 'Start Speaking' 5 &) ; sleep 2; /tmp/speaks 'Stop Speaking' 1; sleep 3
echo '--- A field'; hands click $(at 200 238) wait 300 key 0 cmd wait 300; shot 'field'; /tmp/speaks 'Start Speaking'
echo '--- The dialog for a file'; hands key 31 cmd wait 2500 key 5 cmd shift wait 900 type 'some words' wait 300 key 0 cmd wait 300; /tmp/speaks 'Start Speaking' 6; shot 'dialog'; hands key 53 wait 500 key 53 wait 500
hands key 12 cmd wait 2500; echo "so many are left: $(pgrep hemo | wc -l)"; ls ~/Library/Logs/DiagnosticReports 2>/dev/null | grep -i hemo; rm -rf out/Hemoglobin.app; true
