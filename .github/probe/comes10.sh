#!/bin/bash
. .github/mac-tools.sh; set +u; swiftc -o /tmp/things .github/mac-things.swift 2>&1 | grep error; H="$HOME/Library/Application Support/hemo"; profile="$H/default"; A=/tmp/m/Hemoglobin.app; F=~/Library/Safari/Bookmarks.plist
on() { local x y w h; /tmp/things tree 60 > /tmp/tree.txt; read -r x y w h <<< "$(grep -F "$1" /tmp/tree.txt | ${3:-tail} -1 | sed 's/.* at \([0-9-]*\),\([0-9-]*\) \([0-9]*\)x\([0-9]*\)$/\1 \2 \3 \4/')"; [ -n "$h" ] && hands click $((x + w / 2)) $((y + h / 2)) wait ${2:-800} || { echo "    nothing is called $1"; false; }; }
kept() { echo "    bookmarks: $(grep -c http "$profile/bookmarks" 2>/dev/null)"; cut -c1-110 "$profile/bookmarks" 2>/dev/null | sed 's/^/      /' | head -${1:-30}; }
words() { /tmp/things tree 60 | sed 's/ at [0-9-]*,[0-9-]* [0-9]*x[0-9]*$//; s/^ *//' | sort -u > /tmp/words.new; comm -13 /tmp/words.old /tmp/words.new 2> /dev/null | cut -c1-260 | sed 's/^/      new: /' | head -${1:-25}; mv /tmp/words.new /tmp/words.old; }
for n in One Two Three Four; do echo "<title>Page $n & \"quoted\"</title><h1>$n" > site/$n.html; done
open -a Safari; sleep 6; hands key 53 wait 300; osascript -e 'quit app "Safari"'; sleep 3
python3 - "$F" <<'PY'
import plistlib, sys, uuid
at = sys.argv[1]
try: d = plistlib.load(open(at, 'rb'))
except Exception as e: print('    Safari has no file yet:', e); d = {'WebBookmarkType': 'WebBookmarkTypeList', 'WebBookmarkFileVersion': 1, 'Title': '', 'Children': []}
new = lambda: str(uuid.uuid4()).upper()
leaf = lambda name, page: {'WebBookmarkType': 'WebBookmarkTypeLeaf', 'WebBookmarkUUID': new(), 'URLString': f'http://127.0.0.1:8765/{page}.html', 'URIDictionary': {'title': name}}
folder = lambda name, *l: {'WebBookmarkType': 'WebBookmarkTypeList', 'WebBookmarkUUID': new(), 'Title': name, 'Children': list(l)}
d['Children'] = [c for c in d['Children'] if c.get('Title') not in ('BookmarksBar', 'BookmarksMenu')] + [folder('BookmarksBar', folder('Weekends', leaf('Tide pools', 'One'), leaf('Ferry times', 'Two')), leaf('Harbour', 'Three')), folder('BookmarksMenu', leaf('Recipes & more', 'Four'))]
plistlib.dump(d, open(at, 'wb'), fmt=plistlib.FMT_BINARY)
PY
echo "    in Safari's file: $(plutil -p $F | grep -c URLString)"
for w in ${WHO:-trial old}; do [ -f /tmp/$w.zip ] || continue; rm -rf /tmp/m "$H" ~/Library/Caches/hemo; mkdir /tmp/m; ditto -xk /tmp/$w.zip /tmp/m; echo "=== $w, $($A/Contents/MacOS/hemo --version), macOS $(sw_vers -productVersion)"; chmod 000 $F; open $A; sleep 6; : > /tmp/words.old; words 0
  echo '  the offer of the empty tab, and the door is shut'; on 'from Safari' 2500; shot "$w-panel"; echo "    the panel: $(events "get name of every button of sheet 1 of window 1 of $US" | cut -c1-120)"; chmod 644 $F; hands key 36 wait 1200; shot "$w-brought-1"; words; sleep 2; shot "$w-brought-2"; words; kept
  echo '  once more, from Settings'; hands key 43 cmd wait 1500; on 'From another browser' 900 head; words 0; on 'Import bookmarks' 1200 || on 'Import' 1200; shot "$w-menu"; on 'From Safari' 2500; shot "$w-again"; words; kept 0
  echo '  somebody changes their mind'; chmod 000 $F; on 'Import bookmarks' 1200 || on 'Import' 1200; on 'From Safari' 2500; hands key 53 wait 1500; shot "$w-cancelled"; words; echo "    panels: $(events "count of sheets of window 1 of $US")"; chmod 644 $F; hands key 53 wait 400 key 12 cmd wait 2000; pkill -x hemo; done
ls ~/Library/Logs/DiagnosticReports 2> /dev/null | grep -i hemo; rm -rf /tmp/m "$H"; true
