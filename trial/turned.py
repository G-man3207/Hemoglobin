#!/usr/bin/env python3
"""turned.py NAME...: a table of bench/browsers.mjs from stdin with its columns in this order, whatever order the browsers ran in. All other lines stay."""
import re, sys
want, place = sys.argv[1:], None
for line in sys.stdin.read().split('\n'):
    if not line.startswith('|'): print(line); continue
    if set(line) <= set('|-: '): print('|---|' + '---:|' * len(want)); continue
    cells = [c.strip() for c in line.strip().strip('|').split('|')]
    if place is None: place = [next(i for i, c in enumerate(cells) if i and c.split(' (')[0] == w) for w in want]
    print('| ' + ' | '.join([cells[0], *(cells[i] for i in place)]) + ' |')
