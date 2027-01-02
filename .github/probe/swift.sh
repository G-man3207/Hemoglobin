#!/bin/bash
. .github/mac-tools.sh; set +u; P=.github/probe; cp $P/swift.html site/; C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'
[ -f /tmp/trial.zip ] || { make_app; ditto -ck --keepParent out/Hemoglobin.app /tmp/trial.zip; rm -rf out/Hemoglobin.app; }; curl -fsSL -o /tmp/old.zip https://github.com/G-man3207/Hemoglobin/releases/download/v${OLD:-0.6.4}/Hemoglobin-macos-arm64.zip
many() { for i in $(seq $1); do printf 'by %s 0 ' $2; done; }
for which in old trial chrome; do
  case $which in chrome) who='Google Chrome'; ("$C" --user-data-dir=/tmp/c-swift --no-first-run --no-default-browser-check --disable-search-engine-choice-screen "http://127.0.0.1:8765/swift.html" > /dev/null 2>&1 < /dev/null) & sleep 10;;
    *) who=hemo; rm -rf "$HOME/Library/Application Support/hemo" ~/Library/Caches/hemo /tmp/m; mkdir /tmp/m; ditto -xk /tmp/$which.zip /tmp/m; open /tmp/m/Hemoglobin.app; sleep 5; hands key 37 cmd wait 400 type "http://127.0.0.1:8765/swift.html" key 36 wait 2500;; esac
  W="window 1 of (first process whose name is \"$who\" and background only is false)"; events "set frontmost of process \"$who\" to true" > /dev/null; events "set position of $W to {25, 40}" > /dev/null; events "set size of $W to {1100, 700}" > /dev/null; sleep 1
  hands click 500 500 wait 1500
  for set in "60 240" "20 700" "300 7"; do hands key 1 wait 300 $(many $set) wait 700; echo "  $which, $set to the right: $(events "get name of $W" | sed 's/ — Hemoglobin//; s/ - Google Chrome//')"; done; hands key 53 wait 500
  case $which in chrome) pkill -f 'Google Chrome';; *) hands key 12 cmd;; esac; sleep 3
done; rm -rf /tmp/m "$HOME/Library/Application Support/hemo" ~/Library/Caches/hemo; true
