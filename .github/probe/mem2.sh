#!/bin/bash
. .github/mac-tools.sh
OLD=${OLD:-0.4.5}; curl -fsSL -o /tmp/old.zip https://github.com/G-man3207/Hemoglobin/releases/download/v$OLD/Hemoglobin-macos-arm64.zip
go() { hands key 37 cmd wait 300 type "$1" key 36 wait ${2:-2500}; }
all() { top -l 1 -stats pid,mem,command | grep hemo | awk '{ m = $2; k = m ~ /G/ ? 1024 : m ~ /K/ ? 1 / 1024 : 1; gsub(/[^0-9.]/, "", m); print m * k, $1 }' | sort -rn; }
for turn in 1 2; do for site in https://en.wikipedia.org/wiki/Tea https://news.ycombinator.com/; do for which in old trial; do
  rm -rf "$HOME/Library/Application Support/hemo" ~/Library/Caches/hemo /tmp/m; mkdir /tmp/m; ditto -xk /tmp/$which.zip /tmp/m; open /tmp/m/Hemoglobin.app; sleep 5; go $site 10000
  s="$(/tmp/m/Hemoglobin.app/Contents/MacOS/hemo --version), $site:"; for t in 10 20 60; do [ $t = 10 ] || sleep $t; s="$s $(all | awk '{ n += $1 } NR == 1 { l = $1 } END { printf "%d (largest %d)", n, l }'),"; done; echo "$s"
  p=$(all | head -1 | cut -d' ' -f2); sudo footprint -p $p 2>/dev/null | sed -n '/Dirty/,$p' | head -14 | sed 's/^/    /'
  hands key 12 cmd wait 2500
done; done; done; rm -rf /tmp/m "$HOME/Library/Application Support/hemo" ~/Library/Caches/hemo; true
