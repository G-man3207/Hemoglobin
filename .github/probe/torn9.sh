#!/bin/bash
. .github/mac-tools.sh; set +u; P=$PWD/.github/probe; REPO=$PWD; H="$HOME/Library/Application Support/hemo"; A=/tmp/m/Hemoglobin.app; U=http://127.0.0.1:8765; os=mac$(sw_vers -productVersion | cut -d. -f1)
swiftc -o /tmp/things .github/mac-things.swift 2>&1 | grep error; clang -fobjc-arc -framework Cocoa -Wno-objc-method-access -o /tmp/screen2 $P/screen2.m 2>&1 | grep error; /tmp/screen2 1600 1000 1 0 0 main & screen=$!; sleep 6; /tmp/screen2
for p in Tea Coffee Water; do echo "<!doctype html><title>$p</title><style>body{background:#9ec5e8}</style><h1>$p</h1>" > site/$p.html; done
mid() { perl -e 'alarm shift; exec @ARGV' 15 /tmp/things all "$1" "$2" | sed -n 's/.* at \(-*[0-9]*\),\(-*[0-9]*\) \([0-9]*\)x\([0-9]*\)$/\1 \2 \3 \4/p' | head -1 | awk '{ print int($1 + $3 / 2), int($2 + $4 / 2) }'; }
size() { events "set position of window 1 of $US to {$1, $2}" > /dev/null; events "set size of window 1 of $US to {900, 560}" > /dev/null; sleep 0.7; }
for w in ${WHO:-trial old}; do [ -f /tmp/$w.zip ] || continue; for place in ${PLACES:-top side}; do rm -rf /tmp/m "$H"; mkdir -p /tmp/m "$H/default"; ditto -xk /tmp/$w.zip /tmp/m; echo '900 560 at 60 60' > "$H/default/window"; echo "$place 240" > "$H/default/side"; open -a $A $U/Tea.html; sleep 6; for p in Coffee Water; do open -a $A $U/$p.html; sleep 1.2; done
  for where in ${WHERE:-first second}; do echo "--- $w, tabs $place, on the $where screen"; [ $where = first ] && { X=60 Y=60; } || { X=1800 Y=100; }; n=0
    for to in '330 260' '520 330' '820 500' '300 660'; do size $X $Y; n=$((n + 1)); r=$(mid AXRadioButton Coffee); [ -n "$r" ] || { echo '    NO Coffee'; break; }; x=$((X + ${to% *})) y=$((Y + ${to#* }))
      hands down $r wait 120 drag $((${r% *} + 12)) $((${r#* } + 12)) wait 60 drag $((${r% *} + 30)) $((${r#* } + 40)) wait 60 drag $((x - 60)) $((y - 30)) wait 60 drag $((x - 20)) $((y - 10)) wait 60 drag $x $y wait 350 up $x $y wait 1300; read -r a b c d <<< "$(place)"; k=$(events "count windows of $US"); t=$(mid AXRadioButton Coffee)
      screencapture -C -x -D $([ $where = first ] && echo 1 || echo 2) "$REPO/out/$os-$w-$place-$where-$n.png"; echo "  let go at $x $y: windows $k, the new one at $a $b, $c x $d; the hand is at $((x - a)) $((y - b)) in it, its tab at $([ -n "$t" ] && echo $((${t% *} - a)) $((${t#* } - b)))"
      [ "$k" = 2 ] && { hands key 13 cmd wait 900; open -a $A $U/Coffee.html; sleep 1.4; }; done; done
  hands key 12 cmd wait 1500; pkill -x hemo; sleep 0.7; done; done
kill $screen; ls ~/Library/Logs/DiagnosticReports 2> /dev/null | grep -i hemo; rm -rf /tmp/m "$H"; true
