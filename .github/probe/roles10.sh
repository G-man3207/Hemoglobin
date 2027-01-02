#!/bin/bash
. .github/mac-tools.sh; set +u; P=$PWD/.github/probe; H="$HOME/Library/Application Support/hemo"; U=http://127.0.0.1:8765; A=/tmp/m/Hemoglobin.app; clang -O1 -o /tmp/roles10 $P/roles10.c 2>&1 | grep -A3 error
says() { sudo taskinfo $1 2> /dev/null | grep -E 'QoS time|req role|eff role|qos ceiling|qos clamp|eff latency' | tr -s ' \t' ' ' | sed 's/^ //' | tr '\n' ';' | cut -c1-600; }
browser() { ps -axo pid=,command= | grep '[h]emo' | grep -v -- ' --\|grep\|bash\|python\|roles10' | awk '{ print $1 }' | head -1; }
for w in ${WHO:-old}; do [ -f /tmp/$w.zip ] || continue; rm -rf /tmp/m "$H"; mkdir /tmp/m; ditto -xk /tmp/$w.zip /tmp/m; echo "=== $w, $($A/Contents/MacOS/hemo --version), macOS $(sw_vers -productVersion)"
if [[ " ${PARTS:-terminal open} " == *" terminal "* ]]; then
  echo '    started by the Terminal'; printf '#!/bin/bash\nexec %s/Contents/MacOS/hemo %s/\n' "$A" "$U" > /tmp/start.command; chmod +x /tmp/start.command; xattr -c /tmp/start.command; open -a Terminal /tmp/start.command; sleep 16; shot "$w-terminal"; for p in $(pgrep -x hemo); do echo "      $(ps -o command= -p $p | sed 's/.*hemo *//; s/^http.*//; s/^$/THE BROWSER/' | cut -c1-12): $(says $p)"; done; events "set frontmost of $US to true" > /dev/null; hands key 12 cmd wait 1500; pkill -x hemo; pkill -x Terminal; sleep 1; rm -rf "$H"; fi
  [[ " ${PARTS:-terminal open} " == *" open "* ]] || continue
  echo '    from open on, 20 s; Finder in front after 12 s'; sudo /tmp/roles10 watch 20 > /tmp/watch.txt & sleep 0.3; open -a $A $U/; sleep 12; events 'set frontmost of process "Finder" to true' > /dev/null; sleep 9; cat /tmp/watch.txt
  B=$(browser); echo "    the browser is $B: $(says $B)"; echo "    we give it ${ROLE:-2}: $(/tmp/roles10 set $B ${ROLE:-2}) (by the user itself, not root)"; sleep 1; echo "      $(says $B)"
  sudo /tmp/roles10 watch 75 > /tmp/watch.txt & sleep 1; say() { sleep ${2:-4}; echo "      after $1: $(tail -n +1 /tmp/watch.txt | wc -l | tr -d ' ') changes so far, the browser has $(/tmp/roles10 set 0 0 > /dev/null 2>&1; sudo taskinfo $B 2> /dev/null | sed -nE 's/.*eff role: *//p')"; }
  events "set frontmost of $US to true" > /dev/null; say 'our window in front'; events 'set frontmost of process "Finder" to true' > /dev/null; say 'Finder in front'; events "set frontmost of $US to true" > /dev/null; sleep 1; hands key 4 cmd; say 'hidden'; open -a $A; say 'shown again'; hands key 46 ctrl; say 'Control+M, minimized'; open -a $A $U/second.html; say 'a link of another program'
  hands key 3 cmd ctrl; say 'the whole screen' 6; hands key 3 cmd ctrl; say 'and back' 6; hands key 45 cmd; say 'a second window'; hands key 13 cmd shift; say 'and closed'; sleep 12; wait %% 2> /dev/null; cat /tmp/watch.txt; echo "    at the end: $(says $B)"; hands key 12 cmd wait 1500; pkill -x hemo; sleep 1; rm -rf "$H"
 done
rm -rf /tmp/m "$H"; true
