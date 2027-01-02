#!/bin/bash
. .github/mac-tools.sh
R=~/Library/Logs/DiagnosticReports; mkdir -p $R out; rm -f $R/*hemo*
xcrun dyld_info -disassemble /usr/lib/system/libdyld.dylib 2>/dev/null | grep -A60 'instantiateVariable' | head -90 > out/tlv.txt; head -3 out/tlv.txt
many() { # NAME PROGRAM
  local t=$(date +%s); rm -f $R/*hemo*
  for k in 1 2 3 4 5 6; do (export HEMO_SESSION=s$k-$1; for i in $(seq ${TIMES:-120}); do $2 new http://127.0.0.1:8765/second.html > /dev/null 2>> out/starts-$1.txt; [ $((i % 6)) = 0 ] && $2 quit > /dev/null 2>&1; done; $2 quit > /dev/null 2>&1) & done; for j in $(jobs -p); do [ $j = $server ] || wait $j; done
  sleep 3; echo "$1: $((6 * ${TIMES:-120})) tabs in $(($(date +%s) - t)) s, $(ls $R 2>/dev/null | grep -c hemo) crashes; what it said: $(sort out/starts-$1.txt | uniq -c | head -5 | tr '\n' '|')"; mkdir -p out/crashes-$1; cp $R/*hemo* out/crashes-$1/ 2>/dev/null
}
cp hemo /tmp/hemo-new; many new /tmp/hemo-new
curl -fsSL -o /tmp/old.zip https://github.com/G-man3207/Hemoglobin/releases/download/v0.4.0/Hemoglobin-macos-arm64.zip && rm -rf /tmp/o && ditto -xk /tmp/old.zip /tmp/o && many old /tmp/o/Hemoglobin.app/Contents/MacOS/hemo
sysctl -n hw.ncpu
true
