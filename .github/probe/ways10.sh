#!/bin/bash
. .github/mac-tools.sh; set +u; P=$PWD/.github/probe; H="$HOME/Library/Application Support/hemo"; U=http://127.0.0.1:8765; A=/tmp/m/Hemoglobin.app; B=$A/Contents/MacOS/hemo
clang -fobjc-arc -framework Cocoa -Wno-deprecated-declarations -o /tmp/start9 $P/start9.m 2>&1 | grep -A3 error
echo '<!doctype html><title>Page</title><script>let keys = ""; addEventListener("keydown", e => { keys += e.key }); setInterval(() => { document.title = `Page${location.search} heard [${keys}]` }, 100)</script>' > site/keys.html
printf '#!/bin/bash\n("%s" "$@" > /tmp/path.txt 2>&1 < /dev/null &)\n' "$B" > /tmp/by-path; chmod +x /tmp/by-path
left() { pgrep -x hemo | wc -l | tr -d ' '; }
away() { hands key 12 cmd; for i in $(seq 60); do [ "$(left)" = 0 ] && break; sleep 0.1; done; [ "$(left)" = 0 ] || echo "      still there after Command+Q: $(left)"; pkill -9 -x hemo; sleep 1; }
look() { sleep 2.5; hands type abc wait 500; echo "    $1: ${2:-?} ms | $(events "get name of window 1 of $US" | sed 's/ — Hemoglobin//' | cut -c1-80) | windows: $(events "count windows of $US"), in front: $(events 'get name of first process whose frontmost is true'), $(left) processes"; }
for w in ${WHO:-trial old}; do [ -f /tmp/$w.zip ] || continue; rm -rf /tmp/m "$H"; mkdir -p /tmp/m; ditto -xk /tmp/$w.zip /tmp/m; echo "=== $w, macOS $(sw_vers -productVersion)"; open $A; sleep 8; away
  for i in $(seq ${TIMES:-3}); do
    r=$(/tmp/start9 20 open $A); look 'the Finder' "${r%% *}"; away
    r=$(/tmp/start9 20 open -a $A "$U/keys.html?link"); look 'the Finder, with a link' "${r%% *}"; away
    r=$(/tmp/start9 20 /tmp/by-path); look 'its path' "${r%% *}"; away
    r=$(/tmp/start9 20 /tmp/by-path "$U/keys.html?path"); look 'its path, with a link' "${r%% *}"; away; done
  echo '    with "Open my last tabs"'; mkdir -p "$H/default"; echo on > "$H/default/reopens"; open -a $A "$U/keys.html?one"; sleep 4; hands key 17 cmd wait 400 type "$U/keys.html?two" key 36 wait 1500; away
  for i in $(seq ${TIMES:-3}); do r=$(/tmp/start9 20 open $A); look 'the Finder' "${r%% *}"; away; r=$(/tmp/start9 20 open -a $A "$U/keys.html?more$i"); look 'the Finder, with a link' "${r%% *}"; away; done
  echo '    the process with the windows breaks'; open $A; sleep 24; c=$(pgrep -f -- '--cocoa' | head -1); kill -SEGV $c; r=$(/tmp/start9 20 true); look 'it came back' "${r%% *}"; shot "$w-back"; away; done
ls ~/Library/Logs/DiagnosticReports 2>/dev/null | grep -i hemo | head -5; rm -rf /tmp/m "$H"; true
