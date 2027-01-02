#!/bin/bash
. .github/mac-tools.sh; set +u; P=.github/probe; C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'; cp $P/editkeys.html site/
[ -f /tmp/trial.zip ] || [ ! -f hemo ] || { make_app; ditto -ck --keepParent out/Hemoglobin.app /tmp/trial.zip; rm -rf out/Hemoglobin.app; }; case " ${WHO:-old} " in *' old '*) curl -fsSL -o /tmp/old.zip https://github.com/G-man3207/Hemoglobin/releases/download/v${OLD:-0.6.6}/Hemoglobin-macos-arm64.zip;; esac
python3 -c '
import http.server, socketserver, urllib.parse
class H(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        open("/tmp/editkeys.txt", "a").write("    " + urllib.parse.unquote(self.path[2:]) + "\n"); self.send_response(204); self.end_headers()
    def log_message(self, *a): pass
class S(http.server.ThreadingHTTPServer):
    def server_bind(self): socketserver.TCPServer.server_bind(self); self.server_name, self.server_port = "127.0.0.1", 8766
S(("127.0.0.1", 8766), H).serve_forever()' & hears=$!
K=(); add() { K+=("$1"); }
for c in 0 11 2 14 3 5 4 34 38 37 46 45 31 35 15 1 17 32 9 13 7 6; do add "$c ctrl"; done; for c in 0 11 14 3 45 35; do add "$c ctrl shift"; done; for c in 11 3 4 2; do add "$c ctrl alt"; done; add '11 ctrl alt shift'; add '3 ctrl alt shift'
for c in 123 124 125 126; do for m in '' shift alt 'alt shift' cmd 'cmd shift'; do add "$c $m"; done; done; for c in 123 124; do add "$c ctrl"; add "$c ctrl shift"; done
for m in '' shift alt cmd ctrl 'ctrl alt' 'alt shift'; do add "51 $m"; done; for m in '' shift alt cmd ctrl; do add "117 $m"; done
for m in '' shift alt ctrl cmd; do add "36 $m"; done; add '76 '; add '48 alt'; for c in 115 119 116 121; do for m in '' shift alt ctrl; do add "$c $m"; done; done; add '49 alt'; add '49 shift'; add '0 cmd'
for which in ${WHO:-old trial chrome safari}; do
  case $which in chrome) W='process "Google Chrome"'; app='Google Chrome'; ("$C" --user-data-dir=/tmp/c-edit --no-first-run --no-default-browser-check --disable-search-engine-choice-screen "http://127.0.0.1:8765/second.html" > /dev/null 2>&1 < /dev/null) & sleep 10;;
    safari) W='process "Safari"'; app=Safari; open -a Safari "http://127.0.0.1:8765/second.html"; sleep 8;;
    *) [ -f /tmp/$which.zip ] || continue; W=$US; rm -rf "$HOME/Library/Application Support/hemo" /tmp/m; mkdir /tmp/m; ditto -xk /tmp/$which.zip /tmp/m; app=/tmp/m/Hemoglobin.app; open $app; sleep 6;; esac
  echo "  $which"; : > /tmp/editkeys.txt; open -a "$app" "http://127.0.0.1:8765/editkeys.html"; sleep 2.5; events "set frontmost of $W to true" > /dev/null; hands writes com.apple.keylayout.ABC wait 500 > /dev/null; events "get name of window 1 of $W"
  for f in lines one rich; do s=(key 64 wait 200); for k in "${K[@]}"; do s+=(key 79 wait 50 key $k wait 170); done; s+=(key 79 wait 50 key 40 ctrl wait 170 key 16 ctrl wait 170 key 126 wait 170 key 16 ctrl wait 200); hands "${s[@]}"; done
  sleep 0.5; cat /tmp/editkeys.txt; shot "$which-end"
  case $which in chrome) pkill -f 'Google Chrome'; sleep 1; rm -rf /tmp/c-edit;; safari) pkill Safari;; *) pkill -x hemo;; esac; sleep 2
done; kill $hears; rm -rf /tmp/m "$HOME/Library/Application Support/hemo"; true
