#!/usr/bin/env python3
"""Writes engine/font/han_words.blood from the words of jieba, words counted in Japanese texts, and the simple forms of characters in Unicode.

    tools/han.py count < TEXT > japanese.txt
    tools/han.py dict.txt Unihan_Variants.txt japanese.txt > engine/font/han_words.blood

dict.txt is in jieba of https://github.com/fxsjy/jieba (commit dafc73425e), and its licence in HYPHENS-LICENSE.txt. Its author counted the words in
newspapers and novels: https://github.com/fxsjy/jieba/issues/7. Unihan_Variants.txt is in https://www.unicode.org/Public/18.0.0/ucd/Unihan.zip.
TEXT was the first 250 MB of https://dumps.wikimedia.org/jawiki/latest/jawiki-latest-pages-articles2.xml-p114795p390428.bz2 on 31 December 2026.
`han.blood` reads the table.
"""
import collections, re, sys

if sys.argv[1] == 'count':
    # Japanese writes the ends of words and what goes between them in kana, so that a short row of Chinese characters mostly is a word.
    found = collections.Counter()
    for line in sys.stdin.buffer:
        line = line.decode('utf-8', 'replace')
        if re.search('[\u3041-\u30ff]', line): found.update(re.findall('(?<![\u3400-\u9fff\u3005])[\u3400-\u9fff\u3005]{2,3}(?![\u3400-\u9fff\u3005])', line))
    for word, count in found.most_common():
        if count >= 100: print(word, count)
    sys.exit()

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
simple = {}
for line in open(sys.argv[2], encoding='utf-8'):
    if not re.match(r'U\+[0-9A-F]+\tkSimplifiedVariant', line): continue
    c, *forms = [chr(int(x, 16)) for x in re.findall(r'U\+([0-9A-F]+)', line)]
    forms = [x for x in forms if x != c]
    if forms and forms[0] in used and c not in used and '\u3400' <= c <= '\u9fff': simple[c] = forms[0]
# Japanese words that aren't there yet. Those of three characters only where one would come off their front otherwise: at the end it often is
# a word of its own, as in Chrome. The name of the language is one that stands in many menus.
words = {first + ''.join(rest) for first, row in rows.items() for part in row for rest in part}
for size, least in (2, 100), (3, 300):
    for line in open(sys.argv[3], encoding='utf-8'):
        word, count = line.split()
        if len(word) != size or int(count) < least: continue
        is_known = word == '日本語'
        word = ''.join(simple.get(c, c) for c in word)
        if word in words or size == 2 and '\u3005' in word or size == 3 and word[:2] in words and word[1:] not in words and not is_known: continue
        words.add(word)
        rows[word[0]][size - 2].append(word[1:])
rows = {first: ' '.join(''.join(sorted(rest)) for rest in row).rstrip() for first, row in rows.items() if any(row)}
rows.update({c: '=' + x for c, x in simple.items()})
print("/// Made by tools/han.py from the words of jieba, which have a licence of their own (HYPHENS-LICENSE.txt), Japanese texts and Unicode: don't edit.\nnamespace font\n")
print('/// Words of Chinese and Japanese: a line for all that begin with the same character, with the others of those of two characters, after a space of three')
print('/// and after another of four. After `=` is the simple form of a character.')
print('priv const HAN_WORDS: str = """')
for first in sorted(rows): print(f'    {first}{rows[first]}')
print('    """')
