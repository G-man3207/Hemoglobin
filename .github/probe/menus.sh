#!/bin/bash
. .github/mac-tools.sh; set +u
look() { # PROCESS NAME
  events "set frontmost of process \"$1\" to true" > /dev/null; sleep 1.5
  local k n; n=$(events "tell process \"$1\" to get count of menu bar items of menu bar 1"); echo "$1: $n menus: $(events "tell process \"$1\" to get name of every menu bar item of menu bar 1")"
  for k in $(seq 2 "$n"); do read -r x y w h <<< "$(events "tell process \"$1\" to get {position, size} of menu bar item $k of menu bar 1" | tr -d ,)"; hands move $((x + w / 2)) $((y + 10)) wait 100 press $((x + w / 2)) $((y + 10)) wait 900; screencapture -x -t png "out/$2-$k.png"; hands key 53 wait 400; done
}
echo '<!doctype html><title>Page</title><p>Page' > site/menu.html
make_app; rm -rf "$HOME/Library/Application Support/hemo"; open $PWD/out/Hemoglobin.app; sleep 5; hands key 37 cmd wait 400 type "http://127.0.0.1:8765/menu.html" key 36 wait 1500; look hemo ours
open -a Safari "http://127.0.0.1:8765/menu.html" & sleep 9; look Safari safari; pkill Safari
C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'; ("$C" --user-data-dir=/tmp/c --no-first-run --no-default-browser-check "http://127.0.0.1:8765/menu.html" > /dev/null 2>&1 < /dev/null) & sleep 10; look 'Google Chrome' chrome; pkill -f 'Google Chrome'; ls out | wc -l; true
