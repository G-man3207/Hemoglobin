#!/bin/bash
. .github/mac-tools.sh; set +u; C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'
echo "<!doctype html><title>x</title><style>body { margin: 0; background: linear-gradient(90deg, #fc9, #9cf) }</style><h1>tiles</h1><script>setInterval(() => document.title = innerWidth + 'x' + innerHeight, 100)</script>" > site/tiles.html
[ -f /tmp/trial.zip ] || [ ! -f hemo ] || { make_app; ditto -ck --keepParent out/Hemoglobin.app /tmp/trial.zip; rm -rf out/Hemoglobin.app; }; case " ${WHO:-old} " in *' old '*) curl -fsSL -o /tmp/old.zip https://github.com/G-man3207/Hemoglobin/releases/download/v${OLD:-0.6.6}/Hemoglobin-macos-arm64.zip;; esac
frame() { echo "    $1: $(events "get size of window 1 of $W"), at $(events "get position of window 1 of $W")"; }
back() { events "set position of window 1 of $W to {180, 110}" > /dev/null; events "set size of window 1 of $W to {800, 520}" > /dev/null; sleep 0.8; }
pull() { local s="move $1 $2 wait 300 down $1 $2 wait 150" i; for i in $(seq $5); do s="$s drag $(($1 + $3 * i / $5)) $(($2 + $4 * i / $5)) wait 16"; done; hands $s wait ${6:-300} up $(($1 + $3)) $(($2 + $4)) wait 1500; }
for which in ${WHO:-old trial chrome}; do case $which in chrome) ;; *) [ -f /tmp/$which.zip ] || continue;; esac; echo "  $which"
  case $which in chrome) W='process "Google Chrome"'; ("$C" --user-data-dir=/tmp/c-tiles --no-first-run --no-default-browser-check --disable-search-engine-choice-screen http://127.0.0.1:8765/tiles.html > /dev/null 2>&1 < /dev/null) & sleep 10;;
    *) W=$US; rm -rf "$HOME/Library/Application Support/hemo" /tmp/m; mkdir /tmp/m; ditto -xk /tmp/$which.zip /tmp/m; open /tmp/m/Hemoglobin.app; sleep 5; hands key 37 cmd wait 300 type http://127.0.0.1:8765/tiles.html key 36 wait 1500;; esac
  events "set frontmost of $W to true" > /dev/null; sleep 0.5; M="menu 1 of menu item \"Move & Resize\" of menu 1 of menu bar item \"Window\" of menu bar 1 of $W"
  for i in 1 2 3; do back; events "click menu item \"Left\" of $M" > /dev/null; sleep 1.5; frame "$i, at the left by the menu"; read -r x y w h <<< "$(events "get {position, size} of window 1 of $W" | tr -d ,)"; [ $i = 3 ] && at=$((x + w - 90)) || at=$((x + w - 110)); pull $at $((y + 12)) 200 160 40; frame "$i, pulled away"; [ $i = 1 ] && shot "$which-pulled"; done
  back; read -r x y w h <<< "$(events "get {position, size} of window 1 of $W" | tr -d ,)"; pull $((x + w - 120)) $((y + 12)) $((3 - x - w + 120)) 200 60 1500; frame 'dragged to the left edge'; shot "$which-edge"
  read -r x y w h <<< "$(events "get {position, size} of window 1 of $W" | tr -d ,)"; pull $((x + w - 110)) $((y + 12)) 200 160 40; frame 'and pulled away'
  case $which in chrome) pkill -f 'Google Chrome';; *) pkill -x hemo;; esac; sleep 2
done; rm -rf /tmp/m "$HOME/Library/Application Support/hemo" ~/Library/Caches/hemo; true
