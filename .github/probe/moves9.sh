#!/bin/bash
. .github/mac-tools.sh; set +u; P=$PWD/.github/probe; H="$HOME/Library/Application Support/hemo"; A=/tmp/m/Hemoglobin.app; V=http://127.0.0.1:8766; os=mac$(sw_vers -productVersion | cut -d. -f1); X=200 Y=80 W=1100 T=760
swiftc -o /tmp/things .github/mac-things.swift 2>&1 | grep error; clang -fobjc-arc -framework Cocoa -Wno-objc-method-access -o /tmp/screen2 $P/screen2.m 2>&1 | grep error; clang -O2 -fobjc-arc -framework Cocoa -framework ScreenCaptureKit -framework CoreMedia -framework CoreVideo -framework ImageIO -o /tmp/film9 $P/film9.m 2>&1 | grep -A3 error
mkdir -p /tmp/look/plugs; cp $P/look-site.py /tmp/look/site9.py; cat > /tmp/look/run.py <<'PY'
import http.server, socketserver, sys
sys.path.insert(0, '/tmp/look')
import site9
class Here(http.server.ThreadingHTTPServer):
    daemon_threads = True
    def server_bind(self): socketserver.TCPServer.server_bind(self); self.server_name, self.server_port = '127.0.0.1', 8766
Here(('127.0.0.1', 8766), site9.Site).serve_forever()
PY
python3 /tmp/look/run.py > /dev/null 2>&1 & web=$!
limit() { perl -e 'alarm shift; exec @ARGV' "$@"; }; motion() { defaults write com.apple.universalaccess reduceMotion -bool $1; killall cfprefsd 2> /dev/null; sleep 1; }
mid() { limit 15 /tmp/things all "$1" "$2" | sed -n 's/.* at \(-*[0-9]*\),\(-*[0-9]*\) \([0-9]*\)x\([0-9]*\)$/\1 \2 \3 \4/p' | head -1 | awk '{ print int($1 + $3 / 2), int($2 + $4 / 2) }'; }
start() { rm -rf "$H" /tmp/m; mkdir -p "$H/default" /tmp/m; ditto -xk /tmp/$1.zip /tmp/m; echo "$2 240" > "$H/default/side"; echo "$W $T" > "$H/default/window"; open -a $A "$V/tides"; sleep 6; for p in news code garden music; do open -a $A "$V/$p"; sleep 0.9; done; events "set position of window 1 of $US to {$X, $Y}" > /dev/null; events "set size of window 1 of $US to {$W, $T}" > /dev/null; sleep 1; hands key 18 cmd wait 400 move 900 700 wait 600; }
end() { hands key 12 cmd wait 1500; pkill -x hemo; sleep 0.7; }
/tmp/screen2 1600 1000 ${FINE:-1} 0 0 main & screen=$!; sleep 6; /tmp/screen2; events "tell appearance preferences to set dark mode to $([ "$LOOK" = dark ] && echo true || echo false)" > /dev/null; sleep 1.5
for still in ${STILL:-false}; do motion $still; echo "=== $os, less motion: $(osascript -l JavaScript -e 'ObjC.import("AppKit"); $.NSWorkspace.sharedWorkspace.accessibilityDisplayShouldReduceMotion')"
  for place in ${PLACE:-top side}; do [ $place = top ] && bar="$X $Y $W 80" || bar="$X $Y 260 460"
    for round in $(seq ${ROUNDS:-2}); do for which in ${WHO:-old trial}; do [ -f /tmp/$which.zip ] || continue; start $which $place; n=$which-$place-$round; export KEEP=0 TIMES=${TIMES:-15}
      /tmp/film9 $bar 420 $n-tab key 17 cmd / key 13 cmd | grep middle; /tmp/film9 $X $Y $W $T 420 $n-switch key 48 ctrl | grep middle; m=$(mid AXPopUpButton Menu); [ -n "$m" ] && /tmp/film9 $X $Y $W $T 420 $n-menu click $m / key 53 - | grep middle; /tmp/film9 $X $Y $W $T 420 $n-address key 37 cmd / key 53 - | grep middle
      [ $place = side ] && /tmp/film9 $X $Y $W $T 520 $n-side key 1 cmd+shift | grep middle; end; done; done; unset KEEP TIMES
    for which in trial $KEEPS; do start $which $place; n=$os-$which-$place$([ $still = true ] && echo -still); [ $still = true ] && export MOST=6
      /tmp/film9 $bar 420 $n-new key 17 cmd / key 13 cmd; if [ $place = top ]; then a="$((X + 200)) $((Y + 20))"; b="$((X + 640)) $((Y + 22))"; else r=$(mid AXRadioButton 'Harbour'); a=$r; b="${r% *} $((${r#* } + 74))"; fi
      c=$(mid AXRadioButton Harbour); [ -n "$c" ] && { hands move $c wait 600; x=$(mid AXButton 'Close tab'); /tmp/film9 $bar 420 $n-cross click $([ $place = top ] && echo "$((${c% *} + 96)) ${c#* }" || echo "$((${c% *} + 100)) ${c#* }"); hands key 17 cmd shift wait 900; }
      r=$(mid AXRadioButton Pull); r=${r:-$(mid AXRadioButton Harbour)}; if [ $place = top ]; then to="$((${r% *} - 330)) $((${r#* } + 4))"; else to="${r% *} $((${r#* } + 72))"; fi
      CURSOR=1 /tmp/film9 $bar 420 $n-drag down $r mark glide $to 500 wait 150 up; hands move 900 700 wait 500
      r=$(mid AXRadioButton Harbour); CURSOR=1 MOST=24 /tmp/film9 $X $Y $W $T 200 $n-pull down $r mark glide $((${r% *} + 60)) $((${r#* } + 6)) 150 glide 800 520 450 wait 250; screencapture -C -x out/$n-pull-held.png; hands up 800 520 wait 1500; screencapture -C -x out/$n-pull-after.png; echo "  after it: $(events "count windows of $US") windows, the front one at $(place)"
      end; start $which $place; m=$(mid AXPopUpButton Menu); /tmp/film9 $X $Y $W $T 420 $n-menu click $m / key 53 -; [ $place = side ] && MOST=30 /tmp/film9 $X $Y $W $T 520 $n-side key 1 cmd+shift / key 1 cmd+shift; end; unset MOST; done
  done; done
kill $web $screen 2> /dev/null; events 'tell appearance preferences to set dark mode to false' > /dev/null; ls ~/Library/Logs/DiagnosticReports 2> /dev/null | grep -i hemo; rm -rf /tmp/m "$H"; true
