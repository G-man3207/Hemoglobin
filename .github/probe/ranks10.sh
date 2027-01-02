#!/bin/bash
. .github/mac-tools.sh; set +u; P=$PWD/.github/probe; H="$HOME/Library/Application Support/hemo"; U=http://127.0.0.1:8765; A=/tmp/m/Hemoglobin.app; clang -O1 -o /tmp/roles10 $P/roles10.c 2>&1 | grep -A3 error
main() { ps -axo pid=,command= | grep -E '(running/[0-9]+|MacOS)/hemo( |$)' | grep -v -- 'grep\|bash\|python\|roles10\|--cocoa\|--page' | awk '{ print $1 }'; }
classes() { sudo taskinfo $1 2> /dev/null | sed -n 's/.*QoS time (s): *//p' | awk '{ for (i = 1; i < NF; i += 2) { v = $(i + 1) * 1000; if (v >= 1) printf "%s %.0f ", $i, v } }'; }
tell() { local p; for p in $(main); do echo "    $1: role $(sudo /tmp/roles10 watch 0.05 | awk -v p=$p '$3 == p { print $NF }'), ms of work: $(classes $p)"; done; }
off() { events "set frontmost of $US to true" > /dev/null; hands key 12 cmd wait 1500; pkill -x hemo; sleep 1; rm -rf "$H"; }
for w in ${WHO:-old trial}; do [ -f /tmp/$w.zip ] || continue; rm -rf /tmp/m "$H"; mkdir /tmp/m; ditto -xk /tmp/$w.zip /tmp/m; echo "=== $w, $($A/Contents/MacOS/hemo --version), macOS $(sw_vers -productVersion)"
  sudo /tmp/roles10 watch 11 > /tmp/watch.txt & sleep 0.3; open -a $A $U/; sleep 11; grep -v -- '--page\|--films' /tmp/watch.txt; tell 'open'; for i in 1 2 3 4 5 6; do open -a $A "$U/second.html?$i"; sleep 0.8; done; sleep 2; tell '  and six links more'; events 'set frontmost of process "Finder" to true' > /dev/null; sleep 30; tell '  and 30 s behind the Finder'; open -a $A $U/second.html; sleep 3; tell '  and a link'; off
  osascript -e "tell application \"Finder\" to open POSIX file \"$A\"" > /dev/null 2>&1; sleep 10; tell 'a double click'; off
  open -g -a $A $U/; sleep 10; tell 'a link, without coming along (-g)'; off
  open -g -j -a $A; sleep 10; tell 'hidden, as at login (-g -j)'; open -a $A $U/; sleep 6; tell '  and brought to the front'; off
  ($A/Contents/MacOS/hemo $U/ > /dev/null 2>&1 < /dev/null &); sleep 10; tell 'by its path, from this shell'; off
  open -a $A $U/; sleep 24; kill -SEGV $(pgrep -f -- '--cocoa' | head -1); sleep 8; tell 'the process with the windows broke, and came again'; open -a $A $U/second.html; sleep 4; tell '  and a link'; off
  open -a $A $U/; sleep 7; events "set frontmost of $US to true" > /dev/null; hands key 45 cmd shift; sleep 8; tell 'with a private window beside it'; off; done
rm -rf /tmp/m "$H"; true
