#!/bin/bash
. .github/mac-tools.sh; set +u; C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'
echo '<!doctype html><html lang=en><title>x</title><textarea id=t style="position: absolute; left: 0; top: 0; width: 500px; height: 300px; font: 20px/30px monospace"></textarea><script>t.focus(); const say = () => document.title = `[${t.value.replaceAll("\n", "/")}]`; t.oninput = say; onkeydown = () => setTimeout(say, 50); say()</script>' > site/typing.html
[ -f /tmp/trial.zip ] || [ ! -f hemo ] || { make_app; ditto -ck --keepParent out/Hemoglobin.app /tmp/trial.zip; rm -rf out/Hemoglobin.app; }; case " ${WHO:-old} " in *' old '*) curl -fsSL -o /tmp/old.zip https://github.com/G-man3207/Hemoglobin/releases/download/v${OLD:-0.6.6}/Hemoglobin-macos-arm64.zip;; esac
for k in NSAutomaticPeriodSubstitutionEnabled NSAutomaticQuoteSubstitutionEnabled NSAutomaticDashSubstitutionEnabled NSAutomaticSpellingCorrectionEnabled NSAutomaticCapitalizationEnabled; do echo "  $k: $(defaults read -g $k 2>&1 | grep -v "not exist" | tail -1)"; done
for which in ${WHO:-old trial chrome safari textedit}; do
  case $which in chrome) W='process "Google Chrome"'; ("$C" --user-data-dir=/tmp/c-typing --no-first-run --no-default-browser-check --disable-search-engine-choice-screen "http://127.0.0.1:8765/typing.html" > /dev/null 2>&1 < /dev/null) & sleep 10;;
    safari) W='process "Safari"'; open -a Safari http://127.0.0.1:8765/typing.html; sleep 8;;
    textedit) W='process "TextEdit"'; echo > /tmp/typing.txt; open -a TextEdit /tmp/typing.txt; sleep 4;;
    *) [ -f /tmp/$which.zip ] || continue; W=$US; rm -rf "$HOME/Library/Application Support/hemo" /tmp/m; mkdir /tmp/m; ditto -xk /tmp/$which.zip /tmp/m; open /tmp/m/Hemoglobin.app; sleep 6; hands key 37 cmd wait 300 type "http://127.0.0.1:8765/typing.html" key 36 wait 1500;; esac
  events "set frontmost of $W to true" > /dev/null; events "set position of window 1 of $W to {5, 30}" > /dev/null; sleep 0.5; hands click 200 280 wait 400; echo "  $which"
  text() { if [ $which = textedit ]; then events "get value of text area 1 of scroll area 1 of window 1 of $W"; else events "get name of window 1 of $W" | sed 's/ — Hemoglobin//; s/ - Google Chrome//'; fi; }
  one() { hands key 0 cmd key 51 wait 150 "${@:2}" wait 500; echo "    $1: $(text)"; }
  one 'two spaces quickly' type one key 49 wait 60 key 49 wait 60 type two key 49
  one 'two spaces slowly' type one key 49 wait 900 key 49 wait 60 type two key 49
  one 'quotes' key 39 shift type one key 39 shift key 49 type it key 39 type s key 49
  one 'two dashes' type one key 49 key 27 key 27 key 49 type two key 49
  one 'three dots' type one key 47 key 47 key 47 key 49
  one 'a typo' type teh key 49 type wrold key 49 type of key 49
  one 'after a full stop' type one key 47 key 49 type two key 49 type three key 49
  one 'one and a half' type 1 key 44 type 2 key 49
  shot "$which"
  case $which in chrome) pkill -f 'Google Chrome'; sleep 1; rm -rf /tmp/c-typing;; safari) pkill Safari;; textedit) pkill TextEdit;; *) pkill -x hemo;; esac; sleep 2
done; rm -rf /tmp/m "$HOME/Library/Application Support/hemo"; true
