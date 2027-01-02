#!/bin/bash
. .github/mac-tools.sh; set +u; cc -O1 -fobjc-arc -framework Cocoa -o /tmp/client .github/probe/client.m 2>&1 | grep -A3 error
for how in blind last reads; do echo "  $how"; /tmp/client $how > /tmp/said 2>&1 & sleep 2.5; hands key 31 wait 80 key 45 wait 80 key 14 wait 80 key 49 wait 50 key 49 wait 80 key 17 wait 600; echo "    it has: “$(events 'get name of window 1 of process "client"')”"; hands key 18 shift wait 80 key 49 wait 50 key 49 wait 500; echo "    and behind !: “$(events 'get name of window 1 of process "client"')”"; pkill -x client; sleep 0.5; cat /tmp/said; done
