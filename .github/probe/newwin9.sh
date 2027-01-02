#!/bin/bash
. .github/mac-tools.sh; set +u; P=$PWD/.github/probe; REPO=$PWD; H="$HOME/Library/Application Support/hemo"; os=mac$(sw_vers -productVersion | cut -d. -f1)
clang -O2 -fobjc-arc -framework Cocoa -framework ScreenCaptureKit -framework CoreMedia -framework CoreVideo -framework ImageIO -o /tmp/film9 $P/film9.m 2>&1 | grep -A3 error; clang -fobjc-arc -framework Cocoa -Wno-objc-method-access -o /tmp/screen2 $P/screen2.m 2>&1 | grep error
/tmp/screen2 1440 900 0 0 0 main & screen=$!; sleep 6; /tmp/screen2; mkdir -p /tmp/web; echo '<!doctype html><title>Page</title><style>body{background:#9ec5e8}</style><h1>Page</h1>' > /tmp/web/page.html; (cd /tmp/web; python3 -c "
import http.server, socketserver
class S(http.server.ThreadingHTTPServer):
    def server_bind(self): socketserver.TCPServer.server_bind(self); self.server_name, self.server_port = '127.0.0.1', 8771
S(('127.0.0.1', 8771), http.server.SimpleHTTPRequestHandler).serve_forever()" > /dev/null 2>&1) & web=$!; sleep 1
try() { # WHO APP PROCESS
  open -a "$2" http://127.0.0.1:8771/page.html; sleep ${4:-7}; events "tell process \"$3\" to set frontmost to true" > /dev/null; events "tell process \"$3\" to set position of window 1 to {60, 60}" > /dev/null; events "tell process \"$3\" to set size of window 1 to {1000, 700}" > /dev/null; sleep 1.5; hands move 1430 890
  echo "--- $1: $(events "tell process \"$3\" to count windows") window"; TIMES=${TIMES:-12} MOST=40 /tmp/film9 120 180 900 500 1600 $os-$1 key 45 cmd / key 13 cmd 2>&1 | sed 's/^/  /'; echo "  windows after that: $(events "tell process \"$3\" to count windows")"; screencapture -x "$REPO/out/$os-$1-after.png"; hands key 12 cmd wait 1500; pkill -x "$3"; sleep 1; }
defaults write com.google.Chrome DefaultBrowserSettingEnabled -bool false; mkdir -p ~/Library/"Application Support"/Google/Chrome; touch ~/Library/"Application Support"/Google/Chrome/'First Run'
for w in ${WHO:-trial old Safari Chrome}; do case $w in
  trial|old) rm -rf /tmp/m "$H"; mkdir -p /tmp/m; ditto -xk /tmp/$w.zip /tmp/m; try $w /tmp/m/Hemoglobin.app hemo;;
  Safari) try Safari Safari Safari;;
  Chrome) [ -d "/Applications/Google Chrome.app" ] && try Chrome "Google Chrome" "Google Chrome" 12 || echo 'no Chrome here';; esac; done
kill $web $screen; ls ~/Library/Logs/DiagnosticReports 2> /dev/null | grep -i hemo; rm -rf /tmp/m "$H"; true
