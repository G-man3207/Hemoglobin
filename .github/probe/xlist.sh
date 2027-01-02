#!/bin/bash
. .github/mac-tools.sh
cp .github/probe/xlist.html site/; echo '<!doctype html><title>x</title><script>document.title = (matchMedia("(prefers-reduced-motion: reduce)").matches ? "less motion" : "all motion") + "."</script>' > site/less.html; cc -O2 -fobjc-arc -framework Cocoa -framework ScreenCaptureKit -framework CoreMedia -framework CoreVideo -o /tmp/xrows .github/probe/xrows.m 2>&1 | grep error
[ -f /tmp/trial.zip ] || { make_app; ditto -ck --keepParent out/Hemoglobin.app /tmp/trial.zip; rm -rf out/Hemoglobin.app; }; curl -fsSL -o /tmp/old.zip https://github.com/G-man3207/Hemoglobin/releases/download/v${OLD:-0.6.3}/Hemoglobin-macos-arm64.zip
[ -n "$SHARP" ] && { clang -fobjc-arc -framework Cocoa -Wno-objc-method-access -o /tmp/screen2 .github/probe/screen2.m 2>&1 | grep error; /tmp/screen2 1440 900 1 0 0 main & second=$!; sleep 6; export FINE=2; /tmp/screen2; }
motion() { defaults write com.apple.universalaccess reduceMotion -bool $1 2>&1; killall cfprefsd 2> /dev/null; sleep 1.5; echo "--- less motion: $(osascript -l JavaScript -e 'ObjC.import("AppKit"); $.NSWorkspace.sharedWorkspace.accessibilityDisplayShouldReduceMotion')"; }
for turn in ${TURNS:-1 2}; do for less in ${LESS:-false true}; do [ $less = asis ] || motion $less; for which in old trial; do
  rm -rf "$HOME/Library/Application Support/hemo" ~/Library/Caches/hemo /tmp/m; mkdir /tmp/m; ditto -xk /tmp/$which.zip /tmp/m; open /tmp/m/Hemoglobin.app; sleep 5
  [ $which-$turn = old-1 ] && /tmp/m/Hemoglobin.app/Contents/MacOS/hemo --version; events "set position of window 1 of $US to {25, 40}" > /dev/null; events "set size of window 1 of $US to {973, 640}" > /dev/null
  hands key 37 cmd wait 300 type "http://127.0.0.1:8765/less.html" key 36 wait 1500; echo "  a page hears: $(events "get name of window 1 of $US" | cut -d. -f1)"
  for how in 'wheel 5 125' 'fingers 24 16.6'; do
    hands key 37 cmd wait 300 type "http://127.0.0.1:8765/xlist.html?photos=1" key 36 wait 3000; read -r x y w h <<< "$(place)"; [ $turn = 1 ] && shot "xlist-$which-$less-${how%% *}"
    /tmp/xrows /tmp/rows.bin $x $((y + 136)) $((h - 156)) 32 ${SECONDS_EACH:-14} $how 2>&1 | grep -v "pictures$"; python3 .github/probe/xseams.py /tmp/rows.bin $((h - 156)) "$which, ${how%% *}"; gzip -c /tmp/rows.bin > "out/rows-$which-$turn-$less-${how%% *}.gz"
  done; hands key 12 cmd wait 2500
done; done; done; rm -rf /tmp/m "$HOME/Library/Application Support/hemo" ~/Library/Caches/hemo; [ -n "$SHARP" ] && kill $second; true
