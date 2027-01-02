#!/bin/bash
. .github/mac-tools.sh; set +u; C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'; H="$HOME/Library/Application Support/hemo"; U=http://127.0.0.1:8765; COUNT=${COUNT:-25}
cat > site/asks9.html <<'PAGE'
<!doctype html><html lang=en><meta charset=utf-8><title>Asks</title><body style="padding: 90px 30px"><button onclick="go()">Ask</button><script>
const [gap, count] = location.search.slice(1).split(',').map(Number)
async function go() { for (let i = 1; i <= count; i++) { if (i > 1 && gap) await new Promise(r => setTimeout(r, gap)); alert(`Question ${i}`) } document.title = 'over' }
</script>
PAGE
limit() { perl -e 'alarm shift; exec @ARGV' "$@"; }; vo() { limit 10 osascript -e "tell application \"VoiceOver\" to $1" 2>&1; }
for d in com.apple.VoiceOverTraining com.apple.VoiceOver4/default; do defaults write $d doNotShowSplashScreen -bool true; done; defaults write com.apple.VoiceOver4/default SCREnableAppleScript -bool YES; defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys -dict-add 164 '{ enabled = 0; }'
defaults write com.apple.VoiceOver4/default SCRCategories_SCRCategorySystemWide_SCRSpeechComponentSettings_SCRSpeakHints -bool false; defaults write com.apple.VoiceOver4/default SCRSpeakHintsEnabled -bool false; defaults write com.apple.VoiceOver4/default SCRVerbosityHintsEnabled -bool false
sudo -n bash -c 'mkdir -p /private/var/db/Accessibility; printf a > /private/var/db/Accessibility/.VoiceOverAppleScriptEnabled'
swiftc -o /tmp/asks9 .github/probe/asks9.swift 2>&1 | grep error
ask() { hands key 37 cmd wait 400 type "$U/asks9.html?$1,$COUNT" key 36 wait 2300 click 700 620 wait 500 key 48 wait 900; osascript -l JavaScript .github/probe/asks9.js "$COUNT"; echo "  the window: $(events "get name of window 1 of $W1" | cut -c1-60)"; }
for which in ${WHO:-trial}; do
  case $which in chrome) W1='process "Google Chrome"'; ("$C" --user-data-dir=/tmp/c-a9 --no-first-run --no-default-browser-check --disable-search-engine-choice-screen --force-renderer-accessibility "$U/second.html" > /dev/null 2>&1 < /dev/null) & sleep 9;;
    *) W1=$US; rm -rf "$H" /tmp/m; mkdir /tmp/m; ditto -xk /tmp/$which.zip /tmp/m; open -a /tmp/m/Hemoglobin.app "$U/second.html"; sleep 7;; esac
  events "set position of window 1 of $W1 to {5, 30}" > /dev/null; events "set size of window 1 of $W1 to {1000, 700}" > /dev/null
  pgrep -x VoiceOver > /dev/null || { /System/Library/CoreServices/VoiceOver.app/Contents/MacOS/VoiceOverStarter > /dev/null 2>&1 & (for i in $(seq 400); do events 'tell process "UserNotificationCenter" to click button "Allow" of window 1' > /dev/null; sleep 2.5; done) & yes=$!; sleep 12; vo 'get content of last phrase' > /dev/null; sleep 4; events 'set frontmost of process "Finder" to true' > /dev/null; sleep 1; }
  events "set frontmost of $W1 to true" > /dev/null; sleep 1.5
  for gap in ${GAPS:-0 20 60 200}; do echo "=== $which, $gap ms between"; ask $gap; shot "$which-$gap"; done
  [ $which = chrome ] || { (/tmp/asks9 "$(events "get unix id of $W1")" > "out/$which.focus" 2>&1) & ear=$!; for gap in ${EAR:-0 60}; do echo "=== $which, $gap ms between, and a listener"; echo "# $gap ms" >> "out/$which.focus"; ask $gap; done; kill $ear; }
  case $which in chrome) pkill -f 'Google Chrome'; sleep 1; rm -rf /tmp/c-a9;; *) hands key 12 cmd wait 1500; pkill -x hemo;; esac; sleep 1.5; done
kill $yes; vo quit; sleep 2; pkill -x VoiceOver; rm -rf /tmp/m "$H"; true
