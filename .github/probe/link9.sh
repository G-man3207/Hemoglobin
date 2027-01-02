#!/bin/bash
. .github/mac-tools.sh; set +u; H="$HOME/Library/Application Support/hemo"; U=http://127.0.0.1:8765; swiftc -o /tmp/things .github/mac-things.swift 2>&1 | grep error
echo '<!doctype html><title>Script</title><input id=a><script>a.focus(); setInterval(() => document.title = `Script [${a.value}] ${document.hasFocus() ? "keyboard" : "none"}`, 100)</script>' > site/script.html
which=${WHO:-trial}; rm -rf /tmp/m; mkdir /tmp/m; ditto -xk /tmp/$which.zip /tmp/m; A=/tmp/m/Hemoglobin.app; name() { events "get name of window 1 of $US" | sed 's/ — Hemoglobin//' | cut -c1-80; }
who() { echo "    $1: in front $(events 'get name of first process whose frontmost is true'), main $(events "get value of attribute \"AXMain\" of window 1 of $US"), key $(events "get value of attribute \"AXFocused\" of window 1 of $US"), windows $(events "count windows of $US"); $(/tmp/things focus | tail -1 | cut -c1-200)"; }
right=0; wrong=0
for k in $(seq ${TIMES:-24}); do pkill -x hemo; sleep 1; rm -rf "$H"; [ $((k % 3)) = 0 ] && nice -n 0 python3 -c 'import time; t = time.time()
while time.time() - t < 3: pass' & open -a "$A" "$U/script.html?$k"; for i in $(seq 40); do [[ "$(name)" == Script* ]] && break; sleep 0.2; done; sleep 1.5; hands type 'a' wait 400
  heard=$(name); if [[ $heard == *keyboard* ]]; then right=$((right + 1)); [ $right = 1 ] && who 'a right one'; else wrong=$((wrong + 1)); echo "  start $k: $heard"; who 'now'; sleep 2; echo "    2 s later: $(name)"; shot "wrong-$k"; hands key 48 wait 500; echo "    after Tab: $(name)"; who 'then'; hands type 'b' wait 400; echo "    a letter: $(name)"
    events 'set frontmost of process "Finder" to true' > /dev/null; sleep 1; events "set frontmost of $US to true" > /dev/null; sleep 1; hands type 'c' wait 400; echo "    back from the Finder, a letter: $(name)"; who 'then'; fi; done
echo "  right $right, wrong $wrong"; pkill -x hemo; sleep 1; rm -rf /tmp/m "$H"; true
