#!/bin/bash
. .github/mac-tools.sh; set +u; C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'; H="$HOME/Library/Application Support/hemo"; U=http://127.0.0.1:8765
python3 - <<'PY'
fill = lambda what, n: ''.join(f'<p>{what} number {i}, of which there are many.</p>' for i in range(n))
open('site/arrive.html', 'w').write('<!doctype html><html lang=en><title>Tea shop</title><h1>Tea and more</h1><p><a href="#prices">To the prices</a></p><p>We sell fresh tea.</p>' + fill('First thing', 40) + '<h2 id=prices>Prices of tea</h2><p>Assam costs three.</p>' + fill('Second thing', 40))
PY
echo '<!doctype html><title>Before</title><p><a href="arrive.html">The shop</a>' > site/before.html
limit() { perl -e 'alarm shift; exec @ARGV' "$@"; }; vo() { limit 10 osascript -e "tell application \"VoiceOver\" to $1" 2>&1; }; last() { vo 'get content of last phrase' | cut -c1-110; }
defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys -dict-add 164 '{ enabled = 0; }'; defaults write com.apple.HIToolbox AppleDictationAutoEnable -int 0; defaults write com.apple.VoiceOver4/default SCREnableAppleScript -bool YES
for d in com.apple.VoiceOverTraining com.apple.VoiceOver4/default; do defaults write $d doNotShowSplashScreen -bool true; done
sudo -n bash -c 'mkdir -p /private/var/db/Accessibility; printf a > /private/var/db/Accessibility/.VoiceOverAppleScriptEnabled'
said() { local code=${1%% *} held=; for m in ${1#"$code"}; do case $m in ctrl) held+=', control down';; alt) held+=', option down';; cmd) held+=', command down';; shift) held+=', shift down';; esac; done
  for ((i = 0; i < ${2:-1}; i++)); do events "key code $code using {${held:2}}" > /dev/null; sleep 1.2; last; done; }
under() { vo 'tell vo cursor to get text under cursor' | cut -c1-90; }
into() { hands click 700 150 wait 900; said '125 ctrl alt shift' > /dev/null; said '115 ctrl alt' > /dev/null; }
rm -rf /tmp/m; mkdir /tmp/m; ditto -xk /tmp/trial.zip /tmp/m
for which in chrome ${WAYS:-plain s b sb f sbf n sbn}; do
  case $which in chrome) W1='process "Google Chrome"'; ("$C" --user-data-dir=/tmp/c-ar --no-first-run --no-default-browser-check --disable-search-engine-choice-screen --force-renderer-accessibility "$U/arrive.html" > /dev/null 2>&1 < /dev/null) & sleep 9;;
    *) W1=$US; rm -rf "$H"; (HEMO_VO=$which /tmp/m/Hemoglobin.app/Contents/MacOS/hemo "$U/arrive.html" > /dev/null 2>&1 < /dev/null) & sleep 7;; esac
  echo "=== $which"; events "set position of window 1 of $W1 to {5, 30}" > /dev/null; events "set size of window 1 of $W1 to {1000, 700}" > /dev/null
  pgrep -x VoiceOver > /dev/null || { /System/Library/CoreServices/VoiceOver.app/Contents/MacOS/VoiceOverStarter > /dev/null 2>&1 & (for i in $(seq 160); do events 'tell process "UserNotificationCenter" to click button "Allow" of window 1' > /dev/null; sleep 2.5; done) & yes=$!; sleep 14; }
  events "set frontmost of $W1 to true" > /dev/null; sleep 1.5
  for k in 1 2; do hands key 37 cmd wait 300 type "$U/before.html?$k" key 36 wait 3000; into; said '37 ctrl alt cmd' > /dev/null; echo "  on: $(under)"; said '49 ctrl alt' > /dev/null; sleep 1.2; echo "  after 2.5 s: $(last) | under: $(under)"; sleep 3; echo "  after 6 s: $(last) | under: $(under)"; echo "  on: $(said '124 ctrl alt' 2 | tr '\n' '|')"; done
  [ $which = chrome ] || { hands key 37 cmd wait 300 type "$U/arrive.html?$k" key 36 wait 3500; into; said '37 ctrl alt cmd' > /dev/null; echo "  a link into the page, on: $(under)"; said '49 ctrl alt' > /dev/null; sleep 1; echo "  pressed: $(last) | under: $(under)"; echo "  on: $(said '124 ctrl alt' 2 | tr '\n' '|')"; }
  case $which in chrome) pkill -f 'Google Chrome'; sleep 1; rm -rf /tmp/c-ar;; *) hands key 12 cmd wait 1500; pkill -x hemo;; esac; sleep 1.5; done
kill $yes; vo quit; sleep 2; pkill -x VoiceOver; rm -rf /tmp/m "$H"; true
