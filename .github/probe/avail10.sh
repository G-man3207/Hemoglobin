#!/bin/bash
. .github/mac-tools.sh; set +u; P=$PWD/.github/probe; H="$HOME/Library/Application Support/hemo"; A=/tmp/m/Hemoglobin.app; U=http://127.0.0.1:8765; C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'
cat > site/room.html <<'PAGE'
<!doctype html><title>Room</title><h1>Room</h1><iframe src="http://localhost:8765/roomin.html" width=300 height=80></iframe>
<script>let inner = '?', resized = 0; onmessage = e => inner = e.data; onresize = () => resized++
setInterval(() => { const s = screen; document.title = `Room ${s.availLeft},${s.availTop} ${s.availWidth}x${s.availHeight} of ${s.width}x${s.height} f=${inner} r=${resized}` }, 200)</script>
PAGE
echo '<!doctype html><script>setInterval(() => { const s = screen; parent.postMessage(`${s.availLeft},${s.availTop} ${s.availWidth}x${s.availHeight}`, "*") }, 200)</script>' > site/roomin.html
clang -fobjc-arc -framework Cocoa -Wno-objc-method-access -o /tmp/screen2 $P/screen2.m 2>&1 | grep error
real() { osascript -l JavaScript -e 'ObjC.import("AppKit"); const all = $.NSScreen.screens, o = []; for (let i = 0; i < all.count; i++) { const s = all.objectAtIndex(i), f = s.frame, v = s.visibleFrame; o.push(`${v.origin.x - f.origin.x},${f.origin.y + f.size.height - v.origin.y - v.size.height} ${v.size.width}x${v.size.height} of ${f.size.width}x${f.size.height}`) } o.join(" and ")'; }
says() { sleep 1.5; echo "    $1: $(events "get name of window 1 of $W1" | grep -o 'Room [-0-9].*' | sed 's/ — Hemoglobin.*//; s/ - Google Chrome.*//') | macOS: $(real)"; }
nudge() { events "set position of window 1 of $W1 to {12$1, 120}" > /dev/null; says '  and after the window moved by a point'; }
dock() { case $1 in left|right) defaults write com.apple.dock orientation $1;; hidden) defaults write com.apple.dock autohide -bool true;; bar) osascript -e 'tell application "System Events" to set autohide menu bar of dock preferences to true' > /dev/null 2>&1;; back) osascript -e 'tell application "System Events" to set autohide menu bar of dock preferences to false' > /dev/null 2>&1; defaults delete com.apple.dock orientation; defaults delete com.apple.dock autohide;; esac 2> /dev/null; killall Dock; sleep 4; }
for w in ${WHO:-trial old chrome safari}; do case $w in safari) W1='process "Safari"'; open -a Safari $U/room.html; sleep 7;; chrome) W1='process "Google Chrome"'; rm -rf /tmp/c-av; ("$C" --user-data-dir=/tmp/c-av --no-first-run --no-default-browser-check --disable-search-engine-choice-screen $U/room.html > /dev/null 2>&1 < /dev/null) & sleep 9;;
    *) [ -f /tmp/$w.zip ] || continue; W1=$US; rm -rf /tmp/m "$H"; mkdir /tmp/m; ditto -xk /tmp/$w.zip /tmp/m; open -a $A $U/room.html; sleep 6;; esac
  events "set position of window 1 of $W1 to {120, 120}" > /dev/null; events "set size of window 1 of $W1 to {640, 440}" > /dev/null; events "set frontmost of $W1 to true" > /dev/null; echo "=== $w, macOS $(sw_vers -productVersion)"
  says 'as it is'; dock left; says 'the Dock at the left'; nudge 1; dock right; says 'at the right'; nudge 2; dock hidden; says 'hidden'; nudge 3; dock bar; says 'and a hidden menu bar'; nudge 4; dock back; says 'all as before'; nudge 0
  hands key 24 cmd wait 300 key 24 cmd wait 300 key 24 cmd wait 600; says 'larger by three steps'; hands key 29 cmd wait 500
  /tmp/screen2 1600 1000 1 1024 0 & screen=$!; sleep 6; says 'a second screen is there'; x=$(osascript -l JavaScript -e 'ObjC.import("AppKit"); const a = $.NSScreen.screens, m = a.objectAtIndex(0).frame.size.height, f = a.objectAtIndex(a.count - 1).frame; `${f.origin.x + 200}, ${m - f.origin.y - f.size.height + 200}`')
  events "set position of window 1 of $W1 to {$x}" > /dev/null; sleep 1; says "the window on it, at $x"; kill $screen; sleep 4; says 'and it is gone again'
  case $w in safari) pkill -x Safari;; chrome) pkill -f 'Google Chrome'; sleep 1; rm -rf /tmp/c-av;; *) hands key 12 cmd wait 1500; pkill -x hemo;; esac; sleep 1.5; done
rm -rf /tmp/m "$H"; true
