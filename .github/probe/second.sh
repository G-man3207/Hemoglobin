#!/bin/bash
. .github/mac-tools.sh; set +u
P=.github/probe; for x in spot listen wins; do swiftc -o /tmp/$x $P/$x.swift 2>&1 | grep error; done; swiftc -o /tmp/things .github/mac-things.swift 2>&1 | grep error
cp $P/in.html $P/compare.html site/; printf 'some text in a file' > site/second.txt; make_app; A=$PWD/out/Hemoglobin.app; rm -rf "$HOME/Library/Application Support/hemo"
go() { hands key 37 cmd wait 300 type "$1" key 36 wait ${2:-1500}; }
now() { sleep 0.5; events "get name of window 1 of $US" | sed 's/ — Hemoglobin//'; }
says() { local s; s=$(now); if grep -qE -- "$2" <<< "$s"; then echo "  ok    $1"; else echo "  WRONG $1: “${s}”, without $2"; fi; }
front() { events "set frontmost of $US to true" > /dev/null; sleep 0.8; }
secret() { local who; who=$(ioreg -l -w 0 | grep -o 'kCGSSessionSecureInputPID"=[0-9]*' | head -1 | cut -d= -f2); echo "  $1: the keyboard is closed to others by $([ -n "$who" ] && ps -p $who -o command= || echo nobody)"; }
drag() { hands move $1 $2 wait 250 down $1 $2 wait 350 drag $(($1 + 4)) $(($2 + 4)) wait 60 drag $((($1 + $3) / 2)) $((($2 + $4) / 2)) wait 120 drag $(($3 - 6)) $4 wait 150 drag $3 $4 wait 500 up $3 $4 wait 1000; }
open $A; sleep 5; events "set position of window 1 of $US to {25, 40}"; events "set size of window 1 of $US to {760, 640}"; sleep 1; go http://127.0.0.1:8765/in.html; says 'the page' '^In: y0'
echo '--- The ends of a page'
hands move $(at 600 400) wait 200; shot 'end-before'; hands fingers 0 30 8 wait 250; shot 'end-top-pulled'; says 'scripts do not see it' '^In: y0 '; hands off wait 900; shot 'end-top-back'
hands move $(at 600 400) fingers 0 -400 9 wait 300; now | cut -c1-12; hands fingers 0 -40 8 wait 250; shot 'end-bottom-pulled'; hands off wait 900; shot 'end-bottom-back'
hands fingers 0 120 3 off; for i in 1 2 3 4 5 6; do echo wheel 0 130; done | tr '\n' ' ' | xargs osascript -l JavaScript .github/mac-hands.js & sleep 0.3; read -r x y w h <<< "$(place)"; for i in 1 2 3 4 5 6 7 8; do screencapture -C -x -R$x,$y,$w,200 out/quick-$i.png; done; wait %+ 2>/dev/null; now | cut -c1-12
echo '--- Drags from the desktop'
printf 'a file from the desktop' > ~/Desktop/note.txt; cp site/second.html ~/Desktop/page.html; screencapture -x -R0,0,40,30 ~/Desktop/picture.png
printf '<?xml version="1.0" encoding="UTF-8"?><plist version="1.0"><dict><key>URL</key><string>http://127.0.0.1:8765/second.html</string></dict></plist>' > ~/Desktop/place.webloc; sleep 3
go http://127.0.0.1:8765/in.html; for f in note.txt page.html picture.png place.webloc; do echo "  $f is at $(/tmp/spot Finder $f AXImage)"; done; shot 'desktop'
read -r x y w h <<< "$(/tmp/spot Finder note.txt AXImage)"
if [ "$x" != 0 ]; then
  drag $x $y $(at 150 210); shot 'dropped-zone'; says 'a file on a place that takes it' 'drop Files note.txt:23'; drag $x $y $(at 90 293); says 'a file on a field for files' 'file note.txt:23'; drag $x $y $(at 150 350); shot 'dropped-text'; now | cut -c1-200
  drag $x $y $(at 600 500); echo "  on the empty page: $(now | cut -c1-80)"; shot 'dropped-page'; go http://127.0.0.1:8765/in.html
  read -r x y w h <<< "$(/tmp/spot Finder place.webloc AXImage)"; drag $x $y $(at 500 18); echo "  a link on the tabs: $(now | cut -c1-80)"; shot 'dropped-link'; go http://127.0.0.1:8765/in.html
  read -r x y w h <<< "$(/tmp/spot Finder page.html AXImage)"; drag $x $y $(at 500 18); echo "  a page on the tabs: $(now | cut -c1-80)"; go http://127.0.0.1:8765/in.html
