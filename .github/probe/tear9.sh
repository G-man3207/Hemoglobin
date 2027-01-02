#!/bin/bash
. .github/mac-tools.sh; set +u; P=$PWD/.github/probe; H="$HOME/Library/Application Support/hemo"; A=/tmp/m/Hemoglobin.app; os=mac$(sw_vers -productVersion | cut -d. -f1)
swiftc -o /tmp/things .github/mac-things.swift 2>&1 | grep error; clang -O2 -fobjc-arc -framework Cocoa -framework ScreenCaptureKit -framework CoreMedia -framework CoreVideo -framework ImageIO -o /tmp/film9 $P/film9.m 2>&1 | grep -A3 error; clang -fobjc-arc -framework Cocoa -Wno-objc-method-access -o /tmp/screen2 $P/screen2.m 2>&1 | grep error
/tmp/screen2 1600 1000 ${FINE:-1} 0 0 main & screen=$!; sleep 6; /tmp/screen2; mkdir -p /tmp/web; for p in Tea Coffee Water; do echo "<!doctype html><title>$p</title><style>body{background:#9ec5e8}</style><h1>$p</h1>" > /tmp/web/$p.html; done
(cd /tmp/web; python3 -c "
import http.server, socketserver
class S(http.server.ThreadingHTTPServer):
    def server_bind(self): socketserver.TCPServer.server_bind(self); self.server_name, self.server_port = '127.0.0.1', 8771
S(('127.0.0.1', 8771), http.server.SimpleHTTPRequestHandler).serve_forever()" > /dev/null 2>&1) & web=$!; sleep 1
mid() { perl -e 'alarm shift; exec @ARGV' 15 /tmp/things all "$1" "$2" | sed -n 's/.* at \(-*[0-9]*\),\(-*[0-9]*\) \([0-9]*\)x\([0-9]*\)$/\1 \2 \3 \4/p' | head -1 | awk '{ print int($1 + $3 / 2), int($2 + $4 / 2) }'; }
size() { events "set position of window 1 of $US to {60, 60}" > /dev/null; events "set size of window 1 of $US to {900, 560}" > /dev/null; sleep 0.6; }
for round in 1 2; do for w in ${WHO:-old trial}; do [ -f /tmp/$w.zip ] || continue; rm -rf /tmp/m "$H"; mkdir -p /tmp/m "$H/default"; ditto -xk /tmp/$w.zip /tmp/m; echo '900 560' > "$H/default/window"; open -a $A http://127.0.0.1:8771/Tea.html; sleep 6; open -a $A http://127.0.0.1:8771/Coffee.html; sleep 1; open -a $A http://127.0.0.1:8771/Water.html; sleep 1.5; size; hands move 1590 990; echo "--- $w, round $round"
  KEEP=0 /tmp/film9 980 640 300 60 900 $w-new-$round key 45 cmd / key 13 cmd+shift | sed 's/^/  /'
  for i in $(seq ${TIMES:-8}); do r=$(mid AXRadioButton Coffee); [ -n "$r" ] || { echo '    NO Coffee'; break; }; KEEP=$([ $round$i$w = 11trial ] && echo 1 || echo 0) CURSOR=1 /tmp/film9 1100 740 460 200 1400 $os-$w-tear-$i down $r wait 120 glide $((${r% *} + 40)) $((${r#* } + 60)) 150 glide 1200 640 350 wait 250 mark up | sed 's/^/  /'; sleep 0.5
    echo "    windows: $(events "count windows of $US"), the front one at $(place)"; n=$(events "count windows of $US"); [ "$n" = 2 ] && { hands key 13 cmd wait 700; open -a $A http://127.0.0.1:8771/Coffee.html; sleep 1.2; size; }; done
  hands key 12 cmd wait 1500; pkill -x hemo; sleep 0.5; done; done
kill $web $screen; ls ~/Library/Logs/DiagnosticReports 2> /dev/null | grep -i hemo; rm -rf /tmp/m "$H"; true
