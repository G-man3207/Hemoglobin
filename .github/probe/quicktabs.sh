#!/bin/bash
. .github/mac-tools.sh; set +u; P=.github/probe; swiftc -o /tmp/things .github/mac-things.swift 2>&1 | grep error
cat > /tmp/quick.swift <<'Q'
import Cocoa
let a = CommandLine.arguments.dropFirst().map { Double($0)! }, at = CGPoint(x: a[0], y: a[1])
func post(_ kind: CGEventType) { let e = CGEvent(mouseEventSource: nil, mouseType: kind, mouseCursorPosition: at, mouseButton: .left)!; e.setIntegerValueField(.mouseEventClickState, value: kind == .mouseMoved ? 0 : 1); e.post(tap: .cghidEventTap) }
post(.mouseMoved); usleep(60000); post(.leftMouseDown); if a[2] > 0 { usleep(UInt32(a[2] * 1000)) }; post(.leftMouseUp); usleep(20000)
Q
swiftc -o /tmp/quick /tmp/quick.swift 2>&1 | grep error; echo '<!doctype html><title>Third</title><h1>Third</h1>' > site/third.html
[ -f /tmp/trial.zip ] || [ ! -f hemo ] || { make_app; ditto -ck --keepParent out/Hemoglobin.app /tmp/trial.zip; rm -rf out/Hemoglobin.app; }; case " ${WHO:-old trial} " in *' old '*) curl -fsSL -o /tmp/old.zip https://github.com/G-man3207/Hemoglobin/releases/download/v${OLD:-0.6.8}/Hemoglobin-macos-arm64.zip;; esac
go() { hands key 37 cmd wait 300 type "$1" key 36 wait 1300; }
both() { /tmp/things tree 40 | grep 'AXRadioButton\|AXTab' | grep -o 'Second\|Third' | sort -u | wc -l; }
[ "${WHERE:-full}" = full ] && X=0 Y=18 || X=135 Y=78
begin() { rm -rf "$HOME/Library/Application Support/hemo"; open /tmp/m/Hemoglobin.app; sleep 5; go http://127.0.0.1:8765/second.html; hands key 17 cmd wait 500; go http://127.0.0.1:8765/third.html; events "set position of window 1 of $US to {60, 60}" > /dev/null; events "set size of window 1 of $US to {800, 560}" > /dev/null; sleep 0.6; [ "${WHERE:-full}" = full ] && hands key 3 cmd ctrl wait 2500 move 500 400 wait 1500; true; }
end() { hands key 12 cmd wait 2000; pkill -x hemo; sleep 0.5; }
for which in ${WHO:-old trial}; do [ -f /tmp/$which.zip ] || continue; rm -rf /tmp/m; mkdir /tmp/m; ditto -xk /tmp/$which.zip /tmp/m; lost=0 all=0; begin
  for ms in ${MS:-0 5 10 15 25 40}; do gone=0; for i in $(seq ${N:-15}); do for x in 330 120; do /tmp/quick $((X + x)) $Y $ms; sleep 0.45; done; all=$((all + 1)); [ "$(both)" -lt 2 ] || continue; gone=$((gone + 1)); shot "$which-$ms-$i"; end; begin; done; lost=$((lost + gone)); echo "  $which, ${WHERE:-full}, button down for $ms ms: a tab gone in $gone of ${N:-15} rounds"; done
  end; echo "  $which: $lost tabs lost in $all rounds $([ $lost = 0 ] && echo RIGHT || echo WRONG)"; done; rm -rf /tmp/m "$HOME/Library/Application Support/hemo"; true
