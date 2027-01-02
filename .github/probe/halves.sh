#!/bin/bash
. .github/mac-tools.sh; set +u
printf 'x' > /tmp/words.txt; open -a TextEdit /tmp/words.txt; sleep 4; echo '<!doctype html><title>Start</title>' > site/start.html; echo '<!doctype html><title>The right page</title>' > site/right.html; echo '<!doctype html><title>The wrong page</title>' > site/half.html
try() { # NAME PROCESS
  events "set frontmost of process \"$2\" to true" > /dev/null; sleep 1; hands key 37 cmd wait 500 type '127.0.0.1:8765/ri' wait 500; events 'set frontmost of process "TextEdit" to true' > /dev/null; sleep 1.5
  events "set frontmost of process \"$2\" to true" > /dev/null; sleep 1; screencapture -x -t png out/halves-$1.png; hands type 'ght.html' wait 400 key 36 wait 2500; echo "  $1: $(events "tell process \"$2\" to get name of window 1")"
}
make_app; rm -rf "$HOME/Library/Application Support/hemo"; open $PWD/out/Hemoglobin.app; sleep 5; hands key 37 cmd wait 400 type "http://127.0.0.1:8765/start.html" key 36 wait 1500; try ours hemo
C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'; ("$C" --user-data-dir=/tmp/c --no-first-run --no-default-browser-check "http://127.0.0.1:8765/start.html" > /dev/null 2>&1 < /dev/null) & sleep 10; try chrome 'Google Chrome'; pkill -f 'Google Chrome'
open -a Safari "http://127.0.0.1:8765/start.html" & sleep 8; try safari Safari; pkill Safari; pkill -x TextEdit; true
