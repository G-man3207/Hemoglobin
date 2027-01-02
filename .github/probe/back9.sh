#!/bin/bash
. .github/mac-tools.sh; set +u; C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'; H="$HOME/Library/Application Support/hemo"; U=http://127.0.0.1:8765
cat > site/auto.html <<'PAGE'
<!doctype html><html lang=en><meta charset=utf-8><title>Auto</title><body style="margin: 0"><textarea aria-label=Letter autofocus style="position: absolute; left: 0; top: 0; width: 600px; height: 260px; font: 20px system-ui">words that nobody has sent</textarea>
PAGE
sed 's/ autofocus//; s/Auto/Typed/; s/words that nobody has sent//' site/auto.html > site/typed.html
limit() { perl -e 'alarm shift; exec @ARGV' "$@"; }; vo() { limit 10 osascript -e "tell application \"VoiceOver\" to $1" 2>&1; }
for d in com.apple.VoiceOverTraining com.apple.VoiceOver4/default; do defaults write $d doNotShowSplashScreen -bool true; done; defaults write com.apple.VoiceOver4/default SCREnableAppleScript -bool YES; defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys -dict-add 164 '{ enabled = 0; }'; defaults write com.apple.HIToolbox AppleDictationAutoEnable -int 0
defaults write com.apple.VoiceOver4/default SCRCategories_SCRCategorySystemWide_SCRSpeechComponentSettings_SCRSpeakHints -bool false; defaults write com.apple.VoiceOver4/default SCRSpeakHintsEnabled -bool false; defaults write com.apple.VoiceOver4/default SCRVerbosityHintsEnabled -bool false
sudo -n bash -c 'mkdir -p /private/var/db/Accessibility; printf a > /private/var/db/Accessibility/.VoiceOverAppleScriptEnabled'
/System/Library/CoreServices/VoiceOver.app/Contents/MacOS/VoiceOverStarter > /dev/null 2>&1 & (for i in $(seq 400); do events 'tell process "UserNotificationCenter" to click button "Allow" of window 1' > /dev/null; sleep 2.5; done) & yes=$!; sleep 12; vo 'get content of last phrase' > /dev/null; sleep 4
finder() { events 'set frontmost of process "Finder" to true' > /dev/null; sleep 1.5; }
hears() { osascript -l JavaScript .github/probe/phrases.js $1 -1 > /tmp/heard.txt 2>&1 & local p=$!; shift; sleep 0.4; "$@" > /dev/null 2>&1; wait $p; local t=$(tr '\n' ' ' < /tmp/heard.txt); case $t in *'words that nobody'*) echo "words | $t";; *etter*) echo "WITHOUT | $t";; *) echo "no field | $t";; esac | cut -c1-420; }
start() { case $which in chrome) ("$C" --user-data-dir=/tmp/c-b9 --no-first-run --no-default-browser-check --disable-search-engine-choice-screen --force-renderer-accessibility "$1" > /dev/null 2>&1 < /dev/null) &;; *) open -a /tmp/m/Hemoglobin.app "$1";; esac; }
over() { events "set frontmost of $W1 to true" > /dev/null; hands key 12 cmd wait 1800; case $which in chrome) pkill -f 'Google Chrome';; *) pkill -x hemo;; esac; sleep 1; }
for which in ${WHO:-trial}; do
  case $which in chrome) W1='process "Google Chrome"'; rm -rf /tmp/c-b9;; *) [ -f /tmp/$which.zip ] || continue; W1=$US; rm -rf "$H" /tmp/m; mkdir /tmp/m; ditto -xk /tmp/$which.zip /tmp/m;; esac
  finder; start "$U/second.html"; sleep 9; events "set position of window 1 of $W1 to {5, 30}" > /dev/null; events "set size of window 1 of $W1 to {1000, 700}" > /dev/null; over
  echo "=== $which: it starts with the field"; for i in $(seq ${STARTS:-6}); do finder; echo "  start $i | $(hears 8 start "$U/auto.html")"; [ $i = ${STARTS:-6} ] || over; done; shot "$which-start"
  for page in auto typed; do
    events "set frontmost of $W1 to true" > /dev/null; sleep 1; hands key 37 cmd wait 400 type "$U/$page.html" key 36 wait 2500; [ $page = typed ] && hands click 300 300 wait 400 type 'words that nobody has sent' wait 900
    echo "=== $which: back to the window, $page"; for i in $(seq ${TIMES:-10}); do finder; echo "  back $i | $(hears 3 events "set frontmost of $W1 to true")"; done; shot "$which-$page"
    echo "  Tab | $(osascript -l JavaScript .github/probe/phrases.js 1.5 48 2>&1 | tr '\n' ' ' | cut -c1-300)"
  done; over; done
kill $yes; vo quit; sleep 2; pkill -x VoiceOver; rm -rf /tmp/m /tmp/c-b9 "$H"; true
