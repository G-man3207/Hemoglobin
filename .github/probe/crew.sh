#!/bin/bash
. .github/mac-tools.sh; set +u; C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'; cp .github/probe/crew.html .github/probe/soak.html site/; sysctl -n hw.ncpu hw.memsize | tr '\n' ' '; echo
python3 -c '
import http.server, socketserver
class H(http.server.SimpleHTTPRequestHandler):
    def __init__(self, *a): super().__init__(*a, directory="site")
    def end_headers(self):
        self.send_header("Cross-Origin-Opener-Policy", "same-origin"); self.send_header("Cross-Origin-Embedder-Policy", "require-corp"); super().end_headers()
    def log_message(self, *a): pass
class S(http.server.ThreadingHTTPServer):
    def server_bind(self): socketserver.TCPServer.server_bind(self); self.server_name, self.server_port = "127.0.0.1", 8767
S(("127.0.0.1", 8767), H).serve_forever()' & serves=$!
[ -f /tmp/trial.zip ] || [ ! -f hemo ] || { make_app; ditto -ck --keepParent out/Hemoglobin.app /tmp/trial.zip; rm -rf out/Hemoglobin.app; }; case " ${WHO:-old} " in *' old '*) curl -fsSL -o /tmp/old.zip https://github.com/G-man3207/Hemoglobin/releases/download/v${OLD:-0.6.7}/Hemoglobin-macos-arm64.zip;; esac
for which in ${WHO:-old chrome trial}; do
  case $which in chrome) W='process "Google Chrome"'; ("$C" --user-data-dir=/tmp/c-crew --no-first-run --no-default-browser-check --disable-search-engine-choice-screen "http://127.0.0.1:8767/crew.html" > /dev/null 2>&1 < /dev/null) & sleep 6;;
    *) [ -f /tmp/$which.zip ] || continue; W=$US; rm -rf "$HOME/Library/Application Support/hemo" /tmp/m; mkdir /tmp/m; ditto -xk /tmp/$which.zip /tmp/m; open --stderr $PWD/out/said-$which.txt /tmp/m/Hemoglobin.app; sleep 6; hands key 37 cmd wait 300 type "http://127.0.0.1:8767/crew.html" key 36 wait 500;; esac
  echo "  $which"; before=; for i in $(seq 60); do sleep 2; t=$(events "get name of window 1 of $W" | sed 's/ — Hemoglobin//; s/ - Google Chrome//'); [ "$t" = 'crew 12' ] && break; done; echo "    after $((i * 2)) s: $t"
  case $which in chrome) ;; *) A=/tmp/m/Hemoglobin.app/Contents/MacOS/hemo; $A --session c --once open "http://127.0.0.1:8767/crew.html" then wait "all through" then text 2>&1 | grep -v "^$" | sed 's/^/    (without a window) /' | cut -c1-220 | head -16; for p in $(pgrep -f 'hemo --page'); do echo "    $(ps -o pid=,rss= -p $p) $(sudo footprint -p $p 2>/dev/null | sed -n 's/.*phys_footprint: *//p' | head -1), threads $(ps -M -p $p | tail -n +2 | wc -l | tr -d ' ')"; done;; esac
  shot "crew-$which"; hands key 15 cmd wait 4000; t=$(events "get name of window 1 of $W"); echo "    a reload in the middle of the next round: $t"; hands wait 1500 key 15 cmd wait 200 key 15 cmd wait 3000; echo "    and three quick ones: $(events "get name of window 1 of $W")"
  case $which in chrome) pkill -f 'Google Chrome'; sleep 1; rm -rf /tmp/c-crew;; *) hands key 12 cmd wait 2500; echo "    so many are left: $(pgrep hemo | wc -l | tr -d ' ')"; pkill -x hemo; head -5 out/said-$which.txt;; esac; sleep 2
done
for which in ${WHO:-old chrome trial}; do [ $which = chrome ] && continue; [ -f /tmp/$which.zip ] || continue; rm -rf /tmp/m; mkdir /tmp/m; ditto -xk /tmp/$which.zip /tmp/m; A="perl -e alarm(shift);exec(@ARGV) 120 /tmp/m/Hemoglobin.app/Contents/MacOS/hemo --session soak"
  $A open "http://127.0.0.1:8767/soak.html" > /dev/null 2>&1; echo "  soak, $which"
  look() { for p in $(pgrep -f 'hemo --page'); do echo "      $1: $(sudo footprint -p $p 2>/dev/null | sed -n 's/.*phys_footprint: *//p' | head -1), $(ps -M -p $p | tail -n +2 | wc -l | tr -d ' ') threads, $(sudo lsof -p $p 2>/dev/null | wc -l | tr -d ' ') files"; done | sort -t: -k2 -rn | head -1; }
  look 'at the start'; for part in one cut asleep grow one; do echo "    $part: $($A eval "const t0 = performance.now(); const r0 = await parts.$part(); r0 + ' in ' + Math.round(performance.now() - t0) + ' ms'" 2>&1 | tail -1 | cut -c1-200)"; look 'right after'; done; sleep 12; look '12 s later'
  for i in 1 2 3 4 5; do $A eval "await parts.stay()" > /dev/null 2>&1; $A reload > /dev/null 2>&1; done; sleep 3; look 'after five reloads with 8 at work'; echo "    still answers: $($A eval '1 + 1' 2>&1 | tail -1)"; $A quit > /dev/null 2>&1; sleep 1; echo "    left: $(pgrep hemo | wc -l | tr -d ' ')"; pkill hemo; done
kill $serves; ls ~/Library/Logs/DiagnosticReports 2>/dev/null | grep -i hemo; rm -rf /tmp/m "$HOME/Library/Application Support/hemo"; true
