#!/bin/bash
. .github/mac-tools.sh
OLD=${OLD:-0.4.5}; curl -fsSL -o /tmp/old.zip https://github.com/G-man3207/Hemoglobin/releases/download/v$OLD/Hemoglobin-macos-arm64.zip
go() { hands key 37 cmd wait 300 type "$1" key 36 wait ${2:-2500}; }
sum() { footprint -p hemo 2>/dev/null | grep -i 'hemo \[' | sed 's/^/    /' | cut -c1-120; ps -axo pid,command | grep '[h]emo' | awk '{ print $1 }' | tr '\n' ' ' > /tmp/pids; top -l 2 -s 3 -stats pid,cpu,mem,command | grep hemo | tail -n $(pgrep hemo | wc -l) | awk -v what="$1" '{ m = $3; k = m ~ /G/ ? 1024 : m ~ /K/ ? 1 / 1024 : 1; gsub(/[^0-9.]/, "", m); all += m * k; n++; list = list " " $3; cpu += $2 } END { printf "  %s: %d MB in %d processes, %.1f %% of a core:%s\n", what, all, n, cpu, list }'; }
sites='https://en.wikipedia.org/wiki/Tea https://news.ycombinator.com/ https://developer.mozilla.org/en-US/ https://github.com/torvalds/linux https://www.bbc.com/news https://www.theguardian.com/international https://stackoverflow.com/questions https://www.apple.com/ https://www.nytimes.com/ https://www.reddit.com/'
for turn in 1 2; do for which in old trial; do
  rm -rf "$HOME/Library/Application Support/hemo" ~/Library/Caches/hemo /tmp/m; mkdir /tmp/m; ditto -xk /tmp/$which.zip /tmp/m; echo "--- $(/tmp/m/Hemoglobin.app/Contents/MacOS/hemo --version), turn $turn"
  open /tmp/m/Hemoglobin.app; sleep 5; sum 'an empty tab'; set -- $sites; go $1 8000; sum 'one page'; shift; for s in "$@"; do hands key 17 cmd wait 400; go $s 7000; done; sleep 10; sum 'ten pages'; shot "ten-$which-$turn"
  sleep 45; sum 'ten pages, a minute later'; hands key 12 cmd wait 3500; echo "  so many are left: $(pgrep hemo | wc -l)"
done; done; ls ~/Library/Logs/DiagnosticReports 2>/dev/null | grep -i hemo; rm -rf /tmp/m "$HOME/Library/Application Support/hemo" ~/Library/Caches/hemo; true
