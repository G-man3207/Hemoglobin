#!/bin/bash
. .github/mac-tools.sh; set +u
[ -f /tmp/trial.zip ] || [ ! -f hemo ] || { make_app; ditto -ck --keepParent out/Hemoglobin.app /tmp/trial.zip; rm -rf out/Hemoglobin.app; }; case " ${WHO:-old trial} " in *' old '*) curl -fsSL -o /tmp/old.zip https://github.com/G-man3207/Hemoglobin/releases/download/v${OLD:-0.7.0}/Hemoglobin-macos-arm64.zip;; esac
W=$US; ms() { perl -MTime::HiRes=time -e 'printf "%d", time * 1000'; }; windows() { events "count windows of $W" | tr -dc 0-9; }
comes() { local t0=$(ms) i; for i in $(seq 60); do [ "$(windows)" = 1 ] && break; sleep 0.1; done; local t=$(($(ms) - t0)); [ "$(windows)" = 1 ] && echo $t || echo "NEVER($t)"; }
shuts() { hands key 13 cmd wait 700; local i; for i in 1 2 3 4 5; do [ "$(windows)" = 0 ] && return; hands key 13 cmd wait 700; done; echo "    still $(windows) windows"; }
for which in ${WHO:-old trial}; do [ -f /tmp/$which.zip ] || continue; rm -rf "$HOME/Library/Application Support/hemo" /tmp/m; mkdir /tmp/m; ditto -xk /tmp/$which.zip /tmp/m; open /tmp/m/Hemoglobin.app; sleep 6; docks= links= said=0
  for i in $(seq ${N:-20}); do shuts; e=$(events 'tell process "Dock" to click UI element "Hemoglobin" of list 1' 2>&1 | grep -i error | cut -c1-100); t=$(comes); docks="$docks $t"; [[ $t = NEVER* ]] && { echo "    round $i, the Dock: $t, $e; in front: $(events 'get name of first process whose frontmost is true'); $(top -l 1 -stats pid,cpu,state,command | grep hemo | tr '\n' ';')"; shot "$which-dock-$i"; }
    shuts; open -a /tmp/m/Hemoglobin.app http://127.0.0.1:8765/second.html; t=$(comes); links="$links $t"; [[ $t = NEVER* ]] && { echo "    round $i, a link: $t"; shot "$which-link-$i"; }; done
  echo "  $which, ms until a window: the Dock:$docks"; echo "  $which, ms until a window: a link:$links"; shuts; hands key 12 cmd wait 2000; pkill -x hemo; sleep 1; done; rm -rf /tmp/m "$HOME/Library/Application Support/hemo"; true
