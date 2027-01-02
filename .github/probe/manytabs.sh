#!/bin/bash
. .github/mac-tools.sh; set +u; U=http://127.0.0.1:8765; H="$HOME/Library/Application Support/hemo"
cat > site/many.html <<'PAGE'
<!doctype html><title>many</title><p>A page</p><script>let n = 0; setInterval(() => { document.title = `Tab ${location.search.slice(1)} is there ${++n}` }, 500)</script>
PAGE
echo "  this Mac: $(launchctl limit maxfiles | tr -s ' \t' ' '), this shell $(ulimit -n)"; case " ${WHO:-old trial} " in *' old '*) curl -fsSL -o /tmp/old.zip https://github.com/G-man3207/Hemoglobin/releases/download/v${OLD:-0.7.1}/Hemoglobin-macos-arm64.zip;; esac
name() { events "get name of window 1 of $US" | sed 's/ — Hemoglobin//' | cut -c1-60; }
for which in ${WHO:-old trial}; do [ -f /tmp/$which.zip ] || continue; echo "  $which"; rm -rf "$H" /tmp/m; mkdir /tmp/m; ditto -xk /tmp/$which.zip /tmp/m; if [ -n "$FILES" ]; then (ulimit -n $FILES; exec /tmp/m/Hemoglobin.app/Contents/MacOS/hemo > /dev/null 2>&1 < /dev/null) & sleep 6; echo "    started with $FILES files allowed"; else open /tmp/m/Hemoglobin.app; sleep 6; fi
  B=$(ps -axo pid,command | grep '[h]emo' | grep -v -- ' --\|grep\|manytabs' | awk '{ print $1 }' | head -1); echo "    at first: $(sudo lsof -n -p $B 2>/dev/null | tail -n +2 | wc -l | tr -d ' ') files"
  for i in $(seq ${MOST:-100}); do open -a /tmp/m/Hemoglobin.app "$U/many.html?$i"; sleep 0.45; [ $((i % 10)) = 0 ] && { sleep 1.5; t=$(name); echo "    $i tabs: $(sudo lsof -n -p $B 2>/dev/null | awk 'NR > 1 && $4 ~ /^[0-9]/' | wc -l | tr -d ' ') files, $(pgrep -f -- '--page' | wc -l | tr -d ' ') pages, in front: $t"; case $t in "Tab $i is there"*) ;; *) shot "$which-$i";; esac; }; done
  hands key 18 cmd wait 1500; echo "    the first tab: $(name)"; hands key 25 cmd wait 1500; echo "    the last one: $(name)"; shot "$which-end"
  hands key 12 cmd wait 3000; pkill -x hemo; sleep 1; done; ls ~/Library/Logs/DiagnosticReports 2>/dev/null | grep -i hemo; rm -rf /tmp/m "$H"; true
