#!/usr/bin/env python3
"""Prints the letters, digits and marks that stay coded in an address, for STAYS in ui/interface.blood: whoever takes one of them for a sign that parts an address reads another address.

    tools/lookalikes.py DIR

DIR holds, from https://www.unicode.org/Public/VERSION/ucd (and its extracted folder) and https://www.unicode.org/Public/VERSION/security:
DerivedGeneralCategory, DerivedBidiClass, DerivedCoreProperties, confusables and IdentifierStatus, all .txt.
"""
import os, sys

def table(name):
    for line in open(os.path.join(sys.argv[1], name + '.txt'), encoding='utf-8-sig'):
        f = [x.strip() for x in line.split('#')[0].split(';')]
        if not f[0] or ' ' in f[0]: continue
        a, _, b = f[0].partition('..')
        for c in range(int(a, 16), int(b or a, 16) + 1): yield c, f[1]

like = {c: ''.join(chr(int(x, 16)) for x in to.split()) for c, to in table('confusables')}
def looks(c): return ''.join(like.get(ord(x), x) for x in like.get(c, chr(c)))
parts = {looks(ord(s)) for s in ':/?#@&=.%'}
# What people write with every day stays readable, such as the no of Katakana.
apart = {c for c, x in table('IdentifierStatus') if x == 'Allowed'} | {c for c, x in table('DerivedCoreProperties') if x == 'Default_Ignorable_Code_Point'} | {c for c, x in table('DerivedBidiClass') if x in ('R', 'AL', 'AN')}
found = sorted(c for c, x in table('DerivedGeneralCategory') if c > 127 and x[0] in 'LNM' and c not in apart and looks(c) and (looks(c) in parts or all(x in parts for x in looks(c))))
for c in found: print(f'{c:05X} {chr(c)} looks like {looks(c)}')
print(''.join(f'\\u{c:04X}' if c < 0x10000 else f'\\u{{{c:X}}}' for c in found))
