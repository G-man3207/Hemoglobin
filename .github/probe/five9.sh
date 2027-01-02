#!/bin/bash
. .github/mac-tools.sh; set +u; P=.github/probe; C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'; H="$HOME/Library/Application Support/hemo"; U=http://127.0.0.1:8765; D=~/Movies/tried
swiftc -o /tmp/heard $P/heard.swift 2>&1 | grep error; printf '%s\n' AXFocusedUIElementChanged AXSelectedTextChanged AXAnnouncementRequested AXLiveRegionChanged AXLayoutChanged > /tmp/names
mkdir -p $D; echo 'Dear all' > $D/note.txt; textutil -convert docx -output $D/letter.docx $D/note.txt; textutil -convert doc -output $D/old.doc $D/note.txt; big=$(ls /System/Library/Desktop\ Pictures/*.heic /System/Library/CoreServices/DefaultDesktop.heic 2> /dev/null | head -1)
sips -s format png --resampleWidth 500 "$big" --out /tmp/a.png > /dev/null 2>&1; mv /tmp/a.png $D/scan; sips -s format jpeg --resampleWidth 500 "$big" --out /tmp/a.jpg > /dev/null 2>&1; mv /tmp/a.jpg $D/photo.jfif; ls -l $D | awk 'NR > 1 { printf "  %s %d;", $9, $5 }'; echo
python3 - <<'PY'
head = '<!doctype html><html lang=en><meta charset=utf-8>'
open('site/files.html', 'w').write(head + '<title>files</title><p>A letter, please: <input type=file accept="application/vnd.openxmlformats-officedocument.wordprocessingml.document" onchange="document.title = [...files].map(f => `${f.name}, ${f.size} bytes, its kind [${f.type}]`)">')
open('site/icons.html', 'w').write(head + '''<title>icons</title><style>@font-face { font-family: Icons; src: url(https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.1.1/webfonts/fa-solid-900.woff2) } p { font: 90px Icons }</style><p>\uf015 \uf007 \uf002</p>
<script>onload = () => document.fonts.load('90px Icons', '\\uf015').then(f => document.title = `icons: ${f.map(x => x.status).join() || 'none'}`, e => document.title = `icons: ${e.name}`)</script>''')
open('site/dialog.html', 'w').write(head + '<title>Addresses</title><h1>Addresses</h1><button onclick="d.showModal()">Add Delivery Address</button><dialog id=d aria-label="New address"><label>Street <input></label> <label>City <input></label> <button onclick="d.close()">Cancel</button></dialog><p>Nothing else is here.</p>')
open('site/ground.html', 'w').write(head + '<title>ground</title><style>body { margin: 0; font: 16px/24px sans-serif; background: #fdf6e3 fixed } p { margin: 12px 20px }</style>' + ''.join(f'<p>{i} ' + 'The quick brown fox jumps over the lazy dog, and nobody knows why it does so. ' * (1 + i % 3) + '</p>' for i in range(2500)))
PY
cpu() { ps -axo time,command | grep "$1" | grep -v grep | awk '{ split($1, t, ":"); s += t[1] * 60 + t[2] } END { printf "%.2f", s }'; }
limit() { perl -e 'alarm shift; exec @ARGV' "$@"; }; vo() { limit 10 osascript -e "tell application \"VoiceOver\" to $1" 2>&1; }; last() { vo 'get content of last phrase' | cut -c1-110; }; under() { vo 'tell vo cursor to get text under cursor' | cut -c1-80; }
defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys -dict-add 164 '{ enabled = 0; }'; defaults write com.apple.HIToolbox AppleDictationAutoEnable -int 0; defaults write com.apple.VoiceOver4/default SCREnableAppleScript -bool YES
for d in com.apple.VoiceOverTraining com.apple.VoiceOver4/default; do defaults write $d doNotShowSplashScreen -bool true; done
sudo -n bash -c 'mkdir -p /private/var/db/Accessibility; printf a > /private/var/db/Accessibility/.VoiceOverAppleScriptEnabled'
begin() { case $1 in chrome) W1='process "Google Chrome"'; who='Google Chrome'; ("$C" --user-data-dir=/tmp/c-ar --no-first-run --no-default-browser-check --disable-search-engine-choice-screen --force-renderer-accessibility "$U/files.html" > /dev/null 2>&1 < /dev/null) & sleep 9;;
    *) W1=$US; who='[h]emo'; rm -rf "$H" /tmp/m; mkdir /tmp/m; ditto -xk /tmp/$1.zip /tmp/m; open -a /tmp/m/Hemoglobin.app "$U/files.html"; sleep 7;; esac
  events "set position of window 1 of $W1 to {5, 30}" > /dev/null; events "set size of window 1 of $W1 to {1000, 700}" > /dev/null; events "set frontmost of $W1 to true" > /dev/null; sleep 1; }
end() { case $1 in chrome) pkill -f 'Google Chrome'; sleep 1; rm -rf /tmp/c-ar;; *) hands key 12 cmd wait 1500; pkill -x hemo;; esac; sleep 1.5; }
name() { sleep 0.4; events "get name of window 1 of $W1" | sed 's/ — Hemoglobin//; s/ - Google Chrome.*//' | cut -c1-150; }
go() { hands key 37 cmd wait 300 type "$U/$1" key 36 wait "${2:-2500}"; }
for which in ${WHO:-old trial chrome}; do [ $which = chrome ] || [ -f /tmp/$which.zip ] || continue; echo "=== $which"; begin $which
  hands click 700 400 wait 300 key 48 wait 300 key 49 wait 2500 key 5 cmd shift wait 1200 type "$D/letter.docx" wait 500 key 36 wait 1500; shot "$which-panel"; hands key 36 wait 1500; echo "  a letter that the page asks for by its kind: $(name)"
  [ $which = chrome ] || for f in scan photo.jfif; do open -a /tmp/m/Hemoglobin.app $D/$f; sleep 3; echo "  $f from the Finder: $(name)"; shot "$which-$f"; hands key 13 cmd wait 700; done
  go icons.html 4000; echo "  $(name)"; shot "$which-icons"
  go ground.html 3000; hands move 500 400; a=$(cpu "$who"); t=$(date +%s); hands $(for k in $(seq 100); do printf 'wheel 0 -12 wait 50 '; done); echo "  a ground that stays, 100 steps in $(($(date +%s) - t)) s: from $a to $(cpu "$who") s of the processor"; shot "$which-ground"
  go dialog.html 2500; pid=$(events "get unix id of $W1"); /tmp/heard $pid 1 true > /dev/null; hands click 700 500 wait 300 key 48 wait 500 key 49 wait 1200 type Elm wait 600; echo '  Escape in a dialog:'; /tmp/heard $pid 3 'osascript -l JavaScript .github/mac-hands.js key 53'; end $which; done
echo '=== VoiceOver'; for which in ${WHO:-old trial chrome}; do [ $which = chrome ] || [ -f /tmp/$which.zip ] || continue; begin $which
  pgrep -x VoiceOver > /dev/null || { /System/Library/CoreServices/VoiceOver.app/Contents/MacOS/VoiceOverStarter > /dev/null 2>&1 & (for i in $(seq 120); do events 'tell process "UserNotificationCenter" to click button "Allow" of window 1' > /dev/null; sleep 2.5; done) & yes=$!; sleep 14; }
  events "set frontmost of $W1 to true" > /dev/null; go dialog.html 3000; hands click 700 500 wait 900 key 48 wait 1500; echo "  $which, Tab: $(last)"; hands key 49 wait 2000; echo "    Space: $(last)"; hands type Elm wait 1200; echo "    a word: $(last)"; hands key 53 wait 700; echo "    Escape: $(last)"; sleep 2; echo "      later: $(last) | at: $(under)"
  hands key 48 wait 1200; echo "    Tab: $(last)"; end $which; done; kill $yes; vo quit; sleep 2; pkill -x VoiceOver
ls ~/Library/Logs/DiagnosticReports 2> /dev/null | grep -i hemo; rm -rf /tmp/m $D "$H"; true
