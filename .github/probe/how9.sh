#!/bin/bash
. .github/mac-tools.sh; set +u; C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'; H="$HOME/Library/Application Support/hemo"; U=http://127.0.0.1:8765
echo '<!doctype html><html lang=en><title>Tea shop</title><h1>Tea and more</h1><p><a href="#prices">To the prices</a></p><p>We sell fresh tea.</p><p>One</p><p>Two</p><div style="height: 2000px"></div>' > site/arrive.html
echo '<!doctype html><title>Before</title><p><a href="arrive.html">The shop</a>' > site/before.html
cat > /tmp/inside.d <<'D'
BEGIN { printf("0 begins\n"); }
objc$target:SCRApplication*:-_webAreaWasLoaded?:entry { self->in = 1; self->deep = 0; }
objc$target:SCRApplication*:-_webAreaWasLoaded?:return { self->in = 0; printf("%d leaves _webAreaWasLoaded\n", walltimestamp / 1000000); }
objc$target:SCRApplication*::entry, objc$target:SCRWebArea*::entry, objc$target:SCRElement*::entry /self->in/ { self->deep++; printf("%d %*s[%s %s]\n", walltimestamp / 1000000, self->deep * 2, "", probemod, probefunc); }
objc$target:SCRApplication*::return, objc$target:SCRWebArea*::return, objc$target:SCRElement*::return /self->in/ { printf("%d %*s= %x\n", walltimestamp / 1000000, self->deep * 2, "", arg1); self->deep--; }
objc$target:SCRWebArea*:-_loadCompleteHandler?:entry, objc$target:SCRApplication*:-_elementWasDestroyed?:entry, objc$target:SCRApplication*:-_keyboardFocusDidChange?speakUpdatedItem?:entry, objc$target:SCRWebArea*:-pageLoadDidComplete:entry, objc$target:SCRWebArea*:-didLoadPage:entry, objc$target:SCRApplication*:-_updateVOCursorAfterReloadOfWebArea?:entry, objc$target:SCRApplication*:-_setVirtualFocusToKeyboardFocusSpeakOutput?autoDrillIntoContainers?:entry { printf("%d !! [%s %s] of %x with %x\n", walltimestamp / 1000000, probemod, probefunc, arg0, arg2); }
D
limit() { perl -e 'alarm shift; exec @ARGV' "$@"; }; vo() { limit 10 osascript -e "tell application \"VoiceOver\" to $1" 2>&1; }; last() { vo 'get content of last phrase' | cut -c1-110; }
defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys -dict-add 164 '{ enabled = 0; }'; defaults write com.apple.HIToolbox AppleDictationAutoEnable -int 0; defaults write com.apple.VoiceOver4/default SCREnableAppleScript -bool YES
for d in com.apple.VoiceOverTraining com.apple.VoiceOver4/default; do defaults write $d doNotShowSplashScreen -bool true; done
sudo -n bash -c 'mkdir -p /private/var/db/Accessibility; printf a > /private/var/db/Accessibility/.VoiceOverAppleScriptEnabled'
said() { local code=${1%% *} held=; for m in ${1#"$code"}; do case $m in ctrl) held+=', control down';; alt) held+=', option down';; cmd) held+=', command down';; shift) held+=', shift down';; esac; done
  for ((i = 0; i < ${2:-1}; i++)); do events "key code $code using {${held:2}}" > /dev/null; sleep 1.2; last; done; }
under() { vo 'tell vo cursor to get text under cursor' | cut -c1-90; }
into() { hands click 700 150 wait 900; said '125 ctrl alt shift' > /dev/null; said '115 ctrl alt' > /dev/null; }
for which in ${WHO:-chrome trial}; do
  case $which in chrome) W1='process "Google Chrome"'; ("$C" --user-data-dir=/tmp/c-ar --no-first-run --no-default-browser-check --disable-search-engine-choice-screen --force-renderer-accessibility "$U/before.html" > /dev/null 2>&1 < /dev/null) & sleep 9;;
    *) W1=$US; rm -rf "$H" /tmp/m; mkdir /tmp/m; ditto -xk /tmp/$which.zip /tmp/m; open -a /tmp/m/Hemoglobin.app "$U/before.html"; sleep 7;; esac
  echo "=== $which"; events "set position of window 1 of $W1 to {5, 30}" > /dev/null; events "set size of window 1 of $W1 to {1000, 700}" > /dev/null
  pgrep -x VoiceOver > /dev/null || { /System/Library/CoreServices/VoiceOver.app/Contents/MacOS/VoiceOverStarter > /dev/null 2>&1 & (for i in $(seq 160); do events 'tell process "UserNotificationCenter" to click button "Allow" of window 1' > /dev/null; sleep 2.5; done) & yes=$!; sleep 14; }
  events "set frontmost of $W1 to true" > /dev/null; sleep 1.5; into; said '37 ctrl alt cmd' > /dev/null; echo "  on: $(under)"
  sudo -n dtrace -q -x bufsize=32m -x strsize=120 -p "$(pgrep -x VoiceOver)" -s /tmp/inside.d -o "out/$which.how" > "/tmp/$which.err" 2>&1 &
  for i in $(seq 90); do sleep 1; [ -s "out/$which.how" ] && break; done; sleep 2; echo "  tracing after $i s: $(head -c 300 "/tmp/$which.err")"
  python3 -c 'import time; print(int(time.time() * 1000))' > "out/$which.at"; said '49 ctrl alt' > /dev/null; sleep 4; sudo -n pkill -TERM dtrace; sleep 2; echo "  $(last) | under: $(under), $(wc -l < "out/$which.how") calls"
  awk -v at="$(cat "out/$which.at")" '$1 >= at - 50 && n++ < 420 { $1 = $1 - at; print "    " $0 }' "out/$which.how"
  case $which in chrome) pkill -f 'Google Chrome'; sleep 1; rm -rf /tmp/c-ar;; *) hands key 12 cmd wait 1500; pkill -x hemo;; esac; sleep 1.5; done
kill $yes; vo quit; sleep 2; pkill -x VoiceOver; rm -rf /tmp/m "$H"; true