fi
echo '--- Text from TextEdit'
printf 'words from TextEdit' > /tmp/words.txt; open -a TextEdit /tmp/words.txt; sleep 3; events 'tell process "TextEdit" to set position of window 1 to {620, 420}' > /dev/null; events 'tell process "TextEdit" to set size of window 1 to {380, 240}' > /dev/null; sleep 1; hands key 0 cmd wait 400; read -r x y w h <<< "$(events 'tell process "TextEdit" to get {position, size} of window 1' | tr -d ,)"; shot 'textedit'
read -r tx ty <<< "$(at 150 330)"; drag $((x + 60)) $((y + 38)) $tx $ty; front; shot 'text-dropped'; says 'text goes into a field' '\[words from TextEdit'; pkill -x TextEdit; sleep 1
echo '--- Passwords'
go http://127.0.0.1:8765/in.html; secret 'before'; hands click $(at 100 382) wait 600; secret 'in the field'; hands key 14 alt wait 150 key 14 wait 300; says 'Option+E and E are one letter' '\[1:é\]'
hands type 'ab' wait 200; says 'letters' '\[3:éab\]'; hands hold 14 900 wait 500; shot 'password-held'; hands key 53 wait 200; open -a TextEdit; sleep 2; secret 'with TextEdit in front'; pkill -x TextEdit; sleep 1; front; secret 'back in the field'
hands writes com.apple.inputmethod.Kotoeri.RomajiTyping.Japanese wait 800; hands click $(at 100 382) wait 500 key 0 cmd wait 100 key 51 wait 200 type 'ka' wait 400; says 'letters with a Japanese keyboard' '\[2:ka\]'; hands click $(at 100 422) wait 600; secret 'in the next field'; hands type 'ka' wait 500; shot 'japanese-after'; hands key 36 wait 300; now | cut -c1-60; hands writes com.apple.keylayout.US wait 500
hands click $(at 100 382) wait 400 key 13 cmd wait 900; secret 'with that tab closed'; go http://127.0.0.1:8765/in.html
echo '--- Emoji and what else a text takes'
hands click $(at 100 422) wait 300 key 49 ctrl cmd wait 3000; shot 'emoji'; hands type 'grinning' wait 1500; shot 'emoji-found'; hands key 36 wait 1200; now | cut -c1-80; hands key 53 wait 300; front
echo "  Edit: $(events "tell $US to get name of every menu item of menu 1 of menu bar item \"Edit\" of menu bar 1" | cut -c1-600)"
echo '--- The right button, also with Control'
hands press $(at 600 300) ctrl wait 900; shot 'control-click'; says 'Control and a click are the right button' 'menu'; hands key 53 wait 300
echo '--- Downloads, sharing, letters'
/tmp/listen 25 & ears=$!; sleep 1; rm -f ~/Downloads/second*; hands click $(at 145 482) wait 1500; hands key 1 cmd wait 2500; ls -l ~/Downloads | tail -3; for f in ~/Downloads/*; do echo "  $(basename "$f"): $(mdls -name kMDItemWhereFroms "$f" 2>&1 | tr -d '\n' | cut -c1-120) | $(xattr -p com.apple.metadata:kMDItemWhereFroms "$f" 2>&1 | head -c 200)"; done; kill $ears 2>/dev/null
events "click menu item \"Share…\" of menu 1 of menu bar item \"File\" of menu bar 1 of $US" | head -c 100; echo; sleep 2.5; shot 'share'; hands key 53 wait 500
hands click $(at 245 482) wait 2500; shot 'letter'; /tmp/wins | cut -c1-200; pkill -x Mail; sleep 1; front
echo '--- The menu bar where nothing can be done'
hands key 17 cmd wait 900; for m in File Edit View History; do echo "  $m on an empty tab: $(events "tell $US to get {name, enabled} of every menu item of menu 1 of menu bar item \"$m\" of menu bar 1" | cut -c1-700)"; done; hands key 13 cmd wait 500
echo '--- What VoiceOver finds of a notice'
go http://127.0.0.1:8765/in.html; /tmp/things tree 30 | wc -l; hands key 1 cmd shift wait 1200 key 1 cmd shift wait 900; shot 'notice'; /tmp/things tree 30 > /tmp/tree.txt; wc -l < /tmp/tree.txt; grep -n -i 'comes back\|keep it\|status' /tmp/tree.txt | head; tail -12 /tmp/tree.txt | cut -c1-160; sleep 1; echo ' once more:'; /tmp/things tree 30 | grep -i 'comes back\|keep it'; hands key 1 cmd shift wait 900
echo '--- Beside Safari'
go http://127.0.0.1:8765/compare.html; shot 'compare-ours'; open -a Safari http://127.0.0.1:8765/compare.html; sleep 6; events 'tell process "Safari" to set position of window 1 to {25, 40}' > /dev/null; events 'tell process "Safari" to set size of window 1 to {760, 640}' > /dev/null; sleep 1.5; shot 'compare-safari'; pkill -x Safari; sleep 1; front
ls ~/Library/Logs/DiagnosticReports 2>/dev/null | grep -i hemo; hands key 12 cmd wait 2500; echo "so many are left: $(pgrep hemo | wc -l)"; rm -rf out/Hemoglobin.app ~/Desktop/note.txt ~/Desktop/page.html ~/Desktop/picture.png ~/Desktop/place.webloc; true
