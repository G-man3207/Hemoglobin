#!/bin/bash
. .github/mac-tools.sh; set +u; P=.github/probe; H="$HOME/Library/Application Support/hemo"; U=http://127.0.0.1:8765; A=/tmp/m/Hemoglobin.app; M=com.apple.inputmethod; L=com.apple.keylayout; C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'; K=${KEYS:-$M.Korean.2SetKorean $M.Kotoeri.RomajiTyping.Japanese}
sed -n "/^cat > site\/tongue.html/,/^PAGE$/p; /^cat > \/tmp\/tongue.js/,/^JS$/p" $P/tongue10.sh > /tmp/parts.sh; . /tmp/parts.sh
writes() { osascript -l JavaScript /tmp/tongue.js 2>&1 | tail -1 | sed 's/.*\.//'; }
pick() { local r; for i in 1 2 3; do r=$(osascript -l JavaScript /tmp/tongue.js "$1" 2>&1 | tail -1); [ "$r" = 0 ] && break; sleep 0.6; done; [ "$r" = 0 ] || echo "  $1 can't be chosen: $r"; sleep 1; }
into() { hands click $((X + 200)) $((Y + HIGH + $1 + 20)) wait 500; }
front() { events "set frontmost of $1 to true" > /dev/null; sleep 1.2; }
field() { osascript -e "tell application \"System Events\" to tell $W1 to get value of attribute \"AXValue\" of (get value of attribute \"AXFocusedUIElement\")" 2>&1 | tr '\n' ' ' | sed 's/ *$//' | cut -c1-40; }
say() { local w=$(writes); hands type 'kaki'; sleep 0.9; echo "      $1: macOS says $w, came: $(field)"; [ -n "$2" ] && shot "$2"; hands key 53 wait 150 key 53 wait 150 key 53 wait 150; }
clean() { into 20; hands key 0 cmd key 51 wait 200; }
for w in ${WHO:-old}; do case $w in safari) W1='process "Safari"'; open -a Safari $U/tongue.html; sleep 8;; chrome) W1='process "Google Chrome"'; ("$C" --user-data-dir=/tmp/c-wh --no-first-run --no-default-browser-check --disable-search-engine-choice-screen $U/tongue.html > /dev/null 2>&1 < /dev/null) & sleep 9;;
    *) [ -f /tmp/$w.zip ] || continue; W1=$US; rm -rf /tmp/m "$H"; mkdir /tmp/m; ditto -xk /tmp/$w.zip /tmp/m; open -a $A $U/tongue.html; sleep 6;; esac
  events "set position of window 1 of $W1 to {20, 40}" > /dev/null; events "set size of window 1 of $W1 to {960, 640}" > /dev/null; front "$W1"
  read -r X Y <<< "$(events "get position of window 1 of $W1" | tr -d ,)"; HIGH=$(events "get name of window 1 of $W1" | grep -o 'Tongue [0-9]*' | cut -d' ' -f2); echo "=== $w: $HIGH above the page, at $X $Y"
  for k in $K; do echo "    ${k##*.}"; pick $L.ABC; clean
    pick "$k"; say "the page's field, right after the keyboard was chosen" "$w-${k##*.}-page"; clean
    hands key 37 cmd wait 700; say "Command+L" "$w-${k##*.}-address"; clean
    say "the page's field again"; clean
    front 'process "Finder"'; front "$W1"; hands key 37 cmd wait 700; say "Command+L after a visit to the Finder"; clean
    into 100; into 20; say "the page's field after a password field"; clean
    hands key 37 cmd wait 700; say "Command+L after a password field"; clean
    pick $L.ABC; hands key 37 cmd wait 700; pick "$k"; say "the keyboard chosen in the address"; clean
    hands key 3 cmd wait 700; say "Command+F"; clean
    hands key 17 cmd wait 1200; say "Command+T"; hands key 13 cmd wait 700; clean; done
  pick $L.ABC; case $w in safari) pkill -x Safari;; chrome) pkill -f 'Google Chrome'; sleep 1; rm -rf /tmp/c-wh;; *) hands key 12 cmd wait 1500; pkill -x hemo;; esac; sleep 1.5; done
rm -rf /tmp/m "$H"; true
