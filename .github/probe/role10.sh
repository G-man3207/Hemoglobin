#!/bin/bash
. .github/mac-tools.sh; set +u; P=$PWD/.github/probe; H="$HOME/Library/Application Support/hemo"; U=http://127.0.0.1:8765; clang -O1 -o /tmp/role10 $P/role10.c 2>&1 | grep -A3 error
says() { sudo taskinfo $1 2> /dev/null | grep -E 'QoS time|role|effective|eff |thruput|latency' | tr -s ' \t' ' ' | sed 's/^ //' | tr '\n' ';' | cut -c1-${2:-900}; }
for how in ${WAYS:-none set0 set1 set2 set3 set4 cat0 cat1 cat2 cat6 cat7 qos set0qos}; do A=/tmp/roles/Role$how.app; mkdir -p $A/Contents/MacOS; cp /tmp/role10 $A/Contents/MacOS/role; printf '<?xml version="1.0"?><plist version="1.0"><dict><key>CFBundleIdentifier</key><string>io.hemoglobin.role%s</string><key>CFBundleExecutable</key><string>role</string><key>CFBundlePackageType</key><string>APPL</string></dict></plist>' $how > $A/Contents/Info.plist; codesign --force --sign - $A 2> /dev/null
  echo $how > /tmp/role-how; rm -f /tmp/role-said; open $A; sleep 6.5; echo "  $how: $(cat /tmp/role-said)"; echo "      $(says $(pgrep -x role | head -1))"; pkill -x role; sleep 0.5; done
echo none > /tmp/role-how; /tmp/role10 & sleep 5.5; echo "  by a shell: $(says $!)"; kill %% 2> /dev/null
for w in ${WHO:-old trial}; do [ -f /tmp/$w.zip ] || continue; rm -rf /tmp/m "$H"; mkdir /tmp/m; ditto -xk /tmp/$w.zip /tmp/m; A=/tmp/m/Hemoglobin.app; echo "=== $w, $($A/Contents/MacOS/hemo --version), macOS $(sw_vers -productVersion)"
  for start in open path; do if [ $start = open ]; then open -a $A $U/; else ($A/Contents/MacOS/hemo $U/ > /dev/null 2>&1 < /dev/null &); fi; sleep 12; for i in 1 2 3; do open -a $A "$U/second.html?$i"; sleep 1; done; sleep 4
    for p in $(pgrep -x hemo); do echo "    by $start, $(ps -o command= -p $p | sed 's/.*hemo *//; s/^http.*//; s/^$/THE BROWSER/' | cut -c1-12): $(says $p 420)"; done; hands key 12 cmd wait 1500; pkill -x hemo; sleep 1; done; done
rm -rf /tmp/m /tmp/roles "$H"; true
