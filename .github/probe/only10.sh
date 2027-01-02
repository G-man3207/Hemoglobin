#!/bin/bash
. .github/mac-tools.sh; set +u; P=$PWD/.github/probe; H="$HOME/Library/Application Support/hemo"; A=/tmp/m/Hemoglobin.app; U=http://127.0.0.1:8765
swiftc -o /tmp/things .github/mac-things.swift 2>&1 | grep error; clang -fobjc-arc -framework Cocoa -Wno-objc-method-access -o /tmp/screen2 $P/screen2.m 2>&1 | grep error
/tmp/screen2 1600 1000 1 0 0 main & screen=$!; sleep 6; for p in Tea Coffee Pin; do echo "<!doctype html><title>$p</title><h1>$p</h1>" > site/$p.html; done
mid() { perl -e 'alarm shift; exec @ARGV' 15 /tmp/things all "$1" "$2" | sed -n 's/.* at \(-*[0-9]*\),\(-*[0-9]*\) \([0-9]*\)x\([0-9]*\)$/\1 \2 \3 \4/p' | head -1 | awk '{ print int($1 + $3 / 2), int($2 + $4 / 2) }'; }
pull() { local rx ry; read -r rx ry <<< "$1"; hands down $rx $ry wait 120 drag $((rx + 30)) $((ry + 30)) wait 80 drag $(((rx + $2) / 2)) $(((ry + $3) / 2)) wait 80 drag $(($2 - 5)) $(($3 - 5)) wait 80 drag $2 $3 wait 250 up $2 $3 wait 1800; }
all() { echo "$(events "count windows of $US") windows: $(events "get {name, position, size} of every window of $US")"; }
fresh() { events "set frontmost of $US to true" > /dev/null; hands key 12 cmd wait 1500; pkill -x hemo; sleep 0.5; rm -rf "$H"; mkdir -p "$H/default"; echo '700 400 at 60 60' > "$H/default/window"; [ "$1" = yes ] && printf '[Favourites]\nhttp://127.0.0.1:8765/Pin.html Mail\nhttp://127.0.0.1:8765/Pin.html?2 Calendar\n[Bookmarks]\n' > "$H/default/bookmarks"; open -a $A $U/Coffee.html; sleep 6; }
for w in ${WHO:-trial old}; do [ -f /tmp/$w.zip ] || continue; rm -rf /tmp/m; mkdir -p /tmp/m; ditto -xk /tmp/$w.zip /tmp/m; echo "=== $w, $($A/Contents/MacOS/hemo --version), macOS $(sw_vers -productVersion)"
  for pins in ${PINS:-no yes}; do fresh $pins; echo "  pins: $pins. Before: $(all)"
    r=$(mid AXRadioButton Coffee); [ -n "$r" ] || { echo "    there is no tab to take (one tab alone shows none), so by its title bar nobody can pull it"; shot "$w-$pins-none"; continue; }
    pull "$r" 850 500; read -r nx ny <<< "$(mid AXRadioButton Coffee)"; echo "    (1) let go at 850,500: $(all), its tab $((nx - 850)),$((ny - 500)) beside the mouse"; shot "$w-$pins-1"
    hands key 45 cmd wait 1800; echo "    (2) Command+N: $(all)"; shot "$w-$pins-2"
    fresh $pins; hands key 45 cmd wait 1500 key 37 cmd wait 300 type "127.0.0.1:8765/Tea.html" key 36 wait 1500; events "set position of window 1 of $US to {820, 480}" > /dev/null; sleep 0.8; t=$(mid AXRadioButton Tea); events "perform action \"AXRaise\" of window 2 of $US" > /dev/null; sleep 0.8; r=$(mid AXRadioButton Coffee); echo "    two windows: Tea's tab at ${t:-?}, Coffee's at ${r:-?}"
    [ -n "$t" ] && [ -n "$r" ] && { read -r tx ty <<< "$t"; pull "$r" $((tx + 60)) $ty; echo "    (3) Coffee dropped on Tea's tabs: $(all)"; shot "$w-$pins-3"; }
    fresh $pins; events "tell window 1 of $US to perform action \"AXZoomWindow\" of (first button whose subrole is \"AXFullScreenButton\")" > /dev/null; sleep 1.2; b=$(all); r=$(mid AXRadioButton Coffee); [ -n "$r" ] && { pull "$r" 850 500; echo "    (4) as large as the screen, before: $b"; echo "        and after: $(all)"; shot "$w-$pins-4"; }; done; done
events "set frontmost of $US to true" > /dev/null; hands key 12 cmd wait 1500; pkill -x hemo; kill $screen; ls ~/Library/Logs/DiagnosticReports 2> /dev/null | grep -i hemo; rm -rf /tmp/m "$H"; true
