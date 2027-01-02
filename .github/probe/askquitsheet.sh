#!/bin/bash
echo "=== quitsheet"; sw_vers | tail -2; mkdir -p out; hands() { osascript -l JavaScript .github/mac-hands.js "$@"; }; ev() { osascript -e "tell application \"System Events\" to $1" 2>&1; }
(cd /tmp && echo '<!doctype html><title>page</title>hello' > page.html && python3 -m http.server 8799 > /dev/null 2>&1 &)
look() { sleep 1; screencapture -x "out/$1.png"; echo "  $1: sheets $(ev "count sheets of window 1 of process \"$2\"" | cut -c1-60), running: $(pgrep -x "$2" | wc -l | tr -d ' '), Quit in the menu: $(ev "get enabled of (first menu item of menu 1 of menu bar item 2 of menu bar 1 of process \"$2\" whose name begins with \"Quit\")" | cut -c1-60)"; }
open -a TextEdit; sleep 3; hands key 45 cmd wait 1200 type hello wait 400 key 1 cmd wait 1800; look textedit-panel TextEdit; hands key 12 cmd wait 2500; look textedit-after TextEdit; pkill -x TextEdit
open -a Safari http://127.0.0.1:8799/page.html; sleep 7; hands key 1 cmd wait 2500; look safari-panel Safari; hands key 12 cmd wait 2500; look safari-after Safari; pkill -x Safari
C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'; if [ -x "$C" ]; then ("$C" --user-data-dir=/tmp/c-quit --no-first-run --no-default-browser-check --disable-search-engine-choice-screen http://127.0.0.1:8799/page.html > /dev/null 2>&1 < /dev/null &) ; sleep 10; hands key 1 cmd wait 2500; look chrome-panel 'Google Chrome'; hands key 12 cmd wait 2500; look chrome-after 'Google Chrome'; pkill -f 'Google Chrome'; fi
echo "=== quitsheet ended: 0"
