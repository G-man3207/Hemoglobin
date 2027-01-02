#!/bin/bash
. .github/mac-tools.sh; set +u; P=.github/probe; C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'; swiftc -o /tmp/wins $P/wins.swift 2>&1 | grep error; echo "  what macOS shows of crashes: $(defaults read com.apple.CrashReporter DialogType 2>&1 | tail -1)"
[ -f /tmp/trial.zip ] || [ ! -f hemo ] || { make_app; ditto -ck --keepParent out/Hemoglobin.app /tmp/trial.zip; rm -rf out/Hemoglobin.app; }; [ "$OLD" = none ] || curl -fsSL -o /tmp/old.zip https://github.com/G-man3207/Hemoglobin/releases/download/v${OLD:-0.6.6}/Hemoglobin-macos-arm64.zip
D=~/Library/Logs/DiagnosticReports; mkdir -p $D
seen() { echo "    $1: $(/tmp/wins | cut -c1-110 | tr '\n' ';' | cut -c1-420)"; echo "      reports: $(ls $D | grep -v -x -F "$had" | tr '\n' ' ' | cut -c1-200); our processes: $(pgrep -f -- "$2" | wc -l | tr -d ' ')"; had=$(ls $D); shot "$which-$1"; }
for which in ${WHO:-old trial chrome}; do
  had=$(ls $D)
  start() { case $which in chrome) (open -na 'Google Chrome' --args --user-data-dir=/tmp/c-crash --no-first-run --no-default-browser-check --disable-search-engine-choice-screen "http://127.0.0.1:8765/second.html" > /dev/null 2>&1 < /dev/null) & sleep 10;;
    *) rm -rf /tmp/m; mkdir /tmp/m; ditto -xk /tmp/$which.zip /tmp/m; open /tmp/m/Hemoglobin.app; sleep 5;; esac; events "set frontmost of process \"$who\" to true" > /dev/null; events "set position of window 1 of process \"$who\" to {5, 30}" > /dev/null; events "set size of window 1 of process \"$who\" to {760, 560}" > /dev/null; hands key 37 cmd wait 400 type "http://127.0.0.1:8765/second.html" key 36 wait 2500; }
  case $which in chrome) who='Google Chrome'; page='Google Chrome Helper (Renderer)'; all='Google Chrome'; rm -rf /tmp/c-crash;; *) [ -f /tmp/$which.zip ] || continue; who=hemo; page='hemo --page'; all='hemo'; rm -rf "$HOME/Library/Application Support/hemo" ~/Library/Caches/hemo;; esac
  echo "  $which"; start; seen 'before' "$all"
  for sign in ${SIGNS-SEGV ILL ABRT}; do pkill -$sign -f -- "$page"; sleep 9; seen "pages-$sign" "$all"; hands key 53 wait 500; events "set frontmost of process \"$who\" to true" > /dev/null; hands key 15 cmd wait 3000; echo "      and Command+R: $(events "get name of window 1 of process \"$who\"")"; done
  [ $which = chrome ] || { sleep 20; pkill -SEGV -f -- 'hemo --cocoa'; sleep 9; seen 'windows' "$all"; echo "      now: $(events "get {name, position, size} of window 1 of process \"$who\"")"; sleep 31; seen 'windows-40-s-later' "$all"
    pkill -ABRT -f -- 'hemo --cocoa'; sleep 6; seen 'windows-once-more' "$all"; pkill -x hemo; sleep 2
    start; pkill -SEGV -f -- 'hemo --cocoa'; sleep 40; seen 'windows-right-after-a-start' "$all"; hands key 53 wait 500; pkill -x hemo; sleep 2; start; sleep 22; pkill -KILL -f -- 'hemo --cocoa'; sleep 7; seen 'windows-by-force' "$all"; pkill -x hemo; sleep 2; start; }
  case $which in chrome) pkill -SEGV -x 'Google Chrome';; *) kill -SEGV $(pgrep -f 'running/[0-9]*/hemo' | head -1);; esac; sleep 9; seen 'the-browser' "$all"; hands key 53 wait 500; pkill -f 'Google Chrome'; pkill hemo; sleep 2
done; rm -rf /tmp/m "$HOME/Library/Application Support/hemo" ~/Library/Caches/hemo; true
