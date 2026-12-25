#!/usr/bin/env python3
"""Writes engine/layout/line_tables.blood from the files of the Unicode Character Database.

    tools/lines.py DIR > engine/layout/line_tables.blood

DIR holds, from https://www.unicode.org/Public/VERSION/ucd (and its extracted folder):
LineBreak, EastAsianWidth and DerivedGeneralCategory, all .txt. `text.blood` reads the table.
"""
import os, re, sys

DIR = sys.argv[1]
TOP = 0x110000
# In the order of `LineClass` in text.blood, with the classes of UAX #14 that behave like it there. What isn't here is a letter.
CLASSES = ['', 'ID EB EM RI H2 H3 JL JV JT CB', 'CJ', 'OP BB', 'GL WJ ZWJ ZW QU', '', '', 'CL NS EX BA HY HH IN SY', 'CP IS', 'PR', 'PO', 'B2']
OPEN_QUOTE, CLOSE_QUOTE = 5, 6
NUMBER = {name: i for i, names in enumerate(CLASSES) for name in names.split()}

def read(name, value, start):
    out = [start] * TOP
    text = open(os.path.join(DIR, name + '.txt'), encoding='utf-8').read()
    # What isn't listed comes first, so that the lines about single characters count more.
    found = re.findall(r'^# @missing: (\w+)\.\.(\w+); (\w+)', text, re.M) + [(a, b or a, v) for a, b, v in re.findall(r'^(\w+)(?:\.\.(\w+))?\s*;\s*(\w+)', text, re.M)]
    for a, b, v in found: out[int(a, 16):int(b, 16) + 1] = [value(v)] * (int(b, 16) + 1 - int(a, 16))
    return out, re.search(r'-([\d.]+)\.txt', text)[1]

LONG = {'Unknown': 'XX', 'Ideographic': 'ID', 'Prefix_Numeric': 'PR'}
breaks, version = read('LineBreak', lambda v: LONG.get(v, v), 'XX')
wide, _ = read('EastAsianWidth', lambda v: v in ('F', 'W', 'H', 'Wide'), False)
kinds, _ = read('DerivedGeneralCategory', lambda v: v, 'Cn')

def entry(c):
    k = NUMBER.get(breaks[c], 0)
    if breaks[c] == 'QU': k = {'Pi': OPEN_QUOTE, 'Pf': CLOSE_QUOTE}.get(kinds[c], k)
    return k | wide[c] << 4 | (kinds[c] in ('Ps', 'Pe', 'Pi', 'Pf', 'Po')) << 5

ranges, last = [], None
for c in range(TOP):
    if entry(c) != last:
        last = entry(c)
        ranges.append(f'0x{c << 8 | last:X}')
print(f"/// Unicode {version}, made by tools/lines.py: don't edit.\nnamespace layout\n")
print('/// Characters from this one on, up to the next: `c << 8 | PUNCTUATION | EASTERN | LineClass`.')
print(f'priv const LINE_CLASSES: [u32; {len(ranges)}] = [')
row = '   '
for x in ranges:
    if len(row) + len(x) > 128: print(row); row = '   '
    row += f' {x},'
print(row + '\n]')
