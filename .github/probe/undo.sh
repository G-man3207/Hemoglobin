#!/bin/bash
. .github/mac-tools.sh; set +u
cp .github/probe/undo.html site/; rm -f /tmp/undo.txt; python3 -c '
import http.server, urllib.parse
class H(http.server.BaseHTTPRequestHandler):
    def do_GET(self): open("/tmp/undo.txt", "a").write(urllib.parse.unquote(self.path[2:]) + "\n"); self.send_response(204); self.end_headers()
    def log_message(self, *a): pass
http.server.HTTPServer(("127.0.0.1", 8766), H).serve_forever()' & log=$!
Z="key 6 cmd wait 70"; B="$Z $Z $Z $Z $Z $Z $Z $Z"; Y="key 6 cmd shift wait 70"; F="$Y $Y $Y $Y $Y $Y $Y $Y"
one() { local what=$1; shift; hands key 15 cmd wait 1100 click $MX $MY wait 250 "$@" wait 250 $B $F key 96 wait 300 > /dev/null; sleep 0.3; echo "$WHO | $KIND | $what | $(tail -1 /tmp/undo.txt)" >> out/undo-all.txt; : > /tmp/undo.txt; }
run() {
  one 'three words' type 'one two three'
  one 'a pause of three seconds' type 'one ' wait 3000 type 'two'
  one 'two lines' type 'one' key 36 type 'two'
  one 'a letter mended' type 'onee' key 51 type ' two'
  one 'after an arrow' type 'one two' key 123 key 123 key 123 type 'x'
  one 'Backspace three times, then letters' type 'one two' key 51 key 51 key 51 type 'six'
  one 'Option+Backspace twice' type 'one two three' wait 200 key 51 alt wait 100 key 51 alt
  one 'Command+Backspace' type 'one two' wait 200 key 51 cmd
  one 'Control+D, then Control+H' type 'abcdef' key 123 key 123 key 123 wait 100 key 2 ctrl wait 60 key 4 ctrl
  one 'Control+K, then Control+Y' type 'one two' key 123 key 123 key 123 wait 100 key 40 ctrl wait 60 key 16 ctrl
  one 'copied and pasted twice' type 'one ' key 0 cmd wait 60 key 8 cmd wait 100 key 124 wait 60 key 9 cmd wait 150 key 9 cmd
  one 'typed over what is selected' type 'one two' key 0 cmd wait 60 type 'xy'
  one 'cut' type 'one two' key 123 alt shift wait 60 key 7 cmd wait 100 type 'z'
}
begin() { WHO=$1 W=$2; events "set position of window 1 of $W to {25, 40}" > /dev/null; events "set size of window 1 of $W to {900, 620}" > /dev/null; sleep 1; MX=425 MY=400; }
for KIND in area edit; do U="http://127.0.0.1:8765/undo.html?$KIND"
  if [ -f hemo ]; then make_app; rm -rf "$HOME/Library/Application Support/hemo"; open -a $PWD/out/Hemoglobin.app "$U"; sleep 5; begin ours "$US"; run; shot "ours-$KIND"; hands key 12 cmd wait 2000; rm -rf out/Hemoglobin.app; fi
  open -na 'Google Chrome' --args --user-data-dir=/tmp/chrome-undo --no-first-run --no-default-browser-check --disable-search-engine-choice-screen "$U"; sleep 8; begin Chrome '(first process whose name is "Google Chrome" and background only is false)'; run; shot "chrome-$KIND"; hands key 12 cmd wait 2500; pkill -f 'Google Chrome'
  open -a Safari "$U"; sleep 8; begin Safari '(first process whose name is "Safari")'; run; shot "safari-$KIND"; osascript -e 'tell application "Safari" to quit' 2>&1; sleep 2
done; kill $log
python3 - <<'P'
import json
rows = {}
for l in open('out/undo-all.txt'):
    who, kind, what, said = [x.strip() for x in l.split(' | ', 3)]
    try: typed, all_ = json.loads(said)
    except Exception: rows.setdefault((kind, what), {})[who] = 'nothing came'; continue
    rows.setdefault((kind, what), {})[who] = f"“{typed}” " + ' '.join(('⟲' if x[0] == '-' else '⟳') + f"“{x[1:]}”" for x in all_)
for (kind, what), by in rows.items():
    same = by.get('ours') == by.get('Safari') if 'ours' in by else None
    print(f"{'  same ' if same else 'OTHER '} {kind}, {what}"); [print(f'      {w:7s}{by[w]}') for w in by] if not same else None
P
true
