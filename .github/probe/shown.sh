#!/bin/bash
. .github/mac-tools.sh; set +u; P=.github/probe; C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'; cc -O1 -fobjc-arc -framework Cocoa -framework Carbon -o /tmp/shown $P/shown.m 2>&1 | grep -A3 error
[ -f /tmp/trial.zip ] || [ ! -f hemo ] || { make_app; ditto -ck --keepParent out/Hemoglobin.app /tmp/trial.zip; rm -rf out/Hemoglobin.app; }; case " ${WHO:-old} " in *' old '*) curl -fsSL -o /tmp/old.zip https://github.com/G-man3207/Hemoglobin/releases/download/v${OLD:-0.6.6}/Hemoglobin-macos-arm64.zip;; esac
for which in ${WHO:-old trial chrome safari}; do echo "  $which"
  case $which in chrome) name='Google Chrome'; ("$C" --user-data-dir=/tmp/c-shown --no-first-run --no-default-browser-check --disable-search-engine-choice-screen "http://127.0.0.1:8765/second.html" > /dev/null 2>&1 < /dev/null) & sleep 10;; safari) name=Safari; open -a Safari "http://127.0.0.1:8765/second.html"; sleep 8;;
    *) [ -f /tmp/$which.zip ] || continue; name=hemo; rm -rf "$HOME/Library/Application Support/hemo" /tmp/m; mkdir /tmp/m; ditto -xk /tmp/$which.zip /tmp/m; open /tmp/m/Hemoglobin.app; sleep 6;; esac
  /tmp/shown "$name" ABC Swedish-Pro German French SwissGerman Spanish-ISO Italian-Pro Czech Russian Dvorak
  case $which in chrome) pkill -f 'Google Chrome';; safari) pkill Safari;; *) pkill -x hemo;; esac; sleep 2
done; rm -rf /tmp/m "$HOME/Library/Application Support/hemo"; true
