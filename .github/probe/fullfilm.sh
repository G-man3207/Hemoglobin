#!/bin/bash
. .github/mac-tools.sh; set +u; P=.github/probe; cp $P/fullfilm.html $P/film.mp4 site/; C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'
[ -f /tmp/trial.zip ] || { make_app; ditto -ck --keepParent out/Hemoglobin.app /tmp/trial.zip; rm -rf out/Hemoglobin.app; }; curl -fsSL -o /tmp/old.zip https://github.com/G-man3207/Hemoglobin/releases/download/v${OLD:-0.6.4}/Hemoglobin-macos-arm64.zip
said() { echo "  $which, $1: $(events "get name of $W" | sed 's/ — Hemoglobin//; s/ - Google Chrome//; s/ - Audio playing//')"; }
for round in 1 2; do for which in old trial chrome; do
  case $which in chrome) who='Google Chrome'; ("$C" --user-data-dir=/tmp/c-full --no-first-run --no-default-browser-check --disable-search-engine-choice-screen --autoplay-policy=no-user-gesture-required "http://127.0.0.1:8765/second.html" > /dev/null 2>&1 < /dev/null) & sleep 10;;
    *) who=hemo; rm -rf "$HOME/Library/Application Support/hemo" ~/Library/Caches/hemo /tmp/m; mkdir /tmp/m; ditto -xk /tmp/$which.zip /tmp/m; open /tmp/m/Hemoglobin.app; sleep 5;; esac
  W="window 1 of (first process whose name is \"$who\" and background only is false)"; events "set frontmost of process \"$who\" to true" > /dev/null; events "set position of $W to {25, 40}" > /dev/null; events "set size of $W to {900, 640}" > /dev/null; sleep 1
  hands key 37 cmd wait 400 type "http://127.0.0.1:8765/fullfilm.html" key 36 wait 3500; hands click 300 300 wait 300; events "get name of $W" | grep -q "^stands" && hands click 300 300 wait 300
  hands key 1 wait 4000; said 'plays for 4 s'; hands key 1 key 3 cmd ctrl wait 4000; said 'to the whole screen'; hands key 1 wait 4000; said 'there'; hands key 1 key 3 cmd ctrl wait 4000; said 'and back'
  hands key 1; for i in 1 2 3 4 5 6 7 8; do events "set size of $W to {$((900 - i * 30)), $((640 - i * 20))}" > /dev/null; done; sleep 2; said 'smaller in eight steps'
  read -r x y w h <<< "$(events "get {position, size} of $W" | tr -d ,)"; hands key 1 down $((x + w - 60)) $((y + 14)) wait 100 drag $((x + w + 200)) $((y + 160)) wait 100 drag $((x + w - 60)) $((y + 14)) wait 100 up $((x + w - 60)) $((y + 14)) wait 2000; said 'dragged about'
  case $which in chrome) pkill -f 'Google Chrome';; *) hands key 12 cmd;; esac; sleep 3
done; done; rm -rf /tmp/m "$HOME/Library/Application Support/hemo" ~/Library/Caches/hemo; true
