#!/bin/bash
. .github/mac-tools.sh; set +u; H="$HOME/Library/Application Support/hemo"; U=http://127.0.0.1:8765; A=/tmp/m/Hemoglobin.app; swiftc -o /tmp/things .github/mac-things.swift 2>&1 | grep error
cat > site/links.html <<'PAGE'
<!doctype html><html lang=en><meta charset=utf-8><title>Links</title><body style="font: 40px system-ui"><h1 id=h></h1>
<script>
const n = location.search.slice(1); h.textContent = `Link ${n}`
const note = () => { localStorage['l' + n] = (document.visibilityState === 'visible' ? 'v' : 'h') + (document.hasFocus() ? 'f' : '') }
const show = () => { note(); document.title = 'Links: ' + n + ' | ' + Object.keys(localStorage).filter(k => k[0] === 'l').sort((a, b) => a.slice(1) - b.slice(1)).map(k => k.slice(1) + localStorage[k]).join(' ') }
for (const t of ['visibilitychange', 'pagehide']) addEventListener(t, note, true); for (const t of ['focus', 'blur']) addEventListener(t, show)
addEventListener('pagehide', () => localStorage.removeItem('l' + n)); setInterval(show, 300); show()
</script>
PAGE
front() { events 'get name of first process whose frontmost is true'; }
look() { sleep ${2:-3}; echo "    $1: in front is $(front) | $(events "get name of window 1 of $W1" | grep -o 'Links: .*\|.*rror.*' | sed 's/ — Hemoglobin.*//; s/ - Google Chrome.*//' | cut -c1-160) | windows: $(events "count of windows of $W1" | tail -1), hidden: $(events "get visible of $W1" | sed 's/true/no/; s/false/yes/' | tail -1 | cut -c1-20)"; }
away() { open -a TextEdit; sleep 2; events 'set frontmost of process "TextEdit" to true' > /dev/null; sleep 1; }
over() { case $w in safari) pkill -x Safari;; chrome) pkill -f 'Google Chrome';; *) events "set frontmost of $W1 to true" > /dev/null; hands key 12 cmd wait 1500; pkill -x hemo;; esac; sleep 2; }
fresh() { case $w in safari) W1='process "Safari"'; APP=Safari;; chrome) W1='process "Google Chrome"'; APP='Google Chrome'; rm -rf /tmp/c-li;; *) W1=$US; APP=$A; rm -rf /tmp/m "$H"; mkdir /tmp/m; ditto -xk /tmp/$w.zip /tmp/m;; esac; }
start() { local how=$1; shift; if [ $w = chrome ]; then open $how -a "$APP" --args --user-data-dir=/tmp/c-li --no-first-run --no-default-browser-check --disable-search-engine-choice-screen "$@"; elif [ $# = 0 ]; then open $how -a "$APP"; else open $how -a "$APP" "$@"; fi; }
echo 'a text' > /tmp/a.txt; open -a TextEdit /tmp/a.txt; sleep 4; P=${PARTS:-links dock}
case " $P " in *' links '*) for w in ${WHO:-trial safari chrome}; do case $w in safari|chrome) ;; *) [ -f /tmp/$w.zip ] || continue;; esac; fresh; echo "  $w"
  start '' "$U/links.html?1"; look 'it is open' 8
  away; open -g -a "$APP" "$U/links.html?2"; look 'a link without coming along (-g)'; shot "$w-behind"
  open -g -a "$APP" "$U/links.html?3" "$U/links.html?4" "$U/links.html?5"; look 'three more like that'
  open -a "$APP" "$U/links.html?6"; look 'a usual one'; away
  open -a "$APP" $(for i in $(seq 7 18); do echo "$U/links.html?$i"; done); look 'twelve at once' 7; shot "$w-twelve"; over
  away; start -g "$U/links.html?31"; look 'a start with a link, without coming along' 9; shot "$w-start-behind"; events "set frontmost of $W1 to true" > /dev/null; look 'and brought to the front'; over
  away; start -j; look 'a hidden start' 8; shot "$w-start-hidden"; open -a "$APP"; look 'opened once more'; shot "$w-start-shown"; over; done;; esac
zoomed() { local x y w1 h1; events "set position of window 1 of $W1 to {300, 200}" > /dev/null; events "set size of window 1 of $W1 to {600, 420}" > /dev/null; events "set frontmost of $W1 to true" > /dev/null; sleep 0.7; read -r x y w1 h1 <<< "$(events "get {position, size} of window 1 of $W1" | tr -d ,)"
  hands click $((x + w1 * ${BAR:-62} / 100)) $((y + 12)) 2 wait 1200; echo "    $w, $1: from $x $y ${w1}x$h1 to $(events "get {position, size} of window 1 of $W1" | tr -d ,) | room: $(osascript -l JavaScript -e 'ObjC.import("AppKit"); const s = $.NSScreen.mainScreen, v = s.visibleFrame, f = s.frame; [v.origin.x, f.size.height - v.origin.y - v.size.height, v.size.width, v.size.height].join(" ")')"; shot "$w-$2"; }
case " $P " in *' dock '*) for w in ${WHO:-trial safari}; do case $w in safari|chrome) ;; *) [ -f /tmp/$w.zip ] || continue;; esac; fresh; start '' "$U/links.html?1"; sleep 7; zoomed 'as it is' zoom-usual
  for how in left hidden bar; do case $how in left) defaults write com.apple.dock orientation left; say='the Dock at the left';; hidden) defaults write com.apple.dock autohide -bool true; say='the Dock at the left and hidden';; bar) defaults write NSGlobalDomain _HIHideMenuBar -bool true; osascript -e 'tell application "System Events" to set autohide menu bar of dock preferences to true' > /dev/null 2>&1; say='a hidden menu bar as well';; esac; killall Dock; sleep 4; zoomed "$say" "zoom-$how"; done
  hands move 500 0 wait 1500; shot "$w-zoom-bar-comes"; hands move 500 400
  over; fresh; start '' "$U/links.html?1"; sleep 7; echo "    $w, its first window there: $(events "get {position, size} of window 1 of $W1" | tr -d ,)"; shot "$w-first-there"; over
  osascript -e 'tell application "System Events" to set autohide menu bar of dock preferences to false' > /dev/null 2>&1; defaults delete NSGlobalDomain _HIHideMenuBar 2> /dev/null; defaults delete com.apple.dock orientation; defaults delete com.apple.dock autohide; killall Dock; sleep 4; done;; esac
pkill -x TextEdit; rm -rf /tmp/m /tmp/c-li "$H"; true
