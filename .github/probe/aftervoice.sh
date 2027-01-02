#!/bin/bash
. .github/mac-tools.sh; set +u; P=.github/probe; swiftc -o /tmp/axsays $P/axsays.swift 2>&1 | grep error; swiftc -o /tmp/things .github/mac-things.swift 2>&1 | grep error; A=~/Applications/Hemoglobin.app; H="$HOME/Library/Application Support/hemo"; Z=/tmp/${WHO:-old}.zip; mkdir -p ~/Applications
desk() { pgrep -f -- '^hemo --cocoa' | head -1; }
ax() { echo "  $1:"; /tmp/axsays $(desk) | tail -n +2; }
begin() { pkill -x hemo; sleep 1; rm -rf "$A" "$A.new" "$A.old" "$H" ~/Library/Caches/hemo; ditto -xk $Z ~/Applications; $A/Contents/MacOS/hemo --version; open $A; sleep 6; hands key 37 cmd wait 300 type http://127.0.0.1:8765/second.html key 36 wait 1500; }
log_of() { log show --last ${1:-20s} --style compact --predicate '(eventMessage CONTAINS[c] "hemo" OR processImagePath CONTAINS "Hemoglobin") AND (eventMessage CONTAINS[c] "deny" OR eventMessage CONTAINS[c] "sandbox" OR eventMessage CONTAINS[c] "accessib" OR eventMessage CONTAINS[c] "signature" OR eventMessage CONTAINS[c] "invalid" OR subsystem CONTAINS[c] "accessibility" OR subsystem CONTAINS[c] "TCC" OR subsystem CONTAINS[c] "security")' 2>/dev/null | cut -c1-330 | sort | uniq -c | sort -rn | head -${2:-25}; }
for way in ${WAYS:-nothing replaced moved resigned}; do echo "--- $way"; begin; ax 'before'
  case $way in
    nothing) sleep 2;;
    replaced) mkdir "$A.new"; ditto -xk $Z "$A.new"; mv $A "$A.new/old"; mv "$A.new/Hemoglobin.app" $A; ax 'replaced, the old one still there'; rm -rf "$A.new";;
    kept) K=$(ls -d ~/Library/Caches/hemo/running/* | head -1); echo "  our folder: ${K#$HOME/} has $(ls $K | tr '\n' ' ')"; mkdir "$A.new"; ditto -xk $Z "$A.new"; mv $A "$A.new/old"; mv "$A.new/Hemoglobin.app" $A; mv "$A.new/old" "$K/old"; rm -rf "$A.new"; ls $K | tr '\n' ' ';;
    linked) mkdir "$A.new"; ditto -xk $Z "$A.new"; mv $A "$A.new/old"; mv "$A.new/Hemoglobin.app" $A; K=$(ls -d ~/Library/Caches/hemo/running/* | head -1); mv "$A.new/old/Contents/MacOS/hemo" "$K/old"; rm -rf "$A.new";;
    moved) mv $A "$A.old"; ax 'moved away, nothing in its place'; mv "$A.old" $A;;
    resigned) mkdir "$A.new"; ditto -xk $Z "$A.new"; codesign --force --sign - --options runtime "$A.new/Hemoglobin.app" 2>/dev/null; mv $A "$A.new/old"; mv "$A.new/Hemoglobin.app" $A; rm -rf "$A.new";; esac
  sleep 1; ax 'after it'; sleep 5; ax 'some seconds later'; echo "  the desk is $(ps -o pid=,comm= -p $(desk)), its text: $(lsof -p $(desk) 2>/dev/null | awk '$4 == "txt"' | grep -i hemo | awk '{ print $9 }' | tr '\n' ' ')"; [ $way = nothing ] || log_of 25s; done
if [ -z "$NOREAL" ]; then echo '--- by its own Update'; pkill -x hemo; sleep 1; rm -rf "$A" "$H" ~/Library/Caches/hemo /tmp/older; mkdir /tmp/older; ditto -xk $Z /tmp/older
python3 - <<'PY'
import os, subprocess
f = '/tmp/older/Hemoglobin.app/Contents/MacOS/hemo'; b = open(f, 'rb').read(); v = subprocess.run([f, '--version'], capture_output=True, text=True).stdout.split()[-1].encode(); open(f, 'wb').write(b.replace(v, b'0.4.0'))
subprocess.run('codesign -d --entitlements /tmp/rights.plist --xml /tmp/older/Hemoglobin.app; codesign --force --sign - --options runtime --entitlements /tmp/rights.plist /tmp/older/Hemoglobin.app', shell=True, capture_output=True)
PY
  ditto /tmp/older/Hemoglobin.app $A; $A/Contents/MacOS/hemo --version; open $A; sleep 6; hands key 37 cmd wait 300 type http://127.0.0.1:8765/second.html key 36 wait 1500; ax 'before'; events "click menu item \"About Hemoglobin\" of menu 1 of menu bar item \"Hemoglobin\" of menu bar 1 of $US" > /dev/null; sleep 3
  middle() { /tmp/things all AXButton "$1" | sed -n 's/.* at \([0-9]*\),\([0-9]*\) \([0-9]*\)x\([0-9]*\)$/\1 \2 \3 \4/p' | head -1 | awk '{ print int($1 + $3 / 2), int($2 + $4 / 2) }'; }
  for i in $(seq 15); do m=$(middle 'Update to'); [ -n "$m" ] && break; sleep 2; done; echo "  Update is at $m"; [ -n "$m" ] && { hands click $m wait 1500; for i in $(seq 60); do [ "$($A/Contents/MacOS/hemo --version 2>/dev/null)" != 'hemo 0.4.0' ] && break; sleep 0.5; done; $A/Contents/MacOS/hemo --version; sleep 2; ax 'after its own update'; shot 'after-update'; log_of 25s 30; sleep 20; ax '20 s later'; echo "  kept: $(du -sh ~/Library/Caches/hemo/running/* 2>/dev/null | sed "s#$HOME/##" | tr '\n' ' '), beside the app: $(ls ~/Applications | tr '\n' ' ')"; r=$(middle Restart); echo "  Restart is at [$r]"; [ -n "$r" ] && { hands click $r wait 8000; $A/Contents/MacOS/hemo --version; ax 'after the restart'; echo "  kept: $(ls -d ~/Library/Caches/hemo/running/*/* 2>/dev/null | sed "s#$HOME/##" | tr '\n' ' ')"; }; }; fi
pkill -x hemo; sleep 1; ls ~/Library/Logs/DiagnosticReports 2>/dev/null | grep -i hemo; rm -rf "$A" "$H" ~/Library/Caches/hemo /tmp/older; true
