#!/usr/bin/env python3
"""Writes engine/font/bidi_tables.blood from the files of the Unicode Character Database.

    tools/bidi.py DIR > engine/font/bidi_tables.blood

DIR holds, from https://www.unicode.org/Public/VERSION/ucd (and its extracted folder):
DerivedBidiClass, DerivedJoiningType, BidiMirroring, BidiBrackets, VerticalOrientation and
UnicodeData, all .txt. `bidi.blood` and `down.blood` read the tables.
"""
import os, re, sys

DIR = sys.argv[1]
TOP = 0x110000
# In the order of `Way` in bidi.blood.
WAYS = 'L R AL EN ES ET AN CS NSM BN B S WS ON LRE RLE PDF LRO RLO LRI RLI FSI PDI'.split()
LONG = {'Left_To_Right': 'L', 'Right_To_Left': 'R', 'Arabic_Letter': 'AL', 'European_Terminator': 'ET', 'Boundary_Neutral': 'BN'}
# 1: joins the letter before it, 2: the one after it, 4: joining goes through it.
JOINS = {'U': 0, 'R': 1, 'L': 2, 'D': 3, 'C': 3, 'T': 4}

def lines(name):
    for line in open(os.path.join(DIR, name + '.txt'), encoding='utf-8'):
        f = [x.strip() for x in line.split('#')[0].split(';')]
        if len(f) > 1: yield f

def fill(values, first, last, value):
    values[first:last + 1] = [value] * (last + 1 - first)

way, joins = [0] * TOP, [0] * TOP
for line in open(os.path.join(DIR, 'DerivedBidiClass.txt'), encoding='utf-8'):
    # Characters that don't exist yet go the way of their neighbours.
    m = re.match(r'# @missing: (\w+)\.\.(\w+); (\w+)', line)
    if m: fill(way, int(m[1], 16), int(m[2], 16), WAYS.index(LONG[m[3]]))
for name, values, number in [('DerivedBidiClass', way, WAYS.index), ('DerivedJoiningType', joins, JOINS.get)]:
    for f in lines(name):
        a, _, b = f[0].partition('..')
        fill(values, int(a, 16), int(b or a, 16), number(f[1]))

def table(name, about, items, kind='u32'):
    print(f'\n/// {about}\npriv const {name}: [{kind}; {len(items)}] = [')
    row = '   '
    for x in items:
        if len(row) + len(x) > 128: print(row); row = '   '
        row += f' {x},'
    print(row + '\n]')

ranges, last = [], None
for c in range(TOP):
    if (way[c], joins[c]) != last:
        last = way[c], joins[c]
        ranges.append(f'0x{c << 8 | joins[c] << 5 | way[c]:X}')
pairs = {int(a, 16): int(b, 16) for a, b in lines('BidiMirroring')}
opening = [int(f[0], 16) for f in lines('BidiBrackets') if f[2] == 'o']
assert all(pairs[c] == int(f[1], 16) for f in lines('BidiBrackets') for c in [int(f[0], 16)])

stands = [False] * TOP
for f in lines('VerticalOrientation'):
    a, _, b = f[0].partition('..')
    fill(stands, int(a, 16), int(b or a, 16), f[1] != 'R')
forms = {}
for f in lines('UnicodeData'):
    kind, *parts = f[5].split() or ['']
    # Of ASCII characters only the wide ones stand upright by themselves.
    if kind == '<vertical>' and len(parts) == 1: forms.setdefault(int(parts[0], 16) + (0xFEE0 if len(parts[0].lstrip('0')) == 2 else 0), int(f[0], 16))

version = re.search(r'-([\d.]+)\.txt', open(os.path.join(DIR, 'DerivedBidiClass.txt'), encoding='utf-8').readline())[1]
print(f"/// Unicode {version}, made by tools/bidi.py: don't edit. `bidi.blood` and `down.blood` say how to read it.\nnamespace font")
table('WAYS', 'Characters from this one on, up to the next: `c << 8 | joins << 5 | way`.', ranges)
table('MIRRORED', 'Pairs that change places in text that runs from right to left: `a << 16 | b`.',
      [f'0x{a << 16 | b:X}' for a, b in sorted(pairs.items()) if a < b])
table('OPENING', 'Opening brackets. The closing ones are their other half in `MIRRORED`.', [f'0x{c:X}' for c in sorted(opening)])
table('STANDING', 'Where characters begin to stand upright in lines that run down, and where they stop to, by turns.',
      [f'0x{c:X}' for c in range(TOP) if stands[c] != (c > 0 and stands[c - 1])])
table('DOWN_FORMS', 'Signs, and how they look in such lines: `a << 16 | b`.', [f'0x{a << 16 | b:X}' for a, b in sorted(forms.items())])
