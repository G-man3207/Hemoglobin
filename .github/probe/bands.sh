#!/bin/bash
P=.github/probe; sw_vers -productVersion; cc -O2 -fobjc-arc -framework Cocoa -framework QuartzCore -framework IOSurface -o /tmp/bands $P/bands.m 2>&1 | grep -A3 error; swiftc -o /tmp/costs $P/costs.swift 2>&1 | grep error; sleep 40
for round in 1 2 3 4 5 6; do for kind in '' ours; do for n in 1 4 -1; do /tmp/bands $n 8 $kind > /tmp/b.txt & sleep 2; echo "${kind:-plain} $n:$(sudo /tmp/costs 5)" | sed 's/;.*//' | tee -a /tmp/all.txt; [ $round = 1 ] && screencapture -x -t jpg "out/bands-$kind$n.jpg" 2>/dev/null; wait $!; sleep 0.5; done; done; done
python3 - <<'Y'
import re, statistics as st
d = {}
for l in open('/tmp/all.txt'):
    m = re.match(r'(\w+) (-?\d+):.*?(?:window server (\d+))?$', l.strip()); d.setdefault((m[1], m[2]), []).append(int(m[3] or 0))
for k, v in d.items(): print(f'  {k[0]:>5}, {k[1]:>2}: {st.median(v):.0f} ms a second in the middle of {sorted(v)}')
Y
true
