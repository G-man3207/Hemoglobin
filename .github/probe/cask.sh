#!/bin/bash
cd "$(dirname "$0")/../.." || exit 1
mkdir -p out; n=0
shot() { n=$((n + 1)); screencapture -C -x "out/cask-$(printf %02d $n)-$1.png"; }
events() { osascript -e "tell application \"System Events\" to $1" 2>&1; }
windows() { for p in CoreServicesUIAgent UserNotificationCenter SecurityAgent hemo 'System Settings'; do t=$(events "tell process \"$p\" to get {name of every window, value of every static text of window 1, name of every button of window 1}"); case "$t" in *rror*) ;; *) echo "  $p: $t" | cut -c1-600;; esac; done; }
swiftc -o /tmp/things .github/mac-things.swift 2>&1 | grep error
export HOMEBREW_NO_AUTO_UPDATE=1 HOMEBREW_NO_ENV_HINTS=1
sw_vers; brew --version; brew tap-new --no-git g-man3207/tap 2>&1 | tail -3
T=$(brew --repository)/Library/Taps/g-man3207/homebrew-tap; mkdir -p $T/Casks; sed '/postflight_steps/,/^  end/d' .github/probe/hemoglobin.rb > $T/Casks/hemoglobin.rb
brew trust g-man3207/tap 2>&1 | tail -2
echo '--- What Homebrew thinks of it'; brew style --cask g-man3207/tap/hemoglobin 2>&1 | tail -20; brew audit --cask --online g-man3207/tap/hemoglobin 2>&1 | tail -20
echo '--- As it is'; time brew install --cask g-man3207/tap/hemoglobin 2>&1 | tail -15
ls -ld /Applications/Hemoglobin.app; which hemo; ls -l "$(which hemo)"; xattr -l /Applications/Hemoglobin.app /Applications/Hemoglobin.app/Contents/MacOS/hemo; spctl --assess --type execute -vv /Applications/Hemoglobin.app
(hemo --version; echo "status $?") & sleep 8; shot 'version-in-quarantine'; windows; kill %1 2>/dev/null
osascript -e 'tell application "System Events" to key code 53'; sleep 1
(open /Applications/Hemoglobin.app; echo "open: $?") & sleep 8; shot 'open-in-quarantine'; windows; pgrep -fl hemo
events 'tell process "CoreServicesUIAgent" to click (first button of window 1 whose name is "Done")' | cut -c1-200; events 'key code 53'; sleep 2; pkill -9 -f 'open /App'; pkill -9 hemo; sleep 1
open 'x-apple.systempreferences:com.apple.preference.security?Security'; sleep 6; shot 'open-anyway'; pkill -9 -x 'System Settings'
brew uninstall --cask hemoglobin 2>&1 | tail -5; ls -d /Applications/Hemoglobin.app 2>&1 | tail -1
echo '--- Where the cask itself takes the mark of the quarantine away'
cp .github/probe/hemoglobin.rb $T/Casks/
brew install --cask g-man3207/tap/hemoglobin 2>&1 | tail -15; xattr -lr /Applications/Hemoglobin.app | sort | uniq -c | head -5
if xattr /Applications/Hemoglobin.app | grep -q quarantine; then echo 'the step did not do it; by hand'; xattr -dr com.apple.quarantine /Applications/Hemoglobin.app; fi
hemo --version; echo "status $?"; (open /Applications/Hemoglobin.app; echo "open: $?") & sleep 8; shot 'open'; windows; pgrep -fl hemo
echo '--- Our own update'
for i in $(seq 20); do /tmp/things press AXButton Update | tail -1 | grep -q 'press: 0' && break; sleep 2; done; echo "found it after $i tries"; sleep 25; shot 'after-update'; /tmp/things press AXButton 'Restart' | tail -1; sleep 6; shot 'after-restart'; windows; hemo --version
/tmp/things tree 6 | grep -i 'AXButton' | head -20
osascript -e 'tell application id "io.hemoglobin.hemo" to quit'; sleep 3; pgrep -fl hemo; hemo --version; ls -l "$(which hemo)"; xattr -l /Applications/Hemoglobin.app
brew list --cask --versions; brew outdated --cask --greedy; brew upgrade --cask --greedy hemoglobin 2>&1 | tail -4
echo '--- Away again'
ls -d ~/.config/hemo ~/Library/Application\ Support/hemo ~/Library/Caches/hemo ~/Library/Preferences/io.hemoglobin* ~/Library/Saved\ Application\ State/*hemo* ~/Library/HTTPStorages/*hemo* ~/Library/WebKit/*hemo* 2>/dev/null
(open /Applications/Hemoglobin.app) & sleep 6; brew uninstall --cask --zap hemoglobin 2>&1 | tail -12; pgrep -fl hemo; which hemo
ls -d /Applications/Hemoglobin.app ~/.config/hemo ~/Library/Application\ Support/hemo ~/Library/Caches/hemo ~/Library/Preferences/io.hemoglobin* 2>/dev/null; find ~/Library -iname '*hemo*' -maxdepth 3 2>/dev/null | head
true
