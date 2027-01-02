#!/bin/bash
. .github/mac-tools.sh; set +u; P=.github/probe; C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'; cp $P/layouts.html site/
cc -O1 -fobjc-arc -framework Cocoa -framework Carbon -o /tmp/layouts $P/layouts.m 2>&1 | grep -A3 'error'
[ -f /tmp/trial.zip ] || [ ! -f hemo ] || { make_app; ditto -ck --keepParent out/Hemoglobin.app /tmp/trial.zip; rm -rf out/Hemoglobin.app; }; case " ${WHO:-old} " in *' old '*) curl -fsSL -o /tmp/old.zip https://github.com/G-man3207/Hemoglobin/releases/download/v${OLD:-0.6.6}/Hemoglobin-macos-arm64.zip;; esac
K=${KEYBOARDS:-ABC Swedish-Pro German French Spanish-ISO Italian-Pro Norwegian Danish Finnish SwissGerman PolishPro Czech Hungarian Turkish-Standard Portuguese Brazilian-Pro British Canadian-CSA Dvorak DVORAK-QWERTYCMD Colemak Russian RussianWin Ukrainian Greek Hebrew Arabic Thai Persian Devanagari}
begin() {
  case $which in chrome) name='Google Chrome'; app='Google Chrome'; ("$C" --user-data-dir=/tmp/c-layouts --no-first-run --no-default-browser-check --disable-search-engine-choice-screen "http://127.0.0.1:8765/second.html" > /dev/null 2>&1 < /dev/null) & sleep 10;;
    safari) name=Safari; app=Safari; open -a Safari "http://127.0.0.1:8765/second.html"; sleep 8;;
    *) [ -f /tmp/$which.zip ] || continue; name=hemo; rm -rf "$HOME/Library/Application Support/hemo" ~/Library/Caches/hemo /tmp/m; mkdir /tmp/m; ditto -xk /tmp/$which.zip /tmp/m; app=/tmp/m/Hemoglobin.app; open $app; sleep 6;; esac
  events "set frontmost of process \"$name\" to true" > /dev/null; }
finish() { case $which in chrome) pkill -f 'Google Chrome'; sleep 1; rm -rf /tmp/c-layouts;; safari) pkill Safari;; *) pkill -x hemo;; esac; sleep 2; }
for which in ${WHO:-old trial chrome safari}; do case $which in chrome|safari) ;; *) [ -f /tmp/$which.zip ] || continue;; esac; echo "  $which"; begin
  for k in $K; do /tmp/layouts "$name" "$app" http://127.0.0.1:8765/layouts.html com.apple.keylayout.$k; [ $? = 3 ] && { finish; begin; }; done; shot "$which-end"; finish
done; rm -rf /tmp/m "$HOME/Library/Application Support/hemo" ~/Library/Caches/hemo; true
