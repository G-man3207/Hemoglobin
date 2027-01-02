#!/bin/bash
. .github/mac-tools.sh; set +u
for i in 1 2 3; do echo "<!doctype html><title>Page $i with a rather long name that no tab has room for</title><p title='words of the page' style='font: 40px system-ui; margin: 60px'>Page $i"; done > /dev/null
for i in 1 2 3; do echo "<!doctype html><title>Page $i with a rather long name that no tab has room for</title><p title='words of the page' style='font: 40px system-ui; margin: 60px'>Page $i" > site/tip$i.html; done
printf 'x' > /tmp/words.txt; open -a TextEdit /tmp/words.txt; sleep 4; events 'tell process "TextEdit" to set position of window 1 to {560, 470}' > /dev/null; events 'tell process "TextEdit" to set size of window 1 to {400, 220}' > /dev/null
U=http://127.0.0.1:8765
try() { # NAME PROCESS X Y: a place on a tab
  events "set frontmost of process \"$2\" to true" > /dev/null; sleep 1; events "tell process \"$2\" to set position of window 1 to {25, 40}" > /dev/null; events "tell process \"$2\" to set size of window 1 to {900, 560}" > /dev/null; sleep 1
  hands move $3 $(($4 + 200)) wait 200 move $3 $(($4 + 2)) wait 100 move $(($3 + 1)) $4 wait 2500; screencapture -C -x out/$1-1.png
  events 'set frontmost of process "TextEdit" to true' > /dev/null; sleep 2; screencapture -C -x out/$1-2.png
  hands move $(($3 + 4)) $4 wait 100 move $(($3 + 7)) $4 wait 2500; screencapture -C -x out/$1-3.png
  hands move 300 300 wait 100 move 160 210 wait 100 move 165 212 wait 2500; screencapture -C -x out/$1-4.png
  events "set frontmost of process \"$2\" to true" > /dev/null; sleep 1; hands move $3 $4 wait 2200; screencapture -C -x out/$1-5.png
}
make_app; rm -rf "$HOME/Library/Application Support/hemo"; open $PWD/out/Hemoglobin.app; sleep 5; for i in 1 2 3; do hands key 17 cmd wait 500 type "$U/tip$i.html" key 36 wait 1500; done; try ours hemo 380 60
C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'; ("$C" --user-data-dir=/tmp/c --no-first-run --no-default-browser-check "$U/tip1.html" "$U/tip2.html" "$U/tip3.html" > /dev/null 2>&1 < /dev/null) & sleep 10; try chrome 'Google Chrome' 380 60; pkill -f 'Google Chrome'
open -a Safari "$U/tip1.html" & sleep 8; open -a Safari "$U/tip2.html"; sleep 3; events 'set frontmost of process "Safari" to true' > /dev/null; hands key 17 cmd wait 1200 type "$U/tip3.html" key 36 wait 2500; try safari Safari 380 110; pkill Safari; pkill -x TextEdit; ls out; true
