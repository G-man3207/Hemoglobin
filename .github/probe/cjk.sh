#!/bin/bash
. .github/mac-tools.sh
cp .github/probe/cjk.html site/; curl -fsSL -o /tmp/old.zip https://github.com/G-man3207/Hemoglobin/releases/download/v${OLD:-0.6.3}/Hemoglobin-macos-arm64.zip; make_app; mkdir -p /tmp/new; ditto out/Hemoglobin.app /tmp/new/Hemoglobin.app; mkdir -p /tmp/old; ditto -xk /tmp/old.zip /tmp/old
for l in ${LANGS:-en zh-CN zh-TW ja ko}; do for which in old new old new; do
  rm -rf "$HOME/Library/Application Support/hemo" ~/Library/Caches/hemo; open /tmp/$which/Hemoglobin.app; sleep 6; hands key 37 cmd wait 300 type "http://127.0.0.1:8765/cjk.html?$l" key 36 wait 9000
  echo "$l, $which: $(events "get name of window 1 of $US"), $(top -l 1 -stats pid,mem,command | grep hemo | awk '{ m = $2; k = m ~ /G/ ? 1024 : m ~ /K/ ? 1 / 1024 : 1; gsub(/[^0-9.]/, "", m); print m * k }' | sort -rn | awk '{ n += $1; l = l " " int($1) } END { printf "%d MB in all:%s", n, l }')"
  shot "cjk-$l-$which"; hands key 12 cmd wait 2500
done; done; rm -rf /tmp/old /tmp/new "$HOME/Library/Application Support/hemo" ~/Library/Caches/hemo; true
