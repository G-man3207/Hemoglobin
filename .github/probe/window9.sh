#!/bin/bash
. .github/mac-tools.sh; set +u; P=.github/probe; C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'; H="$HOME/Library/Application Support/hemo"; U=http://127.0.0.1:8765
python3 - <<'PY'
page = lambda n, t, b: open(f'site/w9-{n}.html', 'w').write(f'<!doctype html><html lang=en><meta charset=utf-8><title>{t}</title><style>body {{ font: 18px sans-serif; padding: 60px 30px }}</style>{b}')
page('tea', 'Tea shop', '<h1>Tea shop</h1><p>Green tea and black tea.</p><p><a href=w9-cup.html>Cups</a></p><p>The last words are of tea.</p>')
page('cup', 'Cups', '<h1>Cups</h1><p>Cups for tea.</p><p><a href=file.bin download=bill.bin>The bill</a></p><p><button onclick="navigator.geolocation.getCurrentPosition(() => {}, () => {})">Near me</button></p>')
open('site/file.bin', 'wb').write(b'x' * 300000)
PY
for d in com.apple.VoiceOverTraining com.apple.VoiceOver4/default; do defaults write $d doNotShowSplashScreen -bool true; done; defaults write com.apple.VoiceOver4/default SCREnableAppleScript -bool YES; defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys -dict-add 164 '{ enabled = 0; }'; defaults write com.apple.HIToolbox AppleDictationAutoEnable -int 0
defaults write com.apple.VoiceOver4/default SCRCategories_SCRCategorySystemWide_SCRSpeechComponentSettings_SCRSpeakHints -bool false; defaults write com.apple.VoiceOver4/default SCRSpeakHintsEnabled -bool false; defaults write com.apple.VoiceOver4/default SCRVerbosityHintsEnabled -bool false
sudo -n bash -c 'mkdir -p /private/var/db/Accessibility; printf a > /private/var/db/Accessibility/.VoiceOverAppleScriptEnabled'
row() { local n=$1 w=$2 s=$3; shift 3; echo "  $n | $w | $(osascript -l JavaScript $P/phrases.js $s "$@" 2>&1)"; }; words() { osascript -l JavaScript $P/phrases.js 0.1 -1 > /dev/null 2>&1; hands type "$1"; }
for which in ${WHO:-trial chrome safari}; do
  case $which in chrome) W1='process "Google Chrome"'; ("$C" --user-data-dir=/tmp/c-w9 --no-first-run --no-default-browser-check --disable-search-engine-choice-screen --force-renderer-accessibility "$U/w9-tea.html" > /dev/null 2>&1 < /dev/null) & sleep 9;;
    safari) W1='process "Safari"'; open -a Safari "$U/w9-tea.html"; sleep 8;;
    *) [ -f /tmp/$which.zip ] || continue; W1=$US; rm -rf "$H" /tmp/m; mkdir /tmp/m; ditto -xk /tmp/$which.zip /tmp/m; open -a /tmp/m/Hemoglobin.app "$U/w9-tea.html"; sleep 7;; esac
  events "set position of window 1 of $W1 to {5, 30}" > /dev/null; events "set size of window 1 of $W1 to {1000, 700}" > /dev/null
  pgrep -x VoiceOver > /dev/null || { /System/Library/CoreServices/VoiceOver.app/Contents/MacOS/VoiceOverStarter > /dev/null 2>&1 & (for i in $(seq 700); do events 'tell process "UserNotificationCenter" to click button "Allow" of window 1' > /dev/null; sleep 2.5; done) & yes=$!; sleep 12; osascript -e 'tell application "VoiceOver" to get content of last phrase' > /dev/null 2>&1; sleep 4; events 'set frontmost of process "Finder" to true' > /dev/null; sleep 1; }
  echo "=== $which"; events "set frontmost of $W1 to true" > /dev/null; sleep 1.5
  row address Command+L 1.5 37 cmd; hands key 53 wait 300 key 53 wait 300; row tab Command+T 2 17 cmd; words 'tea'; row tab 'tea' 1.5 -1; for i in 1 2 3; do row tab "Down $i" 1.2 125; done; row tab Up 1.2 126; row tab Esc 1 53; row tab 'Esc again' 1 53
  hands key 37 cmd wait 300 type "$U/w9-cup.html"; row open Return 3 36; row between Control+Tab 2 48 ctrl; row between 'and again' 2 48 ctrl; row close Command+W 2 13 cmd
  row find Command+F 1.5 3 cmd; words tea; row find 'tea' 2 -1; row find Return 1.5 36; row find 'Return again' 1.5 36; row find Esc 1.5 53
  row star Command+D 2 2 cmd; row star Return 1.5 36; row again Command+R 2.5 15 cmd; hands key 37 cmd wait 300 type "$U/w9-cup.html" key 36 wait 2500; row back 'Command+[' 2.5 33 cmd; row back 'Command+]' 2.5 30 cmd
  row zoom Command+plus 1.5 24 cmd; row zoom Command+0 1.5 29 cmd; t=48; [ $which = safari ] && t='48 alt'; row download Tab 1.5 $t; row download Return 5 36; row question Tab 1.5 $t; row question Space 5 49; row question Esc 1.5 53
  hands key 37 cmd wait 300 type "$U/w9-tea.html" key 36 wait 1500 key 17 cmd wait 800 type "$U/w9-cup.html" key 36 wait 2000; row reopen Command+W 2 13 cmd; row reopen Command+Shift+T 3 17 cmd shift; shot "$which-end"
  case $which in chrome) pkill -f 'Google Chrome'; sleep 1; rm -rf /tmp/c-w9;; safari) pkill -x Safari;; *) hands key 12 cmd wait 1500; pkill -x hemo;; esac; sleep 1.5; done
kill $yes; osascript -e 'tell application "VoiceOver" to quit'; sleep 2; pkill -x VoiceOver; rm -rf /tmp/m "$H" ~/Downloads/bill*; true
