#!/bin/bash
. .github/mac-tools.sh; set +u; swiftc -o /tmp/things .github/mac-things.swift 2>&1 | grep error; H="$HOME/Library/Application Support/hemo"; U=http://127.0.0.1:8765; A=/tmp/m/Hemoglobin.app
echo '<!doctype html><title>Page</title><script>let keys = ""; addEventListener("keydown", e => { keys += e.key }); setInterval(() => { document.title = `Page${location.search} heard [${keys}]` }, 100)</script>' > site/keys.html
name() { events "get name of window ${1:-1} of $US" | sed 's/ — Hemoglobin//; s/ heard.*//'; }; go() { hands key 37 cmd wait 300 type "$1" key 36 wait 1500; }
for which in ${WHO:-trial}; do [ -f /tmp/$which.zip ] || continue; rm -rf /tmp/m "$H"; mkdir -p /tmp/m "$H/default"; echo on > "$H/default/reopens"; ditto -xk /tmp/$which.zip /tmp/m; echo "=== $which: $($A/Contents/MacOS/hemo --version)"
  open -a $A "$U/keys.html?one"; sleep 6; hands key 17 cmd wait 500; go "$U/keys.html?two"; hands key 45 cmd wait 1800; go "$U/keys.html?three"; hands key 17 cmd wait 500; go "$U/keys.html?four"; right=0
  for i in $(seq ${TIMES:-10}); do events "perform action \"AXRaise\" of window 2 of $US" > /dev/null; sleep 1; was=$(name); other=$(name 2); hands key 12 cmd; for k in $(seq 100); do pgrep -x hemo > /dev/null || break; sleep 0.1; done
    open -a $A; sleep 5; is=$(name); hands type abc wait 600; heard=$(events "get name of window 1 of $US" | grep -o 'heard \[[a-z]*\]'); [ "$was" = "$is" ] && [ "$heard" = 'heard [abc]' ] && right=$((right + 1))
    echo "  $i: in front was [$was], behind [$other]; now [$is], behind [$(name 2)], windows: $(events "count windows of $US"), it $heard"; done; shot "$which-front"; echo "  right: $right of ${TIMES:-10}"; hands key 12 cmd wait 2000; pkill -x hemo; done
ls ~/Library/Logs/DiagnosticReports 2>/dev/null | grep -i hemo; rm -rf /tmp/m "$H"; true
