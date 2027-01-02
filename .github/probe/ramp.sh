#!/bin/bash
. .github/mac-tools.sh; set +u
P=.github/probe; clang -fobjc-arc -framework Cocoa -Wno-objc-method-access -o /tmp/screen2 $P/screen2.m 2>&1 | grep error; make_app; A=$PWD/out/Hemoglobin.app; rm -rf "$HOME/Library/Application Support/hemo"
cp $P/px-*.html site/; defaults read -g AppleFontSmoothing 2>&1 | tail -1; '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome' --version; defaults read /Applications/Safari.app/Contents/Info CFBundleShortVersionString
go() { hands key 37 cmd wait 300 type "$1" key 36 wait ${2:-1500}; }
C="--user-data-dir=/tmp/chrome-ramp --no-first-run --no-default-browser-check --disable-features=Translate --window-position=0,30 --window-size=2300,1300"
U=http://127.0.0.1:8765
for fine in 1 0; do
  /tmp/screen2 2400 1400 $fine 0 0 main & second=$!; sleep 7; /tmp/screen2; f=$([ $fine = 1 ] && echo sharp || echo plain)
  open $A; sleep 5; events "set position of window 1 of $US to {0, 30}" > /dev/null; events "set size of window 1 of $US to {2300, 1300}" > /dev/null; sleep 1; echo "  ours: $(place)"
  open -na 'Google Chrome' --args $C about:blank; sleep 7
  while read -r name page; do case $page in http*) ;; *) page="$U/$page";; esac
    for who in ours chrome; do
      case $who in ours) open -a $A "$page"; sleep 3;; chrome) open -na 'Google Chrome' --args $C "$page"; sleep 3;; safari) open -a Safari "$page"; sleep 3; events 'set position of window 1 of process "Safari" to {0, 30}' > /dev/null; events 'set size of window 1 of process "Safari" to {2300, 1300}' > /dev/null; sleep 1;; esac; case $page in https*) sleep 5;; esac
      hands move 2390 1390 wait 300; screencapture -x -D 1 "out/$who-$name-$f.png"
    done
  done <<'L'
ramp px-ramp.html
more px-more.html
ramp-grey px-ramp-grey.html
rows-arial px-rows.html?f=Arial&w=400
rows-system px-rows.html?f=system-ui&w=400
rows-system-bold px-rows.html?f=system-ui&w=700
rows-white px-rows.html?f=Arial&w=400&ink=fff&paper=000
text px-text.html
wiki https://en.wikipedia.org/wiki/Tea
github https://github.com/G-man3207/Hemoglobin
L
  pkill hemo; osascript -e 'quit app "Safari"' -e 'quit app "Google Chrome"' 2>/dev/null; sleep 2; pkill -f chrome-ramp; kill $second; sleep 3
done
for f in out/*.png; do sips -g pixelWidth -g pixelHeight $f | tail -2 | tr '\n' ' '; echo $f; done; rm -rf out/Hemoglobin.app; true
