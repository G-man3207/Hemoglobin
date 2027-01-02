#!/bin/bash
. .github/mac-tools.sh; set +u
cp .github/probe/shorts.html site/; defaults write -g NSUserDictionaryReplacementItems -array '{ on = 1; replace = omw; with = "On my way!"; }' '{ on = 1; replace = "@@"; with = "me@example.com"; }'
now() { sleep 0.5; events "get name of window 1 of $1"; }
fill() {
  local y=$(($3 + 27)); for k in 0 1 2 3 4 5 6 7 8 9; do hands click $(($2 + 200)) $y wait 250 type 'omw ' wait 250 key 19 shift key 19 shift key 49 wait 250; y=$((y + 40)); done; now "$1"
  hands click $(($2 + 200)) $(($3 + 27)) wait 200 key 0 cmd wait 100 key 51 wait 200 type '(omw), ' wait 200; now "$1" | cut -c1-60; hands key 6 cmd wait 400; echo "  after Command+Z: $(now "$1" | cut -c1-60)"; hands key 6 cmd wait 400; echo "  and once more: $(now "$1" | cut -c1-60)"
  hands key 0 cmd wait 100 key 51 wait 200 type 'xomw omwx omx' key 51 type 'w ' wait 300; echo "  only whole ones, and mended with Backspace: $(now "$1" | cut -c1-60)"
  hands key 0 cmd wait 100 key 51 wait 200 type 'omw' wait 200 key 36 wait 300; echo "  and Return: $(now "$1" | cut -c1-60)"; hands key 0 cmd wait 100 key 51 wait 200 type 'omw' wait 200 key 48 wait 300; echo "  and Tab: $(now "$1" | cut -c1-60)"; hands click $(($2 + 200)) $(($3 + 27 + 80)) wait 200 key 0 cmd wait 100 key 51 wait 200 type 'omw' wait 200 key 36 type 'x' wait 300; echo "  Return in a large field: $(now "$1" | cut -c1-120)"; hands click $(($2 + 200)) $(($3 + 27)) wait 200; hands key 96 wait 300; echo "  what the page heard: $(now "$1")"
}
if [ -f hemo ]; then make_app; A=$PWD/out/Hemoglobin.app; rm -rf "$HOME/Library/Application Support/hemo"; open -a $A http://127.0.0.1:8765/shorts.html; sleep 5; events "set position of window 1 of $US to {25, 40}"; events "set size of window 1 of $US to {973, 653}"; sleep 1; read -r x y w h <<< "$(place)"; echo '--- ours'; fill "$US" $x $((y + 81)); shot 'ours'
  echo '  the address bar:'; hands key 37 cmd wait 300 type 'omw ' wait 400; shot 'address'; hands key 53 wait 300 key 12 cmd wait 2000; rm -rf out/Hemoglobin.app; fi
S='(first process whose name is "Safari")'; open -a Safari http://127.0.0.1:8765/shorts.html; sleep 8; events "set position of window 1 of $S to {25, 40}"; events "set size of window 1 of $S to {973, 653}"; sleep 1; shot 'safari-before'
f=$(osascript -e 'tell application "System Events" to tell (first process whose name is "Safari") to get position of (first UI element of window 1 whose role is "AXGroup")' 2>&1); echo "  its page: $f"
echo '--- Safari'; fill "$S" 25 $((40 + ${BAR:-52})); shot 'safari'; osascript -e 'tell application "Safari" to quit' 2>&1; true
