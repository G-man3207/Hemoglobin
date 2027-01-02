#!/bin/bash
. .github/mac-tools.sh; set +u; C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'
cat > /tmp/notch.swift <<'S'
import Cocoa
let a = CommandLine.arguments, at = CGPoint(x: Double(a[2])!, y: Double(a[3])!), by = Int32(a[4])!
CGEvent(mouseEventSource: nil, mouseType: .mouseMoved, mouseCursorPosition: at, mouseButton: .left)!.post(tap: .cghidEventTap); usleep(150000)
for _ in 0..<(a.count > 5 ? Int(a[5])! : 1) { let e = CGEvent(scrollWheelEvent2Source: nil, units: a[1] == "notch" ? .line : .pixel, wheelCount: 1, wheel1: -by, wheel2: 0, wheel3: 0)!; if a[1] == "notch" { e.setIntegerValueField(.scrollWheelEventIsContinuous, value: 0) }; e.post(tap: .cghidEventTap); usleep(400000) }
S
swiftc -o /tmp/notch /tmp/notch.swift 2>&1 | grep error
cat > site/oldwheel.html <<'PAGE'
<!doctype html><title>w</title><body style="margin: 0; height: 9000px"><p>One</p><script>
let last = 'nothing', n = 0; addEventListener('wheel', e => { n++; last = `deltaY ${e.deltaY} mode ${e.deltaMode} wheelDelta ${e.wheelDelta} Y ${e.wheelDeltaY}` })
setInterval(() => { document.title = `${innerHeight} high, at ${Math.round(scrollY)} | ${n} events, ${last}` }, 100)</script>
PAGE
for who in chrome safari ours; do
  case $who in chrome) W='process "Google Chrome"'; ("$C" --user-data-dir=/tmp/c-w --no-first-run --no-default-browser-check --disable-search-engine-choice-screen http://127.0.0.1:8765/oldwheel.html > /dev/null 2>&1 < /dev/null) & sleep 10;;
    safari) W='process "Safari"'; open -a Safari http://127.0.0.1:8765/oldwheel.html; sleep 9;;
    ours) W=$US; rm -rf "$HOME/Library/Application Support/hemo" /tmp/m; mkdir /tmp/m; ditto -xk /tmp/${WHICH:-old}.zip /tmp/m; open -a /tmp/m/Hemoglobin.app http://127.0.0.1:8765/oldwheel.html; sleep 7;; esac
  events "set frontmost of $W to true" > /dev/null; events "set position of window 1 of $W to {20, 40}" > /dev/null; events "set size of window 1 of $W to {900, 660}" > /dev/null; sleep 1; name() { sleep 0.7; events "get name of window 1 of $W" | cut -c1-130; }
  echo "  $who: $(name)"; for step in 'notch 1' 'notch 1' 'notch 3' 'notch 10' 'points 1' 'points 30'; do set -- $step; /tmp/notch $1 450 450 $2; echo "    $step: $(name)"; done
  hands click 450 500 wait 300 key 126 cmd wait 700; echo "    at the top: $(name)"; for key in '121 Page_Down' '121 Page_Down' '49 Space' '125 Down' '116 Page_Up'; do set -- $key; hands key $1 wait 500; echo "    $2: $(name)"; done; hands key 125 alt wait 500; echo "    Option+Down: $(name)"; shot "wheel-$who"
  case $who in chrome) pkill -f 'Google Chrome'; sleep 1;; safari) pkill -x Safari;; ours) hands key 12 cmd wait 1500; pkill -x hemo;; esac; sleep 1; done
rm -rf /tmp/m /tmp/c-w "$HOME/Library/Application Support/hemo"; true
