#!/bin/bash
. .github/mac-tools.sh; set +u; P=.github/probe; swiftc -o /tmp/things .github/mac-things.swift 2>&1 | grep error; swiftc -o /tmp/wins $P/wins.swift 2>&1 | grep error
cat > /tmp/everywin.swift <<'S'
import Cocoa
for w in (CGWindowListCopyWindowInfo([.optionAll], kCGNullWindowID) as? [[String: Any]] ?? []) where (w["kCGWindowOwnerName"] as? String ?? "").lowercased().contains("hemo") { let b = w["kCGWindowBounds"] as? [String: Double] ?? [:]; print("\(w["kCGWindowName"] ?? "")@\(w["kCGWindowLayer"] ?? 0) \(Int(b["X"] ?? 0)),\(Int(b["Y"] ?? 0)) \(Int(b["Width"] ?? 0))x\(Int(b["Height"] ?? 0)) \((w["kCGWindowIsOnscreen"] as? Bool ?? false) ? "seen" : "not on this screen")") }
S
swiftc -o /tmp/everywin /tmp/everywin.swift 2>&1 | grep error
echo '<!doctype html><title>Third</title><h1>Third</h1>' > site/third.html
[ -f /tmp/trial.zip ] || [ ! -f hemo ] || { make_app; ditto -ck --keepParent out/Hemoglobin.app /tmp/trial.zip; rm -rf out/Hemoglobin.app; }; case " ${WHO:-trial} " in *' old '*) curl -fsSL -o /tmp/old.zip https://github.com/G-man3207/Hemoglobin/releases/download/v${OLD:-0.6.8}/Hemoglobin-macos-arm64.zip;; esac
tap() { [ -n "$PAGE" ] && hands click 500 500 wait 200; if [ -n "$SHAKE" ]; then hands move $1 $2 down $1 $2 drag $(($1 + 1)) $2 up $(($1 + 1)) $2 wait 450; elif [ -n "$HOLD" ]; then hands move $1 $2 down $1 $2 wait $HOLD up $1 $2 wait 450; else hands click $1 $2 wait 450; fi; }
go() { hands key 37 cmd wait 300 type "$1" key 36 wait 1300; }
name() { events "get name of window 1 of $US" | sed 's/ — Hemoglobin//'; }
all() { echo "windows: $(events "get name of every window of $US" | sed 's/ — Hemoglobin//g'); tabs: $(/tmp/things tree 40 | grep 'AXRadioButton\|AXTab' | grep -o 'Second\|Third' | sort | uniq -c | tr -s ' \n' ' '); $(/tmp/wins | tr '\n' ';' | cut -c1-300)"; }
for which in ${WHO:-trial}; do [ -f /tmp/$which.zip ] || continue; rm -rf "$HOME/Library/Application Support/hemo" /tmp/m; mkdir /tmp/m; ditto -xk /tmp/$which.zip /tmp/m
  for where in ${WHERE:-full usual}; do rm -f /tmp/said.txt; open --stderr /tmp/said.txt /tmp/m/Hemoglobin.app; sleep 5; go http://127.0.0.1:8765/second.html; hands key 17 cmd wait 500; go http://127.0.0.1:8765/third.html
    events "set position of window 1 of $US to {60, 60}" > /dev/null; events "set size of window 1 of $US to {800, 560}" > /dev/null; sleep 0.6; x=0 y=18; if [ $where = full ]; then hands key 3 cmd ctrl wait 2500 move 500 400 wait 1500; else x=135 y=78; fi
    echo "  $which, $where: $(all)"; bad=0; for i in $(seq ${N:-50}); do [ $((i % 5)) = 0 ] && hands move 500 400 wait 900
      tap $((x + 330)) $y; a=$(name); tap $((x + 120)) $y; b=$(name); [ "$a $b" = "Third Second" ] && continue
      sleep 1; bad=$((bad + 1)); echo "    round $i: a click on the second gives \"$a\", on the first \"$b\", a second later \"$(name)\"; $(all)"; shot "$which-$where-$i"
      if [ $where = full ]; then hands key 3 cmd ctrl wait 2500; echo "      out of the whole screen: $(all)"; /tmp/wins all 2>/dev/null; shot "$which-$where-$i-out"; hands move 700 700 wait 300; fi; echo "      all windows there are: $(/tmp/everywin | tr '\n' ';')"
      [ -s /tmp/said.txt ] && { echo "      what the app wrote down:"; tail -n ${SAID:-140} /tmp/said.txt | cut -c1-420; cp /tmp/said.txt out/said-$which-$where-$i.txt; }
      [ $bad -ge ${MISSES:-2} ] && break; [ $where = full ] && { events "set frontmost of $US to true" > /dev/null; hands key 3 cmd ctrl wait 2500 move 500 400 wait 1200; }
      n=$(/tmp/things tree 40 | grep 'AXRadioButton\|AXTab' | grep -c 'Second\|Third'); [ "$n" -lt 2 ] && { hands key 17 cmd shift wait 1500; echo "      after Command+Shift+T: $(all)"; }
    done; [ -s /tmp/said.txt ] && { cp /tmp/said.txt out/said-$which-$where.txt; echo "    moves with the button down that say 'ours' and lie elsewhere: $(grep -c 'kind 5 .*held 1 of ours raw [0-9.]* \([0-9]\|[1-9][0-9]\)\(\.[0-9]*\)\? ' /tmp/said.txt) after $(grep -c 'cocoa.*kind 1 ' /tmp/said.txt) presses; lifts: $(grep -c 'asks ui.log' /tmp/said.txt)"; grep -A7 'cocoa.*kind 1 ' /tmp/said.txt | head -${FIRST:-40} | cut -c1-260; }
    echo "  $which, $where: $i rounds, $bad wrong; $(all)"; hands key 12 cmd wait 2500; pkill -x hemo; done; done; rm -rf /tmp/m "$HOME/Library/Application Support/hemo"; true
