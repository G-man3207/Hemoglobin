#!/bin/bash
. .github/mac-tools.sh; set +u; P=$PWD/.github/probe; REPO=$PWD; H="$HOME/Library/Application Support/hemo"; A=/tmp/m/Hemoglobin.app; os=mac$(sw_vers -productVersion | cut -d. -f1); ARC="$HOME/Library/Application Support/Arc"
swiftc -o /tmp/things .github/mac-things.swift 2>&1 | grep error; clang -fobjc-arc -framework Cocoa -Wno-objc-method-access -o /tmp/screen2 $P/screen2.m 2>&1 | grep error
mkdir -p /tmp/look; cp $P/look-site.py /tmp/look/site9.py; cat > /tmp/look/run.py <<'PY'
import http.server, os, socketserver, sys, threading
sys.path.insert(0, '/tmp/look')
import site9
class Here(http.server.ThreadingHTTPServer):
    daemon_threads = True
    def server_bind(self): socketserver.TCPServer.server_bind(self); self.server_name, self.server_port = self.server_address[:2]
for port in range(8766, 8774): threading.Thread(target=Here(('127.0.0.1', port), site9.Site).serve_forever, daemon=True).start()
threading.Event().wait()
PY
python3 /tmp/look/run.py > /tmp/look/said 2>&1 & web=$!
cat > /tmp/look/arc.py <<'PY'
import json, os, sys
U = 'http://127.0.0.1:%d/%s'; items = []; n = [0]
def tab(title, port, name): n[0] += 1; i = f'T{n[0]}'; items.extend([i, {'id': i, 'title': None, 'childrenIds': [], 'data': {'tab': {'savedURL': U % (port, name), 'savedTitle': title}}}]); return i
def box(i, title, kids, kind='list'): items.extend([i, {'id': i, 'title': title, 'childrenIds': kids, 'data': {kind: {}}}]); return i
faves = [tab(*x) for x in [('Harbour News', 8766, 'news'), ('Tide pools of the North Sea', 8767, 'tides'), ('Allotment gardens in spring', 8768, 'garden'), ('Night train, live', 8769, 'music'), ('Pull requests · kelp', 8770, 'code'), ('Vegetable stew with barley', 8771, 'food'), ('Train times Gothenburg to Oslo', 8772, 'trains'), ('A very long title', 8773, 'long')]]
top = box('TOP', None, faves, 'itemContainer'); trip = box('F1', 'Oslo in March', [tab('Train times', 8772, 'trains?march'), box('F2', 'Hotels', [tab('Pension by the harbour', 8766, 'news?hotel')])]); both = box('S1', None, [tab('Tides', 8767, 'tides?left'), tab('Garden', 8768, 'garden?right')], 'splitView')
pins = {'a': box('PA', None, [tab('News of today', 8766, 'news?today'), trip, both], 'itemContainer'), 'b': box('PB', None, [tab('Reviews', 8770, 'code?reviews'), box('F3', 'Release', [tab('Checks', 8770, 'code?checks')])], 'itemContainer'), 'c': box('PC', None, [], 'itemContainer')}
today = box('DAY', None, [tab('Only for today', 8771, 'food?today')], 'itemContainer')
colour = lambda r, g, b: {'windowTheme': {'primaryColorPalette': {'midTone': {'red': r, 'green': g, 'blue': b, 'alpha': 1}}}}
spaces = []
for i, title, profile, c in [('a', 'Personal', {'default': True}, (0.25, 0.5, 1)), ('b', 'Work', {'custom': {'_0': {'directoryBasename': 'Profile 1'}}}, (0.2, 0.8, 0.3)), ('c', 'Garden', {'default': True}, (1, 0.6, 0.1))]: spaces += [i, {'id': i, 'title': title, 'profile': profile, 'containerIDs': ['unpinned', today, 'pinned', pins[i]], 'customInfo': colour(*c)}]
os.makedirs(sys.argv[1], exist_ok=True); json.dump({'version': 1, 'sidebar': {'containers': [{'global': {}}, {'spaces': spaces, 'items': items, 'topAppsContainerIDs': [{'default': True}, top]}]}}, open(sys.argv[1] + '/StorableSidebar.json', 'w'))
PY
limit() { perl -e 'alarm shift; exec @ARGV' "$@"; }; esc() { hands key 53 wait 400; }
boxes() { limit 15 /tmp/things all "$1" "$2" | sed -n 's/.* at \(-*[0-9]*\),\(-*[0-9]*\) \([0-9]*\)x\([0-9]*\)$/\1 \2 \3 \4/p' | head -1; }
mid() { local b i; for i in 1 2 3; do b=$(boxes "$1" "$2" | awk '$3 > 0 { print int($1 + $3 / 2), int($2 + $4 / 2) }'); [ -n "$b" ] && break; sleep 0.4; done; echo "$b"; }
click() { local b=$(mid "$1" "$2"); if [ -n "$b" ]; then hands click $b wait ${3:-900}; else echo "    $look: NO $1 '$2'"; return 1; fi; }
pic() { n=$((n + 1)); screencapture -C -x -R180,60,1140,800 "$REPO/out/$os-arc-$look-$(printf %02d $n)-$1.png"; echo "  $1: $(events "get name of window 1 of $US" | cut -c1-80)"; }
asks() { echo "  windows of others: $(events 'get name of every process whose (count of windows) > 0' | tr -d '\n' | cut -c1-200)"; }
/tmp/screen2 1600 1000 1 0 0 main & screen=$!; sleep 6; /tmp/screen2; rm -rf /tmp/m; mkdir -p /tmp/m; ditto -xk /tmp/${WHO:-trial}.zip /tmp/m; echo "=== $($A/Contents/MacOS/hemo --version), $os"
for look in ${LOOKS:-light}; do echo "--- $look"; n=0; events "tell appearance preferences to set dark mode to $([ $look = dark ] && echo true || echo false)" > /dev/null; rm -rf "$H" "$ARC"; python3 /tmp/look/arc.py "$ARC"; mkdir -p "$H/default"; echo '1100 760' > "$H/default/window"
  hands move 1500 940; open -a $A; sleep 6; events "set position of window 1 of $US to {200, 80}" > /dev/null; sleep 0.7; pic first; asks; limit 20 /tmp/things tree 40 | grep -i 'bring\|arc\|import' | cut -c1-160 | head -5
  b=$(limit 20 /tmp/things tree 40 | grep -i 'from Arc' | sed -n 's/.* at \(-*[0-9]*\),\(-*[0-9]*\) \([0-9]*\)x\([0-9]*\)$/\1 \2 \3 \4/p' | head -1 | awk '{ print int($1 + $3 / 2), int($2 + $4 / 2) }'); [ -n "$b" ] && hands click $b wait 1800 || { echo '    NO line for Arc: by Settings'; hands key 43 cmd wait 1500; }; hands move 1500 940 wait 300; pic brought; asks
  echo "  what is said: $(limit 20 /tmp/things tree 40 | grep -i 'From Arc:\|pinned stay' | cut -c1-240 | head -3)"; limit 20 /tmp/things tree 40 | grep 'AXRadioButton\|AXButton' | cut -c1-120 | head -40
  sleep 5; click AXRadioButton Harbour 1600 || click AXButton Harbour 1600; hands move 1500 940 wait 400; pic favourite; click AXButton 'Oslo in March' 900; click AXRadioButton 'Train times' 1500; pic folder
  hands key 124 ctrl alt wait 1500 move 1500 940 wait 300; pic next-space; hands key 124 ctrl alt wait 1500; pic third-space; hands key 123 ctrl alt wait 900 key 123 ctrl alt wait 1200; pic back-home
  hands key 12 cmd wait 1800; for i in $(seq 40); do pgrep -x hemo > /dev/null || break; sleep 0.1; done; open -a $A; sleep 5; hands move 1500 940 wait 300; pic after-quit
  events "click menu item \"Import Bookmarks…\" of menu 1 of menu bar item 3 of menu bar 1 of $US" > /dev/null; sleep 1.8; pic import-menu; click AXMenuItem 'From Arc' 1800; hands move 1500 940 wait 300; pic again; echo "  a second time: $(limit 20 /tmp/things tree 40 | grep -i 'have all of that\|From Arc:' | cut -c1-200 | head -2)"
  hands key 12 cmd wait 1500; pkill -x hemo; sleep 0.5; done
kill $web $screen; events 'tell appearance preferences to set dark mode to false' > /dev/null; ls ~/Library/Logs/DiagnosticReports 2> /dev/null | grep -i hemo; rm -rf /tmp/m "$H" "$ARC"; true
