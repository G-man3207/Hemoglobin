#!/bin/bash
. .github/mac-tools.sh; set +u; P=.github/probe; H="$HOME/Library/Application Support/hemo"; U=http://127.0.0.1:8765; C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'
swiftc -o /tmp/heard $P/heard.swift 2>&1 | grep error; swiftc -o /tmp/says9 $P/says9.swift 2>&1 | grep error; printf '%s\n' AXFocusedUIElementChanged AXLoadComplete AXElementBusyChanged AXUIElementDestroyed AXSelectedTextChanged AXFocusedWindowChanged AXLayoutChanged AXTitleChanged AXCreated > /tmp/names
python3 - <<'PY'
P = dict(link='<p>Read <a href=y>the whole story</a> today.</p>', head='<h1>Tea shop</h1><p><a href=y>Prices</a></p>', field='<label>Email <input value=ab></label>', button='<button>Send</button>', plain='<p>Only words here.</p><p><a href=y>One link</a></p>')
for n, b in P.items(): open(f'site/s9-{n}.html', 'w').write(f'<!doctype html><html lang=en><meta charset=utf-8><title>{n}</title><style>body {{ font: 18px sans-serif; padding: 90px 30px }}</style>{b}<p>And some words behind it.</p>')
PY
for d in com.apple.VoiceOverTraining com.apple.VoiceOver4/default; do defaults write $d doNotShowSplashScreen -bool true; done; defaults write com.apple.VoiceOver4/default SCREnableAppleScript -bool YES; defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys -dict-add 164 '{ enabled = 0; }'; defaults write com.apple.HIToolbox AppleDictationAutoEnable -int 0
sudo -n bash -c 'mkdir -p /private/var/db/Accessibility; printf a > /private/var/db/Accessibility/.VoiceOverAppleScriptEnabled'
ph() { osascript -l JavaScript $P/phrases.js "$@" 2>&1; }
for which in ${WHO:-trial old chrome}; do
  case $which in chrome) W1='process "Google Chrome"'; ("$C" --user-data-dir=/tmp/c-s9 --no-first-run --no-default-browser-check --disable-search-engine-choice-screen --force-renderer-accessibility "$U/s9-plain.html" > /dev/null 2>&1 < /dev/null) & sleep 9;;
    *) [ -f /tmp/$which.zip ] || continue; W1=$US; rm -rf "$H" /tmp/m; mkdir /tmp/m; ditto -xk /tmp/$which.zip /tmp/m; open -a /tmp/m/Hemoglobin.app "$U/s9-plain.html"; sleep 7;; esac
  events "set position of window 1 of $W1 to {5, 30}" > /dev/null; events "set size of window 1 of $W1 to {1000, 700}" > /dev/null
  pgrep -x VoiceOver > /dev/null || { /System/Library/CoreServices/VoiceOver.app/Contents/MacOS/VoiceOverStarter > /dev/null 2>&1 & (for i in $(seq 700); do events 'tell process "UserNotificationCenter" to click button "Allow" of window 1' > /dev/null; sleep 2.5; done) & yes=$!; sleep 15; }
  echo "=== $which"; events "set frontmost of $W1 to true" > /dev/null; sleep 1.5; pid=$(events "get unix id of $W1"); (/tmp/heard $pid 4000 true > "out/$which.heard" 2>&1) & ear=$!
  k=0; for r in $(seq ${ROUNDS:-4}); do for name in link head field button plain; do k=$((k + 1)); echo "  $k $name: at $(perl -MTime::HiRes=time -e 'printf "%d", time * 1000') ms"
    hands key 37 cmd wait 500 type "$U/s9-$name.html" $([ -n "$FAST" ] && echo 'key 36' || echo 'wait 400'); echo "    Return: $(ph 2.6 $([ -n "$FAST" ] && echo -1 || echo 36))"; [ $((k % 2)) = 0 ] && { hands click 700 620 wait 700; echo "    a click: $(ph 0.3 -1)"; }; echo "    Tab: $(ph 1.6 48)"; echo "    $(/tmp/says9 $pid | head -1 | cut -c1-200)"; done; done
  kill $ear; case $which in chrome) pkill -f 'Google Chrome'; sleep 1; rm -rf /tmp/c-s9;; *) hands key 12 cmd wait 1500; pkill -x hemo;; esac; sleep 1.5; done
kill $yes; vo() { osascript -e "tell application \"VoiceOver\" to $1" 2>&1; }; vo quit; sleep 2; pkill -x VoiceOver; rm -rf /tmp/m "$H"; true
