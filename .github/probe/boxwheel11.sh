#!/bin/bash
. .github/mac-tools.sh; set +u; C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'; U=http://127.0.0.1:8765/boxwheel.html
cat > /tmp/notch.swift <<'S2'
import Cocoa
let a = CommandLine.arguments, at = CGPoint(x: Double(a[1])!, y: Double(a[2])!), by = Int32(a[3])!
CGEvent(mouseEventSource: nil, mouseType: .mouseMoved, mouseCursorPosition: at, mouseButton: .left)!.post(tap: .cghidEventTap); usleep(200000)
for _ in 0..<Int(a[4])! { let e = CGEvent(scrollWheelEvent2Source: nil, units: .line, wheelCount: 1, wheel1: -by, wheel2: 0, wheel3: 0)!; e.setIntegerValueField(.scrollWheelEventIsContinuous, value: 0); e.post(tap: .cghidEventTap); usleep(UInt32(a[5])! * 1000) }
S2
swiftc -o /tmp/notch /tmp/notch.swift 2>&1 | grep error
cat > site/boxwheel.html <<'PAGE'
<!doctype html><title>w</title><style>body { margin: 0 } .b { position: absolute; top: 20px; width: 200px; overflow: auto; border: 1px solid } .b p { height: 6000px; margin: 0; background: linear-gradient(#fff, #46c) }</style>
<div class=b style="left: 20px; height: 60px"><p></div><div class=b style="left: 260px; height: 150px"><p></div><div class=b style="left: 500px; height: 320px"><p></div><script>
const all = [...document.querySelectorAll('.b')]; let heard = []; addEventListener('wheel', e => heard.push(Math.round(e.deltaY)), { passive: true }); addEventListener('click', () => { all.forEach(b => b.scrollTo(0, 0)); heard = [] })
setInterval(() => { document.title = `at ${all.map(b => Math.round(b.scrollTop)).join(' ')} heard ${heard.join('+')}.` }, 100)</script>
PAGE
for who in ${WHO:-chrome safari trial old}; do
  case $who in chrome) W='process "Google Chrome"'; ("$C" --user-data-dir=/tmp/c-w --no-first-run --no-default-browser-check --disable-search-engine-choice-screen $U > /dev/null 2>&1 < /dev/null) & sleep 10;;
    safari) W='process "Safari"'; open -a Safari $U; sleep 9;;
    *) [ -f /tmp/$who.zip ] || continue; W=$US; rm -rf "$HOME/Library/Application Support/hemo" /tmp/m; mkdir /tmp/m; ditto -xk /tmp/$who.zip /tmp/m; open -a /tmp/m/Hemoglobin.app $U; sleep 7;; esac
  events "set frontmost of $W to true" > /dev/null; events "set position of window 1 of $W to {20, 40}" > /dev/null; events "set size of window 1 of $W to {900, 680}" > /dev/null; sleep 1; name() { sleep 1.1; events "get name of window 1 of $W" | grep -o 'at [0-9 ]* heard [-0-9+]*' ; }
  echo "=== $who"; for box in '120 60' '360 150' '600 320'; do set -- $box; for how in '1 1 100' '3 1 100' '10 1 100' "1 3 ${GAP:-120}" "3 3 ${GAP:-120}" '1 3 400'; do hands click 450 660 wait 300; /tmp/notch $((20 + $1)) 210 $how; echo "    a box of $2, lines, times, ms: $how: $(name)"; done; done
  shot "boxwheel-$who"; case $who in chrome) pkill -f 'Google Chrome'; sleep 1;; safari) pkill -x Safari;; *) hands key 12 cmd wait 1500; pkill -x hemo;; esac; sleep 1; done
rm -rf /tmp/m /tmp/c-w "$HOME/Library/Application Support/hemo"; true
