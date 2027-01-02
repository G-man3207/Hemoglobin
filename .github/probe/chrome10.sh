#!/bin/bash
. .github/mac-tools.sh; set +u; swiftc -o /tmp/things .github/mac-things.swift 2>&1 | grep error; H="$HOME/Library/Application Support/hemo"; A=/tmp/m/Hemoglobin.app; C="$HOME/Library/Application Support/Google/Chrome"
on() { local x y w h; /tmp/things tree 60 > /tmp/tree.txt; read -r x y w h <<< "$(grep -F "$1" /tmp/tree.txt | ${3:-tail} -1 | sed 's/.* at \([0-9-]*\),\([0-9-]*\) \([0-9]*\)x\([0-9]*\)$/\1 \2 \3 \4/')"; [ -n "$h" ] && hands click $((x + w / 2)) $((y + h / 2)) wait ${2:-800} || { echo "    nothing is called $1"; false; }; }
kept() { echo "    bookmarks: $(grep -c http "$H/default/bookmarks" 2>/dev/null)"; cut -c1-110 "$H/default/bookmarks" 2>/dev/null | sed 's/^/      /' | head -${1:-30}; }
words() { /tmp/things tree 60 | sed 's/ at [0-9-]*,[0-9-]* [0-9]*x[0-9]*$//; s/^ *//' | sort -u > /tmp/words.new; comm -13 /tmp/words.old /tmp/words.new 2> /dev/null | cut -c1-300 | sed 's/^/      new: /' | head -${1:-25}; mv /tmp/words.new /tmp/words.old; }
for n in One Two Three Four Five; do echo "<title>Page $n</title><h1>$n" > site/$n.html; done
python3 - "$C" <<'PY'
import json, os, sys
n = [0]
def leaf(name, page): n[0] += 1; return {'type': 'url', 'id': str(n[0]), 'name': name, 'url': f'http://127.0.0.1:8765/{page}.html', 'date_added': '13380000000000000'}
def folder(name, *l): n[0] += 1; return {'type': 'folder', 'id': str(n[0]), 'name': name, 'children': list(l), 'date_added': '13380000000000000'}
def book(bar, other): return {'checksum': '', 'version': 1, 'roots': {'bookmark_bar': folder('Bookmarks bar', *bar), 'other': folder('Other bookmarks', *other), 'synced': folder('Mobile bookmarks')}}
for profile, b in (('Default', book([folder('Weekends', leaf('Tide pools', 'One'), leaf('Ferry times', 'Two')), leaf('Harbour', 'Three')], [leaf('Recipes & more', 'Four')])), ('Profile 1', book([leaf('Work mail', 'Five')], []))):
    os.makedirs(f'{sys.argv[1]}/{profile}', exist_ok=True); json.dump(b, open(f'{sys.argv[1]}/{profile}/Bookmarks', 'w'))
json.dump({'profile': {'info_cache': {'Default': {'name': 'Home'}, 'Profile 1': {'name': 'Work'}}}}, open(sys.argv[1] + '/Local State', 'w'))
PY
for w in ${WHO:-trial old}; do [ -f /tmp/$w.zip ] || continue; rm -rf /tmp/m "$H" ~/Library/Caches/hemo; mkdir /tmp/m; ditto -xk /tmp/$w.zip /tmp/m; echo "=== $w, $($A/Contents/MacOS/hemo --version), macOS $(sw_vers -productVersion)"; open $A; sleep 6; : > /tmp/words.old; words 0
  grep -i 'bring\|import' /tmp/words.old | cut -c1-160 | sed 's/^/    offered: /'; on 'from Chrome' 2500; shot "$w-chrome-brought"; words; kept
  echo '  once more, from Settings'; hands key 43 cmd wait 1500; on 'From another browser' 900 head; words 0; on 'Import bookmarks' 1200 || on 'Import' 1200; on 'From Chrome' 2500; shot "$w-chrome-again"; words; kept 0; hands key 53 wait 400 key 12 cmd wait 2000; pkill -x hemo; done
ls ~/Library/Logs/DiagnosticReports 2> /dev/null | grep -i hemo; rm -rf /tmp/m "$H" "$C"; true
