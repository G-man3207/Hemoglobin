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
server=$!; mkdir -p ~/Movies/tried; cat > ~/Movies/tried/bill.html <<'PAGE'
<!doctype html><meta charset=utf-8><title>bill</title><button onclick="const w = open('', 'bill', 'width=500,height=400'); w.document.write('<title>The bill</title><h1>Three cups: 9</h1>'); w.document.close(); document.title += ', a window: ' + w.document.title">Print the bill</button>
<script>try { history.pushState(0, '', '?cups=3'); document.title = 'bill ' + location.search } catch (e) { document.title = 'bill ' + e.name }
const q = indexedDB.open('bills', 1); q.onupgradeneeded = () => q.result.createObjectStore('all'); q.onerror = () => document.title += ', no database: ' + q.error.name
q.onsuccess = () => { const s = q.result.transaction('all', 'readwrite').objectStore('all'); s.put(9, 'last'); s.get('last').onsuccess = e => document.title += ', kept: ' + e.target.result }</script>
PAGE
middle_click() { osascript -l JavaScript -e 'ObjC.import("CoreGraphics"); function run(a) { const p = { x: +a[0], y: +a[1] }; $.CGEventPost(0, $.CGEventCreateMouseEvent($(), 5, p, 0)); delay(0.1); for (const kind of [25, 26]) { $.CGEventPost(0, $.CGEventCreateMouseEvent($(), kind, p, 2)); delay(0.05) } }' "$@" > /dev/null; }
all() { /tmp/things all "$1" "$2" 2> /dev/null; }; where() { all "$1" "$2" | sed -n 's/.* at \([0-9]*\),\([0-9]*\) \([0-9]*\)x\([0-9]*\)$/\1 \2 \3 \4/p' | head -1 | awk '{ print int($1 + $3 / 2), int($2 + $4 / 2) }'; }
name() { sleep 0.5; events "get name of window 1 of $US" | sed 's/ — Hemoglobin//' | cut -c1-120; }; wins() { events "get name of every window of $US" | sed 's/ — Hemoglobin//g' | cut -c1-200; }
tabs() { /tmp/things tree 40 | grep 'AXRadioButton\|AXTab' | grep -o '“[^”]*”' | tr -d '“”' | tr '\n' '|' | cut -c1-200; }; go() { hands key 37 cmd wait 300 type "$1" key 36 wait 1800; }
for which in ${WHO:-trial}; do rm -rf "$H" /tmp/m; mkdir /tmp/m; ditto -xk /tmp/$which.zip /tmp/m; open -a /tmp/m/Hemoglobin.app "$U/a"; sleep 7; echo "=== $which"
  events "set position of window 1 of $US to {5, 30}" > /dev/null; events "set size of window 1 of $US to {1000, 700}" > /dev/null; sleep 1; /tmp/things tree 40 > "out/$which-tree.txt"; head -40 "out/$which-tree.txt" | cut -c1-160
  echo '--- Command+F in Settings'; hands key 43 cmd wait 1500; echo "  the window: $(name)"; hands key 3 cmd wait 600 type dark wait 900; echo "  “dark” typed: $(/tmp/things tree 40 | grep -i 'result\|matches' | head -2 | tr '\n' ' ' | cut -c1-200)"; shot "$which-settings-found"; hands key 53 wait 800; echo "  Esc: $(/tmp/things tree 40 | grep -i 'result\|matches\|shown' | head -2 | tr '\n' ' ' | cut -c1-200)"; shot "$which-settings-all"
  hands key 3 cmd wait 500 type qqq wait 900; echo "  “qqq”: $(/tmp/things tree 40 | grep -i 'result\|matches' | head -2 | tr '\n' ' ' | cut -c1-200)"; hands key 53 wait 300 key 13 cmd wait 900; echo "  closed: $(name)"
  [ "$(events "count windows of $US")" = 0 ] && { hands key 45 cmd wait 1500; }
  echo '--- Command+G after Find'; go "$U/a"; hands key 3 cmd wait 500 type tea wait 700 key 36 wait 500 key 53 wait 600; echo "  Return once and Esc: $(name)"; hands key 5 cmd wait 700; echo "  Command+G: $(name)"; hands key 5 cmd wait 700; echo "  again: $(name)"; hands key 5 cmd shift wait 700; echo "  Command+Shift+G: $(name)"; shot "$which-find"
  echo '--- Back and Forward'; go "$U/b"; go "$U/c"; b=$(where AXButton Back); echo "  Back is at [$b], tabs: $(tabs)"; hands press $b cmd wait 1800; echo "  Command and a click: in front $(name), tabs: $(tabs)"; hands key 48 ctrl wait 1200; echo "    the other tab: $(name)"; hands click $b wait 1500; echo "    Back in it: $(name)"; hands key 13 cmd wait 900
  middle_click $b; sleep 1.8; echo "  the middle button: in front $(name), tabs: $(tabs)"; shot "$which-back"; hands key 48 ctrl wait 900; echo "    the other tab: $(name)"; hands key 13 cmd wait 900; hands click $b wait 1500; f=$(where AXButton Forward); hands press $f cmd wait 1800; echo "  Forward at [$f] with Command: in front $(name), tabs: $(tabs)"; hands key 48 ctrl wait 900; echo "    the other tab: $(name)"; hands key 13 cmd wait 900
  echo '--- a bookmark, in the list of all of them'; go "$U/star"; hands key 2 cmd wait 900 key 36 wait 700; go "$U/a"; star() { hands key 31 cmd shift wait 1300; s=$(where AXButton 'Page star'); [ -n "$s" ] || { echo "  it isn't there"; return; }; hands press $s "$@"; sleep 2; }
  star cmd; shot "$which-bookmark"; hands key 53 wait 500; echo "  Command: in front $(name)"; hands key 48 ctrl wait 900; echo "    the other tab: $(name)"; hands key 13 cmd wait 900
  star cmd shift; echo "  Command+Shift: in front $(name)"; shot "$which-bookmark-front"; hands key 13 cmd wait 900; star shift; echo "  Shift: windows $(wins)"; shot "$which-bookmark-window"; hands key 13 cmd wait 1200
  echo '--- Reload'; go "$U/a"; r=$(where AXButton Reload); echo "  Reload is at [$r]"; for how in '' shift cmd; do : > /tmp/asked; hands press $r $how wait 1500; echo "  ${how:-a plain click}: $(tr '\n' ';' < /tmp/asked)"; done; echo "  tabs: $(tabs)"
  echo '--- History and Bookmarks'; hands key 16 cmd wait 1300; echo "  Command+Y: $(name)"; hands key 3 cmd wait 500 type star wait 900; echo "  Command+F, “star”: $(/tmp/things tree 40 | grep 'Page ' | cut -c1-110 | head -4 | tr '\n' ';')"; shot "$which-history"; hands key 3 cmd wait 300 type qqq wait 900; echo "  “qqq”: $(/tmp/things tree 40 | grep -i 'nothing' | head -2 | tr '\n' ' ' | cut -c1-200)"; hands key 53 wait 500 key 53 wait 500
  hands key 31 cmd shift wait 1300 key 3 cmd wait 500 type qqq wait 900; echo "  Command+Shift+O, Command+F, “qqq”: $(/tmp/things tree 40 | grep -i 'nothing' | head -2 | tr '\n' ' ' | cut -c1-200)"; shot "$which-bookmarks"; hands key 53 wait 500 key 53 wait 500
  echo '--- a page of the disk'; open -a /tmp/m/Hemoglobin.app ~/Movies/tried/bill.html; sleep 3; echo "  $(name)"; hands click $(where AXButton 'Print the bill') wait 1800; echo "  pressed: windows $(wins)"; shot "$which-bill"
  hands key 12 cmd wait 1500; pkill -x hemo; sleep 1; done; kill $server; ls ~/Library/Logs/DiagnosticReports 2> /dev/null | grep -i hemo; rm -rf /tmp/m ~/Movies/tried "$H"; true
