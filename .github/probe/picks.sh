#!/bin/bash
. .github/mac-tools.sh; set +u; P=.github/probe; cp $P/picks.html site/; printf 'x' > /tmp/words.txt
C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'; [ -f hemo ] && make_app
look() { # NAME PROCESS
  local W="window 1 of (first process whose name is \"$2\" and background only is false)"; events "set frontmost of process \"$2\" to true" > /dev/null; sleep 1.5; read -r x y w h <<< "$(events "get {position, size} of $W" | tr -d ,)"
  screencapture -x -t png "out/$1.png"; echo "--- $1: $(events "get name of $W"), the page begins at $(python3 $P/picks.py "out/$1.png" $x $y top)"; python3 $P/picks.py "out/$1.png" $x $y
}
all() { # NAME
  for who in ours chrome safari; do
    case $who in
      ours) [ -d out/Hemoglobin.app ] || continue; p=hemo; rm -rf "$HOME/Library/Application Support/hemo"; open $PWD/out/Hemoglobin.app; sleep 5; hands key 37 cmd wait 400 type "http://127.0.0.1:8765/picks.html" key 36 wait 2000;;
      chrome) p='Google Chrome'; ("$C" --user-data-dir=/tmp/c-$1 --no-first-run --no-default-browser-check --disable-search-engine-choice-screen "http://127.0.0.1:8765/picks.html" > /dev/null 2>&1 < /dev/null) & sleep 10;;
      safari) p=Safari; open -a Safari "http://127.0.0.1:8765/picks.html"; sleep 8;;
    esac
    events "set position of window 1 of (first process whose name is \"$p\" and background only is false) to {25, 40}" > /dev/null; events "set size of window 1 of (first process whose name is \"$p\" and background only is false) to {900, 640}" > /dev/null; sleep 1
    look "$1-$who-front" "$p"
    if [ "$1" = light ] || [ "$1" = dark ]; then open -a TextEdit /tmp/words.txt; sleep 3; events 'tell process "TextEdit" to set position of window 1 to {500, 420}' > /dev/null; sleep 1; read -r x y w h <<< "$(events "get {position, size} of window 1 of (first process whose name is \"$p\" and background only is false)" | tr -d ,)"; screencapture -x -t png "out/$1-$who-behind.png"; echo "--- $1-$who-behind"; python3 $P/picks.py "out/$1-$who-behind.png" $x $y; pkill -x TextEdit; fi
    case $who in ours) hands key 12 cmd wait 1500; pkill -x hemo && echo '    ours was still there';; chrome) pkill -f 'Google Chrome';; safari) pkill Safari;; esac; sleep 3
  done
}
dark() { events "tell appearance preferences to set dark mode to $1"; sleep 2; }
all light; dark true; all dark; dark false
defaults write -g AppleAccentColor -int 6; defaults write -g AppleHighlightColor -string "1.000000 0.749020 0.823529 Pink"; killall cfprefsd; sleep 2; all pink
told() { osascript -l JavaScript -e 'ObjC.import("Cocoa"); for (const n of ["AppleColorPreferencesChangedNotification", "AppleAquaColorVariantChanged"]) $.NSDistributedNotificationCenter.defaultCenter.postNotificationNameObjectUserInfoDeliverImmediately(n, $(), $(), true)' > /dev/null; sleep 2; }
rm -rf "$HOME/Library/Application Support/hemo"; open $PWD/out/Hemoglobin.app; sleep 5; hands key 37 cmd wait 400 type "http://127.0.0.1:8765/picks.html" key 36 wait 2000; events "set position of window 1 of (first process whose name is \"hemo\" and background only is false) to {25, 40}" > /dev/null; events "set size of window 1 of (first process whose name is \"hemo\" and background only is false) to {900, 640}" > /dev/null; sleep 1; look 'live-pink' hemo
defaults write -g AppleAccentColor -int 3; defaults write -g AppleHighlightColor -string "0.752941 0.964706 0.678431 Green"; killall cfprefsd; sleep 1; told; look 'live-green' hemo; defaults delete -g AppleAccentColor; defaults delete -g AppleHighlightColor; killall cfprefsd; sleep 1; told; look 'live-blue-again' hemo; hands key 12 cmd; true
