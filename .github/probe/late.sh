#!/bin/bash
. .github/mac-tools.sh
R=~/Library/Logs/DiagnosticReports; mkdir -p $R; rm -f $R/*hemo*; cp hemo /tmp/hemo-new; export HEMO_SESSION=late
some() { for i in $(seq 8); do /tmp/hemo-new new http://127.0.0.1:8765/second.html 2>&1 | head -2 | tr '\n' ' ' | cut -c1-120; echo; done | sort | uniq -c; /tmp/hemo-new quit > /dev/null 2>&1; sleep 4; echo "$1: $(ls $R | grep -c hemo) crashes"; }
some 'as it is'; touch /tmp/hemo-late; some 'the thread comes after the lock'; rm /tmp/hemo-late
for f in $(ls $R/*hemo* 2>/dev/null | head -1); do python3 -c '
import json, sys
b = json.loads(open(sys.argv[1]).read().split("\n", 1)[1]); im = b["usedImages"]
print(b["exception"], [(im[f["imageIndex"]].get("name"), f.get("symbol")) for f in b["threads"][b["faultingThread"]]["frames"]][:12])' $f; done; rm -f $R/*hemo*
true
