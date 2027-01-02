#!/bin/bash
. .github/mac-tools.sh; set +u; P=.github/probe; H="$HOME/Library/Application Support/hemo"; U=http://127.0.0.1:8765; A=/tmp/m/Hemoglobin.app
main() { pgrep -f -- '^hemo --cocoa' | head -1; }; left() { pgrep -x hemo | wc -l | tr -d ' '; }; ms() { perl -MTime::HiRes=time -e 'printf "%d", time * 1000'; }
start() { rm -rf "$H"; mkdir -p "$H/default"; echo on > "$H/default/reopens"; open -a $A "$U/second.html"; sleep 6; open -a $A "$U/index.html"; sleep 2; b=$(ps -o ppid= -p $(main) | tr -d ' '); }
answers() { local t=$1 r; for i in $(seq 40); do r=$(events "get position of window 1 of $US"); [[ $r == *[0-9],* ]] && break; [ "$(left)" = 0 ] && { r='nobody is there any more'; break; }; done; echo "the window answers after $(($(ms) - t)) ms ($r)"; }
gone() { local t=$(ms); for i in $(seq 100); do [ "$(left)" = 0 ] && break; sleep 0.1; done; echo "goes on: processes left: $(left) after $(($(ms) - t)) ms"; }
again() { open -a $A; sleep 6; echo "    the next start: $(events "count windows of $US") windows, $(title 'the front one'), pages: $(ps -axo command | grep -c '[h]emo --page')"; hands key 12 cmd; sleep 2.5; pkill -9 -x hemo; sleep 0.7; }
for which in ${WHO:-trial old}; do [ -f /tmp/$which.zip ] || continue; rm -rf /tmp/m; mkdir /tmp/m; ditto -xk /tmp/$which.zip /tmp/m; echo "=== $which: $($A/Contents/MacOS/hemo --version), macOS $(sw_vers -productVersion)"
  start; [ -n "$told" ] || { ps -axo pid,ppid,command | grep '[h]emo' | cut -c1-150 | sed 's/^/    /'; told=1; }; hands key 12 cmd; t=$(ms); answers $t | sed 's/^/  all is well, Command+Q: /'; pkill -9 -x hemo; sleep 0.7
  for i in 1 2 3; do start; kill -STOP $b; t=$(ms); hands key 12 cmd; echo "  it hangs, Command+Q, $i: $(answers $t)"; [ $i = 1 ] && shot "$which-hangs"; kill -CONT $b; echo "    $(gone)"; done; again
  start; kill -STOP $b; echo "  it hangs, macOS asks: $(osascript -l JavaScript $P/byeby.js "$(main)" rlgo 1 2>&1 | tail -1)"; kill -CONT $b; echo "    $(gone)"
  for wait in 0.5 1.2; do start; kill -STOP $b; (sleep $wait; kill -CONT $b) & echo "  slow for $wait s, macOS asks: $(osascript -l JavaScript $P/byeby.js "$(main)" rlgo 5 2>&1 | tail -1); processes left: $(left)"; pkill -9 -x hemo; sleep 0.7; done
  start; hands key 45 cmd shift wait 2500; p=$(ps -axo pid,ppid,command | awk -v m="$(main)" -v b="$b" '$3 ~ /hemo$/ && $1 != b && $1 != m && $0 !~ /--page|--cocoa|--desk/ { print $1 }' | head -1); echo "  a private window: its browser is ${p:-NOT FOUND}, of $(left) processes"
  [ -n "$p" ] && { kill -STOP $p; t=$(ms); hands key 12 cmd; echo "    that one hangs, Command+Q: $(answers $t), windows: $(events "count windows of $US" | cut -c1-30)"; kill -CONT $p; echo "    $(gone)"; }; pkill -9 -x hemo; sleep 1
done; ls ~/Library/Logs/DiagnosticReports 2> /dev/null | grep -i hemo; rm -rf /tmp/m "$H"; true
