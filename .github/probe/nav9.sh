#!/bin/bash
. .github/mac-tools.sh; set +u; P=.github/probe; C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'; H="$HOME/Library/Application Support/hemo"; U=http://127.0.0.1:8765
cat > site/nav9.html <<'HTML'
<!doctype html><html lang=en><meta charset=utf-8><title>Tea shop</title><style>body { font: 16px sans-serif; margin: 20px } img { width: 40px; height: 40px; background: #a52 } nav a { margin: 5px } td, th { padding: 4px 12px }</style>
<header><nav aria-label=Main><a href=a>Home</a> <a href=b>Shop</a></nav></header><main><h1>Tea shop</h1><p>We sell <b>green</b> and <a href=c>black tea</a> from Assam.</p>
<h2>Prices</h2><table><caption>Our prices</caption><tr><th>Name<th>Price<th>Stock<tr><td>Assam<td>3<td>12<tr><td>Oolong<td>5<td>0</table>
<h2>How to brew</h2><ol><li>Boil water<li>Wait <em>two</em> minutes<ul><li>longer for <a href=d>black</a></ul><li>Pour</ol>
<figure><img alt="A cup of tea" src="data:image/gif;base64,R0lGODlhAQABAAAAACw="><figcaption>Our cup</figcaption></figure><img alt="" src="data:image/gif;base64,R0lGODlhAQABAAAAACw=">
<blockquote>Tea is good.</blockquote><pre><code>brew()</code></pre>
<h2>Order</h2><form onsubmit="return false"><p><label>Name <input id=n></label></p><p><label><input type=checkbox id=g> Gift</label></p><p><label>Size <select><option>Small<option>Large</select></label></p><button onclick="document.title = 'Ordered ' + g.checked">Order</button></form>
<h3>Small print</h3><p>Nothing here is free.</p></main><footer><p>Contact us</p></footer>
HTML
for d in com.apple.VoiceOverTraining com.apple.VoiceOver4/default; do defaults write $d doNotShowSplashScreen -bool true; done; defaults write com.apple.VoiceOver4/default SCREnableAppleScript -bool YES; defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys -dict-add 164 '{ enabled = 0; }'; defaults write com.apple.HIToolbox AppleDictationAutoEnable -int 0
defaults write com.apple.VoiceOver4/default SCRCategories_SCRCategorySystemWide_SCRSpeechComponentSettings_SCRSpeakHints -bool false; defaults write com.apple.VoiceOver4/default SCRSpeakHintsEnabled -bool false; defaults write com.apple.VoiceOver4/default SCRVerbosityHintsEnabled -bool false
sudo -n bash -c 'mkdir -p /private/var/db/Accessibility; printf a > /private/var/db/Accessibility/.VoiceOverAppleScriptEnabled'
VO='ctrl alt'; press() { osascript -l JavaScript $P/phrases.js "$@" 2>&1; }; row() { echo "  $1 | $2 $3 | $(press ${5:-1.2} $4)"; }
start() { hands key 37 cmd wait 400 type "$U/nav9.html" key 36 wait 2600; press 0.2 -1 > /dev/null; [ $which = trial ] || press 0.8 125 $VO shift > /dev/null; press 0.8 115 $VO > /dev/null; }
is() { [ -z "$ONLY" ] || [[ " $ONLY " == *" $1 "* ]]; }
for which in ${WHO:-trial chrome safari}; do
  case $which in chrome) W1='process "Google Chrome"'; ("$C" --user-data-dir=/tmp/c-n9 --no-first-run --no-default-browser-check --disable-search-engine-choice-screen --force-renderer-accessibility "$U/nav9.html" > /dev/null 2>&1 < /dev/null) & sleep 9;;
    safari) W1='process "Safari"'; open -a Safari "$U/nav9.html"; sleep 8;;
    *) [ -f /tmp/$which.zip ] || continue; W1=$US; rm -rf "$H" /tmp/m; mkdir /tmp/m; ditto -xk /tmp/$which.zip /tmp/m; open -a /tmp/m/Hemoglobin.app "$U/nav9.html"; sleep 7;; esac
  events "set position of window 1 of $W1 to {5, 30}" > /dev/null; events "set size of window 1 of $W1 to {1000, 700}" > /dev/null
  pgrep -x VoiceOver > /dev/null || { /System/Library/CoreServices/VoiceOver.app/Contents/MacOS/VoiceOverStarter > /dev/null 2>&1 & (for i in $(seq 700); do events 'tell process "UserNotificationCenter" to click button "Allow" of window 1' > /dev/null; sleep 2.5; done) & yes=$!; sleep 12; osascript -e 'tell application "VoiceOver" to get content of last phrase' > /dev/null 2>&1; sleep 4; events 'set frontmost of process "Finder" to true' > /dev/null; sleep 1; }
  echo "=== $which"; events "set frontmost of $W1 to true" > /dev/null; sleep 1.5
  is items && { start; for i in $(seq 40); do row items VO+Right $i "124 $VO"; done; for i in 1 2 3; do row items VO+Left $i "123 $VO"; done; }
  for k in 'headings 4' 'links 37' 'fields 38' 'tables 17' 'lists 7' 'pictures 5' 'same-level 46'; do set -- $k; is $1 && { start; for i in 1 2 3 4 5; do row $1 VO+Cmd $i "$2 $VO cmd"; done; row $1 VO+Cmd+Shift back "$2 $VO cmd shift"; }; done
  is table && { start; row table to-it 1 "17 $VO cmd"; row table into 1 "125 $VO shift"; for k in 'right 124' 'right 124' 'down 125' 'down 125' 'left 123' 'up 126'; do set -- $k; row table VO $1 "$2 $VO"; done; row table 'row' VO+R "15 $VO" 2; row table column VO+C "8 $VO"; row table out 1 "126 $VO shift"; }
  is rotor && { start; row rotor open 1 "32 $VO" 2; for i in 1 2 3; do row rotor down $i 125; done; for i in 1 2 3; do row rotor right $i 124; row rotor down-in-$i 1 125; done; row rotor Esc 1 53; }
  is reading && { start; row reading heading 1 "4 $VO cmd"; row reading next 1 "124 $VO"; for k in 'line 37' 'word 13' 'letter 8' 'sentence 1' 'paragraph 35'; do set -- $k; row reading $1 1 "$2 $VO"; done; row reading all 1 "0 $VO" 9; press 0.4 59 > /dev/null; }
  is press && { start; for i in 1 2; do row press field $i "38 $VO cmd"; done; row press VO+Space box "49 $VO"; row press VO+Space again "49 $VO"; row press field 3 "38 $VO cmd"; row press VO+Space select "49 $VO"; row press down 1 125; row press Return 1 36; row press field 4 "38 $VO cmd"; row press VO+Space order "49 $VO" 1.8; echo "  press | the title | $(events "get name of window 1 of $W1")"; }
  cp /tmp/hemo-asked "out/$which.asked" 2> /dev/null
  case $which in chrome) pkill -f 'Google Chrome'; sleep 1; rm -rf /tmp/c-n9;; safari) pkill -x Safari;; *) hands key 12 cmd wait 1500; pkill -x hemo;; esac; sleep 1.5; done
kill $yes; osascript -e 'tell application "VoiceOver" to quit'; sleep 2; pkill -x VoiceOver; rm -rf /tmp/m "$H"; true
