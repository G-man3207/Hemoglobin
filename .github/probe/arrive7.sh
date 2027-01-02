#!/bin/bash
. .github/mac-tools.sh; set +u; P=.github/probe; C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'; H="$HOME/Library/Application Support/hemo"; U=http://127.0.0.1:8765; csrutil status
python3 - <<'PY'
fill = lambda what, n: ''.join(f'<p>{what} number {i}, of which there are many.</p>' for i in range(n))
open('site/arrive.html', 'w').write('<!doctype html><html lang=en><title>Tea shop</title><style>body { font: 20px/30px system-ui; margin: 30px }</style><h1>Tea shop</h1><p><a href="#prices">To the prices</a></p><p><a href="#story">To the story</a></p><p><a href="#who">To the form</a></p>' + fill('First thing', 40) + '<h2 id=prices>Prices of tea</h2><p>Assam costs three.</p>' + fill('Second thing', 40) + '<p id=story>The story begins in a harbour.</p><p>Then came the rain.</p>' + fill('Third thing', 40) + '<p><label>Your name <input id=who></label></p><p>The end.</p>' + fill('Last thing', 20))
PY
echo '<!doctype html><title>Before</title><p><a href="arrive.html#prices">Prices in the shop</a><p><a href="arrive.html">The shop</a>' > site/before.html
clang -o /tmp/vowords $P/vowords.c 2>&1 | grep error; swiftc -o /tmp/heard $P/heard.swift 2>&1 | grep error
V=/System/Library/CoreServices/VoiceOver.app/Contents/MacOS/VoiceOver; otool -L $V | awk '{print $1}' | grep -i 'screenreader\|accessib\|voiceover\|HIServices\|ApplicationServices' > /tmp/linked; ls -d /System/Library/PrivateFrameworks/*ScreenReader* /System/Library/PrivateFrameworks/*ccessibility* 2>/dev/null | tr '\n' ' '; echo
{ strings -a $V; /tmp/vowords $(cat /tmp/linked) $(for f in /System/Library/PrivateFrameworks/ScreenReader*.framework; do echo "$f/$(basename $f .framework)"; done) /System/Library/Frameworks/ApplicationServices.framework/Frameworks/HIServices.framework/HIServices; } 2>&1 | grep -E '^AX[A-Za-z]+$' | sort -u > /tmp/words
echo "its words: $(wc -l < /tmp/words)"; grep -E '(Changed|Complete|Created|Destroyed|Moved|Resized|Opened|Closed|Requested|Updated|Expanded|Collapsed|Activated|Deactivated|Hidden|Shown|Miniaturized|Loaded|Began|Ended|Anchor|Notification|Loading|Occurred|Failed|Arrived|Navigated|Finished|Started|Cancelled|Canceled|Appeared|Disappeared|Repositioned|Clicked|Pressed)$' /tmp/words | tr '\n' ' '; echo; cp /tmp/words out/words.txt; cp /tmp/words /tmp/names
limit() { perl -e 'alarm shift; exec @ARGV' "$@"; }; vo() { limit 10 osascript -e "tell application \"VoiceOver\" to $1" 2>&1; }; last() { vo 'get content of last phrase' | cut -c1-170; }
defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys -dict-add 164 '{ enabled = 0; }'; defaults write com.apple.HIToolbox AppleDictationAutoEnable -int 0; defaults write com.apple.VoiceOver4/default SCREnableAppleScript -bool YES
for d in com.apple.VoiceOverTraining com.apple.VoiceOver4/default; do defaults write $d doNotShowSplashScreen -bool true; done
sudo -n bash -c 'mkdir -p /private/var/db/Accessibility; printf a > /private/var/db/Accessibility/.VoiceOverAppleScriptEnabled'
PRESS="osascript -e 'tell application \"System Events\" to key code 49 using {control down, option down}'"
said() { local code=${1%% *} held=; for m in ${1#"$code"}; do case $m in ctrl) held+=', control down';; alt) held+=', option down';; cmd) held+=', command down';; shift) held+=', shift down';; esac; done
  for ((i = 0; i < ${2:-1}; i++)); do events "key code $code using {${held:2}}" > /dev/null; sleep 1.3; echo "        $(last)"; done; }
under() { vo 'tell vo cursor to get text under cursor' | cut -c1-120; }
into() { hands click 700 150 wait 900; said '125 ctrl alt shift' > /dev/null; said '115 ctrl alt' > /dev/null; }
for which in ${WHO:-chrome trial}; do
  case $which in chrome) W1='process "Google Chrome"'; ("$C" --user-data-dir=/tmp/c-ar --no-first-run --no-default-browser-check --disable-search-engine-choice-screen --force-renderer-accessibility "$U/arrive.html" > /dev/null 2>&1 < /dev/null) & sleep 9;; *) [ -f /tmp/$which.zip ] || continue; W1=$US; rm -rf "$H" /tmp/m; mkdir /tmp/m; ditto -xk /tmp/$which.zip /tmp/m; open -a /tmp/m/Hemoglobin.app $U/arrive.html; sleep 7;; esac
  echo "=== $which"; pid=$(events "get unix id of $W1"); events "set position of window 1 of $W1 to {5, 30}" > /dev/null; events "set size of window 1 of $W1 to {1000, 700}" > /dev/null
  pgrep -x VoiceOver > /dev/null || { /System/Library/CoreServices/VoiceOver.app/Contents/MacOS/VoiceOverStarter > /dev/null 2>&1 & (for i in $(seq 120); do events 'tell process "UserNotificationCenter" to click button "Allow" of window 1' > /dev/null; sleep 2.5; done) & yes=$!; sleep 14; }
  events "set frontmost of $W1 to true" > /dev/null; sleep 1.5
  for link in 1 2; do hands key 37 cmd wait 300 type "$U/arrive.html?$link" key 36 wait 3500; into; echo "    link $link:"; said '37 ctrl alt cmd' $link; echo '      pressed:'; /tmp/heard $pid 4 "$PRESS"; echo "        $(last) | under its cursor: $(under)"; done
  for link in 1 2; do echo "    from another page, link $link"; hands key 37 cmd wait 300 type "$U/before.html?$link" key 36 wait 3000; into; said '37 ctrl alt cmd' $link; /tmp/heard $pid 7 "$PRESS"; echo "        $(last) | under its cursor: $(under)"; said '124 ctrl alt' 2; done
  case $which in chrome) pkill -f 'Google Chrome'; sleep 1; rm -rf /tmp/c-ar;; *) hands key 12 cmd wait 2000; pkill -x hemo;; esac; sleep 2; done
kill $yes; vo quit; sleep 2; pkill -x VoiceOver; rm -rf /tmp/m "$H"; true
