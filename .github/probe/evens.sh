#!/bin/bash
. .github/mac-tools.sh; set +u; P=.github/probe
cp $P/evens.html site/; cc -O2 -fobjc-arc -framework Cocoa -framework ScreenCaptureKit -framework CoreMedia -framework CoreVideo -o /tmp/xrows $P/xrows.m 2>&1 | grep error
[ -f /tmp/trial.zip ] || { make_app; ditto -ck --keepParent out/Hemoglobin.app /tmp/trial.zip; rm -rf out/Hemoglobin.app; }; curl -fsSL -o /tmp/old.zip https://github.com/G-man3207/Hemoglobin/releases/download/v${OLD:-0.6.3}/Hemoglobin-macos-arm64.zip
defaults write com.apple.universalaccess reduceMotion -bool false; killall cfprefsd 2> /dev/null; sleep 1.5; system_profiler SPDisplaysDataType | grep -i "resolution\|refresh\|looks"
C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'; u=0
[ -n "${RATE:-}" ] && { export RATE; clang -fobjc-arc -framework Cocoa -Wno-objc-method-access -o /tmp/screen2 $P/screen2.m 2>&1 | grep error; /tmp/screen2 1440 900 1 0 0 main & second=$!; sleep 6; /tmp/screen2; }
[ -n "$WHEELS" ] && HOWS=$(printf 'wheel 3 100\nwheel 1 60')
for v in ${WHICH:-}; do case $v in 0.*) curl -fsSL -o /tmp/$v.zip https://github.com/G-man3207/Hemoglobin/releases/download/v$v/Hemoglobin-macos-arm64.zip;; esac; done
for turn in ${TURNS:-1 2}; do for which in ${WHICH:-old trial chrome safari}; do
  case $which in
    chrome) who='Google Chrome'; ("$C" --user-data-dir=/tmp/c --no-first-run --no-default-browser-check --disable-search-engine-choice-screen "http://127.0.0.1:8765/second.html" > /dev/null 2>&1 < /dev/null) & sleep 10;;
    safari) who=Safari; open -a Safari "http://127.0.0.1:8765/second.html"; sleep 8;;
    held) who=hemo; rm -rf "$HOME/Library/Application Support/hemo" ~/Library/Caches/hemo /tmp/m; mkdir /tmp/m; ditto -xk /tmp/trial.zip /tmp/m; (HEMO_HOLD=1 /tmp/m/Hemoglobin.app/Contents/MacOS/hemo > /dev/null 2>&1 < /dev/null) & sleep 6;;
    *) who=hemo; rm -rf "$HOME/Library/Application Support/hemo" ~/Library/Caches/hemo /tmp/m; mkdir /tmp/m; ditto -xk /tmp/$which.zip /tmp/m; open /tmp/m/Hemoglobin.app; sleep 5;;
  esac
  W="window 1 of (first process whose name is \"$who\" and background only is false)"; events "set frontmost of process \"$who\" to true" > /dev/null; events "set position of $W to {25, 40}" > /dev/null; events "set size of $W to {973, 640}" > /dev/null; sleep 1
  while read -r how <&3; do
    u=$((u + 1)); hands key 37 cmd wait 400 type "http://127.0.0.1:8765/evens.html?$((100 + u))" key 36 wait 2500; read -r x y w h <<< "$(events "get {position, size} of $W" | tr -d ,)"; [ "$turn-$how" = "1-wheel 3 100" ] && shot "evens-$which"
    /tmp/xrows /tmp/rows.bin $x $((y + 150)) $((h - 175)) 32 ${SECONDS_EACH:-9} $how 2>&1 | grep -v "pictures$"; python3 $P/evens.py /tmp/rows.bin $((h - 175)) "$which, $how" $([[ $how = steady* ]] && echo fingers); cat /tmp/rows.bin /tmp/rows.bin.turns | gzip -c > "out/evens-$which-$turn-${how// /-}.gz"
    ls /tmp/pace-*.txt > /dev/null 2>&1 && { cat /tmp/pace-*.txt | python3 -c "
import sys; L = [tuple(map(int, l.split())) for l in sys.stdin if len(l.split()) == 2]
of = lambda i, p: sorted(x[i] for x in L)[min(len(L) - 1, int(len(L) * p))] / 10
print(f'    {len(L)} pictures came to macOS', ', '.join(f'{int(p * 100)} %: {of(0, p):.1f}' for p in (.05, .25, .5, .75, .9, .95, .99)), 'ms after their beat; after the last one', ', '.join(f'{of(1, p):.1f}' for p in (.05, .5, .95)))"; rm -f /tmp/pace-*.txt; }
  done 3<<< "${HOWS:-$(printf 'steady 10 8.333\nsteady 12 11.111\nsteady 4 8.333\nwheel 3 100\nwheel 1 60')}"
  case $which in chrome) pkill -f 'Google Chrome';; safari) pkill Safari;; *) hands key 12 cmd;; esac; sleep 3
done; done; [ -n "${second:-}" ] && kill $second; rm -rf /tmp/m "$HOME/Library/Application Support/hemo" ~/Library/Caches/hemo; true
