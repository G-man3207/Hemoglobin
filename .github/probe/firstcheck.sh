#!/bin/bash
. .github/mac-tools.sh; set +u; mkdir -p site; cp .github/probe/hears.html site/
[ -f /tmp/trial.zip ] || { make_app; ditto -ck --keepParent out/Hemoglobin.app /tmp/trial.zip; rm -rf out/Hemoglobin.app; }
H="$HOME/Library/Application Support/hemo"; U=http://127.0.0.1:8765; A=/tmp/m/Hemoglobin.app; rm -rf /tmp/m; mkdir /tmp/m; ditto -xk /tmp/trial.zip /tmp/m; $A/Contents/MacOS/hemo --version
name() { events "get name of window 1 of $US" | sed 's/ — Hemoglobin//' | cut -c1-160; }; quit() { hands key 12 cmd wait 1500; pkill -x hemo; sleep 0.5; }; chips() { pgrep -f -- '--films' | wc -l | tr -d ' '; }
for how in 'left alone' 'its tab closes' 'its tab closes' 'its tab closes'; do rm -rf "$H"; open -a $A $U/second.html; sleep 1.2; open -a $A $U/hears.html; F=
  for k in $(seq 900); do F=$(pgrep -f -- '--films' | head -1); [ -n "$F" ] && break; sleep 0.01; done; [ "$how" = 'left alone' ] || kill -STOP $F
  echo "--- $how: the check began (${F:+process $F})"; [ "$how" = 'left alone' ] || { hands key 18 cmd wait 500; echo "  in front: $(name)"; hands key 13 cmd wait 700; echo "  after closing that: $(name); the held process is $(kill -0 $F 2>/dev/null && echo 'STILL THERE, so it was another tab' || echo gone)"; }
  sleep 4; echo "  4 s later: $(name); $(chips) with a chip"; sleep 8; echo "  12 s later: $(name); $(chips) with a chip; kept for the next start: $(cat "$H"/*/chip 2>/dev/null | head -1)"; kill -9 $F 2>/dev/null; quit; done
rm -rf /tmp/m "$H"; ls ~/Library/Logs/DiagnosticReports 2>/dev/null | grep -i hemo; true
