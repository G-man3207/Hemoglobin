#!/bin/bash
. .github/mac-tools.sh; set +u; P=.github/probe; cp $P/missing.html site/; python3 -c 'import PIL' 2>/dev/null || perl -e 'alarm 90; exec @ARGV' pip3 install -q --only-binary :all: --break-system-packages pillow 2>&1 | tail -1
[ -f /tmp/trial.zip ] || { make_app; ditto -ck --keepParent out/Hemoglobin.app /tmp/trial.zip; rm -rf out/Hemoglobin.app; }; curl -fsSL -o /tmp/old.zip https://github.com/G-man3207/Hemoglobin/releases/download/v${OLD:-0.6.4}/Hemoglobin-macos-arm64.zip
for which in old trial; do for l in zh-CN ja ko; do
  rm -rf "$HOME/Library/Application Support/hemo" ~/Library/Caches/hemo /tmp/m; mkdir /tmp/m; ditto -xk /tmp/$which.zip /tmp/m; open /tmp/m/Hemoglobin.app; sleep 5
  events "set position of window 1 of $US to {5, 30}" > /dev/null; events "set size of window 1 of $US to {1010, 735}" > /dev/null
  hands key 37 cmd wait 400 type "http://127.0.0.1:8765/missing.html?$l" key 36
  for i in $(seq 40); do t=$(events "get name of window 1 of $US" | sed 's/ — Hemoglobin//'); [ "$t" != "$was" ] && case $t in set*) sleep 0.8; screencapture -x -t png out/missing-$which-$l-${t#set }.png; echo "  $which, $l, $t: $(python3 $P/missing.py out/missing-$which-$l-${t#set }.png)"; was=$t;; esac; [ "$t" = "set 5" ] && break; sleep 0.1; done; was=
  sleep 2.5; screencapture -x -t png out/missing-$which-$l-late.png; echo "  $which, $l, 2.5 s later: $(python3 $P/missing.py out/missing-$which-$l-late.png)"; hands key 12 cmd; sleep 3; pkill -9 -x hemo
done; done; rm -rf /tmp/m "$HOME/Library/Application Support/hemo" ~/Library/Caches/hemo; true
