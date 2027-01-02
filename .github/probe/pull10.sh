#!/bin/bash
. .github/mac-tools.sh; set +u; P=$PWD/.github/probe; H="$HOME/Library/Application Support/hemo"; A=/tmp/m/Hemoglobin.app
swiftc -o /tmp/things .github/mac-things.swift 2>&1 | grep error; clang -fobjc-arc -framework Cocoa -Wno-objc-method-access -o /tmp/screen2 $P/screen2.m 2>&1 | grep error
/tmp/screen2 1600 1000 1 0 0 main & screen=$!; sleep 6; for p in Tea Coffee Water; do echo "<!doctype html><title>$p</title><h1>$p</h1>" > site/$p.html; done
mid() { perl -e 'alarm shift; exec @ARGV' 15 /tmp/things all "$1" "$2" | sed -n 's/.* at \(-*[0-9]*\),\(-*[0-9]*\) \([0-9]*\)x\([0-9]*\)$/\1 \2 \3 \4/p' | head -1 | awk '{ print int($1 + $3 / 2), int($2 + $4 / 2) }'; }
for w in ${WHO:-trial old}; do [ -f /tmp/$w.zip ] || continue; rm -rf /tmp/m; mkdir -p /tmp/m; ditto -xk /tmp/$w.zip /tmp/m; echo "=== $w, $($A/Contents/MacOS/hemo --version), macOS $(sw_vers -productVersion)"
  for look in ${LOOKS:-top side named}; do rm -rf "$H"; mkdir -p "$H/default"; echo '700 400 at 60 60' > "$H/default/window"; [[ $look == top || $look == pins ]] || echo 'side 240' > "$H/default/side"
    [ $look = pins ] && printf '[Favourites]\nhttp://127.0.0.1:8765/Pin.html Mail\nhttp://127.0.0.1:8765/Pin.html?2 Calendar\n[Bookmarks]\n' > "$H/default/bookmarks"
    [ $look = named ] && { printf '0 sand shared Home\n1 sea shared Work\n' > "$H/default/spaces"; printf '[Pinned]\nhttp://127.0.0.1:8765/Pin.html A pin\n[Bookmarks]\n' > "$H/default/bookmarks"; }
    open -a $A http://127.0.0.1:8765/Tea.html; sleep 6; for p in Coffee Water; do open -a $A http://127.0.0.1:8765/$p.html; sleep 1.2; done; shot "$w-$look-before"
    for to in '850 500' '800 300'; do r=$(mid AXRadioButton Coffee); [ -n "$r" ] || { echo "    $look: NO Coffee"; continue; }; read -r tx ty <<< "$to"; read -r rx ry <<< "$r"
      hands down $rx $ry wait 120 drag $((rx + 30)) $((ry + 30)) wait 80 drag $(((rx + tx) / 2)) $(((ry + ty) / 2)) wait 80 drag $((tx - 5)) $((ty - 5)) wait 80 drag $tx $ty wait 250 up $tx $ty wait 1800; shot "$w-$look-${to// /-}"
      read -r nx ny <<< "$(mid AXRadioButton Coffee)"; echo "    $look, let go at $tx,$ty: $(events "count windows of $US") windows, the front one at $(place), its tab $((nx - tx)),$((ny - ty)) beside the mouse"; hands key 13 cmd wait 900; open -a $A http://127.0.0.1:8765/Coffee.html; sleep 1.5; done
    events "set frontmost of $US to true" > /dev/null; hands key 12 cmd wait 1500; pkill -x hemo; sleep 0.5; done; done
kill $screen; ls ~/Library/Logs/DiagnosticReports 2> /dev/null | grep -i hemo; rm -rf /tmp/m "$H"; true
