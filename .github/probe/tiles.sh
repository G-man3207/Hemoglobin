#!/bin/bash
. .github/mac-tools.sh; set +u; C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'
echo "<!doctype html><title>x</title><style>body { margin: 0; background: linear-gradient(90deg, #fc9, #9cf) } b { position: fixed; right: 4px; bottom: 4px }</style><h1>tiles</h1><b>the corner</b><script>setInterval(() => document.title = innerWidth + 'x' + innerHeight, 100)</script>" > site/tiles.html
[ -f /tmp/trial.zip ] || [ ! -f hemo ] || { make_app; ditto -ck --keepParent out/Hemoglobin.app /tmp/trial.zip; rm -rf out/Hemoglobin.app; }; case " ${WHO:-old} " in *' old '*) curl -fsSL -o /tmp/old.zip https://github.com/G-man3207/Hemoglobin/releases/download/v${OLD:-0.6.6}/Hemoglobin-macos-arm64.zip;; esac
frame() { echo "    $1: $(events "get {position, size} of window 1 of $W" | tr -d ,), page $(events "get name of window 1 of $W" | sed 's/ — Hemoglobin//; s/ - Google Chrome//')"; }
back() { events "set position of window 1 of $W to {180, 110}" > /dev/null; events "set size of window 1 of $W to {800, 520}" > /dev/null; sleep 0.8; }
grip() { read -r x y w h <<< "$(events "get {position, size} of window 1 of $W" | tr -d ,)"; case $which in chrome) echo $((x + w - 120)) $((y + 14));; safari) echo $((x + 200)) $((y + 14));; *) echo $((x + 600)) $((y + 12));; esac; }
for which in ${WHO:-old trial chrome safari}; do case $which in chrome|safari) ;; *) [ -f /tmp/$which.zip ] || continue;; esac; echo "  $which"
  case $which in chrome) W='process "Google Chrome"'; ("$C" --user-data-dir=/tmp/c-tiles --no-first-run --no-default-browser-check --disable-search-engine-choice-screen http://127.0.0.1:8765/tiles.html > /dev/null 2>&1 < /dev/null) & sleep 10;; safari) W='process "Safari"'; open -a Safari http://127.0.0.1:8765/tiles.html; sleep 8;;
    *) W=$US; rm -rf "$HOME/Library/Application Support/hemo" /tmp/m; mkdir /tmp/m; ditto -xk /tmp/$which.zip /tmp/m; open /tmp/m/Hemoglobin.app; sleep 5; hands key 37 cmd wait 300 type http://127.0.0.1:8765/tiles.html key 36 wait 1500;; esac
  events "set frontmost of $W to true" > /dev/null; sleep 0.5; back; frame 'at first'; M="menu 1 of menu bar item \"Window\" of menu bar 1 of $W"
  echo "    menu Window: $(events "get name of every menu item of $M" | sed 's/missing value/-/g')"; echo "    Move & Resize: $(events "get name of every menu item of menu 1 of menu item \"Move & Resize\" of $M" | sed 's/missing value/-/g')"
  for i in Fill Center; do back; events "click menu item \"$i\" of $M" > /dev/null; sleep 1.5; frame "$i"; done
  for i in Left Right Top 'Bottom Right'; do back; events "click menu item \"$i\" of menu 1 of menu item \"Move & Resize\" of $M" > /dev/null; sleep 1.5; frame "Move & Resize, $i"; [ "$i" = Left ] && shot "$which-left"; done
  events "click menu item \"Return to Previous Size\" of menu 1 of menu item \"Move & Resize\" of $M" > /dev/null; sleep 1.5; frame 'Return to Previous Size'
  for to in '1 400 left' '500 1 above' '1023 760 corner'; do read -r tx ty name <<< "$to"; back; read -r gx gy <<< "$(grip)"; hands move $gx $gy wait 300 down $gx $gy wait 200 drag $tx $ty wait 1200; shot "$which-drag-$name"; hands up $tx $ty wait 1500; frame "dragged to $name"; done
  back; events "click menu item \"Left\" of menu 1 of menu item \"Move & Resize\" of $M" > /dev/null; sleep 1.5; read -r x y w h <<< "$(events "get {position, size} of window 1 of $W" | tr -d ,)"; hands move $((x + w - 100)) $((y + 12)) wait 300 down $((x + w - 100)) $((y + 12)) wait 200 drag $((x + w + 100)) $((y + 160)) wait 500 up $((x + w + 100)) $((y + 160)) wait 1500; frame 'pulled away again'
  back; read -r gx gy <<< "$(grip)"; hands click $gx $gy 2 wait 2000; frame 'two clicks on the bar'; shot "$which-end"
  case $which in chrome) pkill -f 'Google Chrome';; safari) pkill Safari;; *) pkill -x hemo;; esac; sleep 2
done; rm -rf /tmp/m "$HOME/Library/Application Support/hemo" ~/Library/Caches/hemo; true
