#!/usr/bin/env python3
"""Writes engine/font/han_words.blood from the words of jieba and the simple forms of characters in Unicode.

    tools/han.py dict.txt Unihan_Variants.txt > engine/font/han_words.blood

dict.txt is in jieba of https://github.com/fxsjy/jieba (commit dafc73425e), and its licence in HYPHENS-LICENSE.txt. Its author counted the words in
newspapers and novels: https://github.com/fxsjy/jieba/issues/7. Unihan_Variants.txt is in https://www.unicode.org/Public/18.0.0/ucd/Unihan.zip.
`han.blood` reads the table.
"""
import collections, re, sys

ROOM = 100_000 # bytes: with all 337,000 words fewer places are where Chrome has them (88 instead of 91 %)
often = {}
for line in open(sys.argv[1], encoding='utf-8'):
    word, count = line.split(' ')[:2]
    if re.fullmatch('[\u3400-\u4dbf\u4e00-\u9fff]{2,4}', word): often[word] = int(count)
# Three bytes for each character after the first. Weighing that twice has done best.
rows, room = collections.defaultdict(lambda: [[], [], []]), 0
for word in sorted(often, key=lambda w: (-often[w] / (len(w) - 1) ** 2, w)):
    row = rows[word[0]]
    room += 3 * (len(word) - 1) + (0 if any(row) else 4) + (0 if row[len(word) - 2] else 1)
    if room > ROOM: break
    row[len(word) - 2].append(word[1:])
used = {c for first, row in rows.items() for c in first + ''.join(sum(row, []))}
rows = {first: ' '.join(''.join(sorted(rest)) for rest in row).rstrip() for first, row in rows.items() if any(row)}
for line in open(sys.argv[2], encoding='utf-8'):
    if not re.match(r'U\+[0-9A-F]+\tkSimplifiedVariant', line): continue
    c, *simple = [chr(int(x, 16)) for x in re.findall(r'U\+([0-9A-F]+)', line)]
    simple = [x for x in simple if x != c]
    if simple and simple[0] in used and c not in used and '\u3400' <= c <= '\u9fff': rows[c] = '=' + simple[0]
print("/// Made by tools/han.py from the words of jieba, which have a licence of their own (HYPHENS-LICENSE.txt), and Unicode: don't edit.\nnamespace font\n")
print('/// Words of Chinese: a line for all that begin with the same character, with the others of those of two characters, after a space of three')
print('/// and after another of four. After `=` is the simple form of a character.')
print('priv const HAN_WORDS: str = """')
for first in sorted(rows): print(f'    {first}{rows[first]}')
print('    """')
