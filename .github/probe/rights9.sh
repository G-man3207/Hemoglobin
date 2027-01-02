#!/bin/bash
. .github/mac-tools.sh; set +u; swiftc -o /tmp/things .github/mac-things.swift 2>&1 | grep error; H="$HOME/Library/Application Support/hemo"; U=http://127.0.0.1:8765
for p in Tea Coffee Water; do echo "<!doctype html><html lang=en><title>$p</title><h1>$p</h1><script>let n = 0; addEventListener('contextmenu', () => { document.title = '$p menu ' + ++n })</script>" > site/r9-$p.html; done
limit() { perl -e 'alarm shift; exec @ARGV' "$@"; }; go() { hands key 37 cmd wait 400 type "$1" key 36 wait 1500; }
mid() { limit 15 /tmp/things all $1 "$2" | sed -n 's/.* at \(-*[0-9]*\),\(-*[0-9]*\) \([0-9]*\)x\([0-9]*\)$/\1 \2 \3 \4/p' | tail -1 | awk '{ print int($1 + $3 / 2), int($2 + $4 / 2) }'; }
has() { limit 20 /tmp/things tree 40 | grep -c 'AXMenuItem.*Duplicate'; }; tabs() { limit 20 /tmp/things tree 40 | grep -c 'AXRadioButton'; }
round() { local right=0 missed= i p at n; for i in $(seq ${TIMES:-9}); do case $((i % 3)) in 0) p=Tea;; 1) p=Coffee;; *) p=Water;; esac; [ $((i % 2)) = 0 ] && hands key $((18 + i % 3)) cmd wait 250; at=$(mid AXRadioButton $p); [ -n "$at" ] || { echo "    $i: no tab $p"; continue; }
    case $2 in right) hands right $at wait 800;; control) hands press $at ctrl wait 800;; middle) n=$(tabs); osascript -l JavaScript .github/probe/clickby.js $at 2; sleep 0.9;; esac
    if [ $2 = middle ]; then [ "$(tabs)" -lt "$n" ] && { right=$((right + 1)); hands key 17 cmd shift wait 900; } || missed="$missed $i($p)"; else [ "$(has)" -gt 0 ] && right=$((right + 1)) || missed="$missed $i($p)"; [ $i = 1 ] && shot "$which-$1-$2"; hands key 53 wait 350; fi; done; echo "  $which, $1, $2: $right of ${TIMES:-9}${missed:+, not:$missed}"; }
for v in ${VERSIONS:-}; do curl -fsSL -o /tmp/v$v.zip https://github.com/G-man3207/Hemoglobin/releases/download/v$v/Hemoglobin-macos-arm64.zip && WHO="${WHO:-} v$v"; done
for which in ${WHO:-old trial}; do [ -f /tmp/$which.zip ] || continue; rm -rf "$H" /tmp/m; mkdir -p /tmp/m; ditto -xk /tmp/$which.zip /tmp/m; open -a /tmp/m/Hemoglobin.app "$U/r9-Tea.html"; sleep 7; events "set position of window 1 of $US to {5, 30}" > /dev/null; events "set size of window 1 of $US to {1000, 700}" > /dev/null
  echo "=== $which: $(/tmp/m/Hemoglobin.app/Contents/MacOS/hemo --version)"; for p in Coffee Water; do hands key 17 cmd wait 500; go "$U/r9-$p.html"; done; for k in right control middle; do round window $k; done; hands right $(at 500 300) wait 800; echo "  $which, on the page: $(limit 20 /tmp/things tree 40 | grep -c AXMenuItem) entries"; hands key 53 wait 300
  hands key 3 cmd ctrl wait 3500; for k in right control middle; do round 'the whole screen' $k; done; hands key 3 cmd ctrl wait 2500
  hands key 12 cmd wait 1500; pkill -x hemo; sleep 1; done
ls ~/Library/Logs/DiagnosticReports 2>/dev/null | grep -i hemo; rm -rf /tmp/m "$H"; true
