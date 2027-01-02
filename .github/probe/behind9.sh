#!/bin/bash
. .github/mac-tools.sh; set +u; swiftc -o /tmp/things .github/mac-things.swift 2>&1 | grep error; H="$HOME/Library/Application Support/hemo"; U=http://127.0.0.1:8766
python3 - <<'PY' > /dev/null 2>&1 &
import http.server, socketserver
class Page(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        path = self.path.split('?')[0]; script = path.endswith('.js'); tea = ' '.join(f'<p>Cup {i} of tea.</p>' for i in range(1, 9))
        body = b'window.came = 1' if script else (f'<!doctype html><meta charset=utf-8><title>Page {path[1:]}</title><script src=/part.js></script><h1>Page {path[1:]}</h1>{tea}<script>document.onselectionchange = () => {{ const s = getSelection(); if (s.rangeCount && !s.isCollapsed) document.title = `Page {path[1:]}: “${{s}}” in ${{s.anchorNode.parentNode.textContent}}` }}</script>').encode()
        open('/tmp/asked', 'a').write(f'{self.path} {self.headers.get("cache-control", "-")} {"if" if self.headers.get("if-none-match") else ""}\n')
        self.send_response(200); self.send_header('content-type', 'text/javascript' if script else 'text/html'); self.send_header('content-length', str(len(body))); self.send_header('cache-control', 'max-age=600'); self.end_headers(); self.wfile.write(body)
    def log_message(self, *a): pass
class Here(http.server.ThreadingHTTPServer):
    def server_bind(self): socketserver.TCPServer.server_bind(self); self.server_name, self.server_port = '127.0.0.1', 8766
Here(('127.0.0.1', 8766), Page).serve_forever()
PY
server=$!
middle_click() { osascript -l JavaScript -e 'ObjC.import("CoreGraphics"); function run(a) { const p = { x: +a[0], y: +a[1] }; $.CGEventPost(0, $.CGEventCreateMouseEvent($(), 5, p, 0)); delay(0.1); for (const kind of [25, 26]) { $.CGEventPost(0, $.CGEventCreateMouseEvent($(), kind, p, 2)); delay(0.05) } }' "$@" > /dev/null; }
all() { /tmp/things all "$1" "$2" 2> /dev/null; }; where() { all "$1" "$2" | sed -n 's/.* at \([0-9]*\),\([0-9]*\) \([0-9]*\)x\([0-9]*\)$/\1 \2 \3 \4/p' | head -1 | awk '{ print int($1 + $3 / 2), int($2 + $4 / 2) }'; }
name() { sleep 0.5; events "get name of window 1 of $US" | sed 's/ — Hemoglobin//' | cut -c1-120; }; wins() { events "get name of every window of $US" | sed 's/ — Hemoglobin//g' | cut -c1-200; }
tabs() { /tmp/things tree 40 | grep 'AXRadioButton\|AXTab' | grep -o '“[^”]*”' | tr -d '“”' | tr '\n' '|' | cut -c1-200; }; go() { hands key 37 cmd wait 300 type "$1" key 36 wait 1800; }
for which in ${WHO:-trial}; do rm -rf "$H" /tmp/m; mkdir /tmp/m; ditto -xk /tmp/$which.zip /tmp/m; open -a /tmp/m/Hemoglobin.app "$U/a"; sleep 7; echo "=== $which"
  events "set position of window 1 of $US to {5, 30}" > /dev/null; events "set size of window 1 of $US to {1000, 700}" > /dev/null; sleep 1
  for p in star moon; do go "$U/$p"; hands key 2 cmd wait 900 key 36 wait 700; done; go "$U/a"
  for list in 'History 16 cmd' 'Bookmarks 31 cmd shift'; do set -- $list; what=$1; shift; echo "--- $what"; hands key "$@" wait 1500; echo "  open: $(name), tabs: $(tabs)"; shot "$which-$what"
    s=$(for r in AXButton AXLink AXMenuItem AXCell AXRow AXGroup AXStaticText; do where $r 'Page star'; done | head -1); [ -n "$s" ] || /tmp/things tree 40 | grep 'Page ' | head -8 | cut -c1-160; echo "  “Page star” is at [$s]"; hands press $s cmd wait 1800; echo "  Command and a click: in front $(name), tabs: $(tabs)"; shot "$which-$what-click"
    hands key 3 cmd wait 500 type moon wait 900 key 125 wait 400; echo "  “moon” and the arrow: $(events "get value of attribute \"AXTitle\" of (get value of attribute \"AXFocusedUIElement\" of $US)" 2>&1 | cut -c1-120)"; hands key 36 cmd wait 1800; echo "  Command+Return: in front $(name), tabs: $(tabs)"; shot "$which-$what-return"
    hands key 53 wait 500 key 53 wait 500; hands key 48 ctrl wait 900; echo "  the next tab: $(name)"; hands key 48 ctrl wait 900; echo "  the one behind that: $(name)"; for i in 1 2 3; do [ "$(tabs | tr -cd '|' | wc -c)" -gt 1 ] && hands key 13 cmd wait 900; done; go "$U/a"; done
  hands key 12 cmd wait 1500; pkill -x hemo; sleep 1; done; kill $server; ls ~/Library/Logs/DiagnosticReports 2> /dev/null | grep -i hemo; rm -rf /tmp/m "$H"; true
