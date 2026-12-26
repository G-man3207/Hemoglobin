#!/usr/bin/env python3
"""Writes engine/font/thai_words.blood from the Thai words of ICU, which belong to the data of Unicode.

    tools/thai.py thaidict.txt > engine/font/thai_words.blood

The file is icu4c/source/data/brkitr/dictionaries/thaidict.txt in https://github.com/unicode-org/icu. `thai.blood` reads the table.
"""
import collections, re, sys

lines = [line.split('#')[0].strip() for line in open(sys.argv[1], encoding='utf-8-sig')]
words = sorted({w for w in lines if re.fullmatch('[\u0e01-\u0e4c]{2,20}', w)})
# From the first letter on in order: a space, `!` and so on. What would need an escape is in no word.
letter = lambda c: chr(ord(c) - 0xE01 + 32)
SHARED = ord('l')

rows = collections.OrderedDict()
for w in words: rows.setdefault(w[:2], []).append(w[2:])
print("/// Made by tools/thai.py from the words of ICU: don't edit.\nnamespace font\n")
print('/// The words of Thai: a line for all that begin with the same two letters, and then for each how many letters it shares with the')
print('/// one before after those two, from `l` on, and its other letters.')
print(f'priv const THAI_WORDS: [str; {len(rows)}] = [')
for start, rest in rows.items():
    row, last = '', ''
    for w in rest:
        k = 0
        while k < min(len(w), len(last)) and w[k] == last[k]: k += 1
        row += chr(SHARED + k) + ''.join(map(letter, w[k:]))
        last = w
    line = ''.join(map(letter, start)) + row
    assert not set(line) & set('"$\\') and max(map(ord, line)) < 127
    print(f'    "{line}",')
print(']')
