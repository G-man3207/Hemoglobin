#!/bin/bash
. .github/mac-tools.sh; set +u; P=$PWD/.github/probe; REPO=$PWD; H="$HOME/Library/Application Support/hemo"; A=/tmp/m/Hemoglobin.app; U=http://127.0.0.1:8765; clang -O2 -fobjc-arc -framework Cocoa -framework ScreenCaptureKit -framework CoreMedia -framework CoreVideo -framework ImageIO -o /tmp/film9 $P/film9.m 2>&1 | grep -A3 error
clang -fobjc-arc -framework Cocoa -Wno-deprecated-declarations -o /tmp/start9 $P/start9.m 2>&1 | grep -A3 error
cat > site/first.html <<'PAGE'
<!doctype html><html lang=en><meta charset=utf-8><title>The first page</title><link rel=icon href="data:,"><style>body { margin: 20px; font: 17px/1.35 system-ui } p { margin: 3px 0 } b { font-weight: 600 }</style>
<h2 style="margin: 0 0 8px">The first page that somebody sees</h2>
<script>for (const f of ['system-ui', '-apple-system', 'serif', 'sans-serif', 'monospace', 'ui-monospace', 'ui-rounded', 'cursive', 'Helvetica Neue', 'Helvetica', 'Arial', 'Georgia', 'Times New Roman', 'Menlo', 'Verdana', 'Avenir Next', 'Futura', 'Inter, Roboto, Segoe UI, sans-serif', 'No Such Font'])
  document.write(`<p style="font-family: ${f.includes(',') || /^(system|-|serif|sans|mono|ui|curs)/.test(f) ? f : `'${f}'`}">${f.slice(0, 16)}: Hamburgefonstiv <b>quick brown</b> <i>fox</i> 日本語 한국어 Привет עברית ∑ 😀</p>`)</script>
PAGE
left() { pgrep -x hemo | wc -l | tr -d ' '; }
over() { hands key 12 cmd; for i in $(seq 40); do [ "$(left)" = 0 ] && break; sleep 0.1; done; pkill -9 -x hemo; sleep 1; }
unseen() { rm -rf ~/Library/Caches/hemo; [ "$1" = keep ] || rm -rf "$H"; sudo purge 2> /dev/null; sleep 1; }
film() { local name=$1; shift; (cd "$REPO"; MOST=${MOST:-90} /tmp/film9 0 26 1024 ${HIGH:-664} ${MS:-6000} "$w-$name" run "$@"); echo "    the window: $(place), $(events "get name of window 1 of $US" | sed 's/ — Hemoglobin//' | cut -c1-60)"; }
hands move 1000 420
for w in ${WHO:-trial old}; do [ -f /tmp/$w.zip ] || continue; rm -rf /tmp/m; mkdir /tmp/m; ditto -xk /tmp/$w.zip /tmp/m; events 'tell appearance preferences to set dark mode to false' > /dev/null; sleep 1; echo "=== $w, macOS $(sw_vers -productVersion)"
  for part in ${PARTS:-start link dark settings cleaned side again linkagain}; do echo "  $part"; case $part in
    start) unseen; film start "open $A";;
    link) unseen; film link "open -a $A $U/first.html";;
    dark) unseen; events 'tell appearance preferences to set dark mode to true' > /dev/null; sleep 1.5; film dark "open $A"; events 'tell appearance preferences to set dark mode to false' > /dev/null; sleep 1;;
    settings) unseen; film settings "/tmp/start9 30 open $A > /tmp/came; osascript -l JavaScript .github/mac-hands.js key 43 cmd wait 1500 key 53"; echo "    the window came: $(cut -c1-60 /tmp/came)";;
    cleaned|side) rm -rf "$H"; mkdir -p "$H/default"; printf '%s\n' '[Favourites]' "$U/second.html?8 Weather" '[Pinned]' "$U/second.html?9 Notes" '[Bookmarks]' "$U/second.html?7 A bookmark with a long name" > "$H/default/bookmarks"
      open -a $A "$U/first.html"; sleep 4; hands key 17 cmd wait 500 type "$U/second.html" key 36 wait 1500; [ $part = side ] && hands key 1 cmd shift wait 1200; over; unseen keep; film $part "open -a $A $U/first.html?2";;
    again) film again "open $A";;
    linkagain) film linkagain "open -a $A $U/first.html?3";; esac; over; done; done
ls ~/Library/Logs/DiagnosticReports 2> /dev/null | grep -i hemo; rm -rf /tmp/m "$H"; true
