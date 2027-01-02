#!/bin/bash
. .github/mac-tools.sh; set +u; C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'
echo '<!doctype html><html lang=ja><title>x</title><textarea id=t style="position: absolute; left: 0; top: 0; width: 500px; height: 300px; font: 20px/30px monospace"></textarea><script>t.focus(); const say = () => document.title = `[${t.value}]`; t.oninput = say; onkeydown = () => setTimeout(say, 50); say()</script>' > site/kana.html
[ -f /tmp/trial.zip ] || [ ! -f hemo ] || { make_app; ditto -ck --keepParent out/Hemoglobin.app /tmp/trial.zip; rm -rf out/Hemoglobin.app; }; case " ${WHO:-old} " in *' old '*) curl -fsSL -o /tmp/old.zip https://github.com/G-man3207/Hemoglobin/releases/download/v${OLD:-0.6.6}/Hemoglobin-macos-arm64.zip;; esac
J=com.apple.inputmethod.Kotoeri.RomajiTyping.Japanese; choose() { osascript -l JavaScript .github/probe/choose.js "$1"; }; choose $J; sleep 2.5; choose com.apple.keylayout.ABC; sleep 0.5; echo "  the input method: $(ps -axo comm | grep -i 'inputmethod\|JapaneseIM' | sed 's|.*/||' | sort -u | tr '\n' ' ')"
for which in ${WHO:-old trial chrome textedit}; do
  case $which in chrome) W1='process "Google Chrome"'; ("$C" --user-data-dir=/tmp/c-kana --no-first-run --no-default-browser-check --disable-search-engine-choice-screen "http://127.0.0.1:8765/kana.html" > /dev/null 2>&1 < /dev/null) & sleep 10;;
    textedit) W1='process "TextEdit"'; echo > /tmp/kana.txt; open -a TextEdit /tmp/kana.txt; sleep 4;;
    *) [ -f /tmp/$which.zip ] || continue; W1=$US; rm -rf "$HOME/Library/Application Support/hemo" /tmp/m; mkdir /tmp/m; ditto -xk /tmp/$which.zip /tmp/m; open /tmp/m/Hemoglobin.app; sleep 6; hands key 37 cmd wait 300 type "http://127.0.0.1:8765/kana.html" key 36 wait 1500;; esac
  events "set frontmost of $W1 to true" > /dev/null; events "set position of window 1 of $W1 to {5, 30}" > /dev/null; sleep 0.5; hands click 200 250 wait 400
  text() { if [ $which = textedit ]; then events "get value of text area 1 of scroll area 1 of window 1 of $W1"; else events "get name of window 1 of $W1" | sed 's/ — Hemoglobin//; s/ - Google Chrome//'; fi; }
  for how in warm fresh; do for W in ${W:-1500 300}; do said=
    for i in 1 2 3 4 5 6; do
      [ $how = fresh ] && { pkill -f JapaneseIM; sleep 0.7; }
      hands key 0 cmd key 51; choose $J > /dev/null; hands wait $W type 'nihongo' wait 900; said="$said $(text)"; hands key 36 wait 200 key 36 wait 200; choose com.apple.keylayout.ABC > /dev/null; sleep 0.4
    done; echo "  $which, $how, typed $W ms after the choice:$said"
  done; done; shot "$which"
  case $which in chrome) pkill -f 'Google Chrome'; sleep 1; rm -rf /tmp/c-kana;; textedit) pkill TextEdit;; *) pkill -x hemo;; esac; sleep 2
done; rm -rf /tmp/m "$HOME/Library/Application Support/hemo"; true
