#!/bin/bash
. .github/mac-tools.sh; set +u; P=.github/probe; H="$HOME/Library/Application Support/hemo"; U=http://127.0.0.1:8765; A=/tmp/m/Hemoglobin.app; M=com.apple.inputmethod; L=com.apple.keylayout; C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'
sed -n "/^cat > \/tmp\/tongue.js/,/^JS$/p" $P/tongue10.sh > /tmp/parts.sh; . /tmp/parts.sh
echo '<!doctype html><html lang=en><meta charset=utf-8><title>Switch</title><textarea id=a autofocus style="position: absolute; left: 0; top: 0; width: 500px; height: 300px; font: 20px system-ui"></textarea>' > site/switch.html
writes() { osascript -l JavaScript /tmp/tongue.js 2>&1 | tail -1 | sed 's/.*\.//'; }
pick() { osascript -l JavaScript /tmp/tongue.js "$1" > /dev/null 2>&1; sleep 1; }
field() { osascript -e "tell application \"System Events\" to tell $W1 to get value of attribute \"AXValue\" of (get value of attribute \"AXFocusedUIElement\")" 2>&1 | tr '\n' ' ' | sed 's/ *$//' | cut -c1-40; }
say() { local w=$(writes); hands type 'kaki'; sleep 0.9; echo "      $1: macOS says $w, came: $(field)"; [ -n "$2" ] && shot "$2"; hands key 53 wait 150 key 53 wait 150 key 0 cmd key 51 wait 300; }
defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys -dict-add 60 '<dict><key>enabled</key><true/><key>value</key><dict><key>parameters</key><array><integer>32</integer><integer>49</integer><integer>262144</integer></array><key>type</key><string>standard</string></dict></dict>'
defaults write com.apple.TextInputMenu visible -bool true; /System/Library/PrivateFrameworks/SystemAdministration.framework/Resources/activateSettings -u; for k in $M.Kotoeri.RomajiTyping.Japanese $M.Korean.2SetKorean $L.ABC; do pick $k; done; sleep 2; shot bar
menu() { osascript 2>&1 <<OSA
tell application "System Events" to tell process "TextInputMenuAgent"
  click menu bar item 1 of menu bar 2
  delay 0.6
  set all to name of every menu item of menu 1 of menu bar item 1 of menu bar 2
  repeat with i from 1 to count of all
    if (item i of all) as text contains "$1" then
      click menu item i of menu 1 of menu bar item 1 of menu bar 2
      return "chosen: " & item i of all
    end if
  end repeat
  key code 53
  return "there is only: " & (all as text)
end tell
OSA
}
for w in ${WHO:-old safari chrome textedit}; do case $w in safari) W1='process "Safari"'; open -a Safari $U/switch.html; sleep 8;; chrome) W1='process "Google Chrome"'; ("$C" --user-data-dir=/tmp/c-sw --no-first-run --no-default-browser-check --disable-search-engine-choice-screen $U/switch.html > /dev/null 2>&1 < /dev/null) & sleep 9;;
    textedit) W1='process "TextEdit"'; echo > /tmp/switch.txt; open -a TextEdit /tmp/switch.txt; sleep 4;;
    *) [ -f /tmp/$w.zip ] || continue; W1=$US; rm -rf /tmp/m "$H"; mkdir /tmp/m; ditto -xk /tmp/$w.zip /tmp/m; open -a $A $U/switch.html; sleep 6;; esac
  events "set position of window 1 of $W1 to {20, 40}" > /dev/null; events "set size of window 1 of $W1 to {960, 640}" > /dev/null; events "set frontmost of $W1 to true" > /dev/null; sleep 1.2; echo "=== $w"; hands click 300 300 wait 500
  for i in 1 2 3 4 5; do hands key 49 ctrl wait 700; say "Control+Space, $i" "$w-space-$i"; done
  for n in Korean Hiragana ABC Korean; do r=$(menu "$n"); sleep 0.7; say "the menu bar, $n ($r)" "$w-menu-$n"; done
  for k in $L.ABC $M.Kotoeri.RomajiTyping.Japanese $M.Korean.2SetKorean; do pick $k; say "by another program, ${k##*.}"; done; pick $L.ABC
  case $w in safari) pkill -x Safari;; chrome) pkill -f 'Google Chrome'; sleep 1; rm -rf /tmp/c-sw;; textedit) pkill -x TextEdit;; *) hands key 12 cmd wait 1500; pkill -x hemo;; esac; sleep 1.5; done
rm -rf /tmp/m "$H"; true
