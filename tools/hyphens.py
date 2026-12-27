#!/usr/bin/env python3
"""Writes engine/font/hyphen_patterns.blood from the hyphenation patterns of TeX for English and German, and those of LibreOffice for Swedish.

    tools/hyphens.py hyph-en-us.tex hyph-de-1996.tex hyph_sv.dic > engine/font/hyphen_patterns.blood

The first two are in hyph-utf8/tex/generic/hyph-utf8/patterns/tex of https://github.com/hyphenation/tex-hyphen, the last one in sv_SE of
https://github.com/LibreOffice/dictionaries, their licences in HYPHENS-LICENSE.txt. `hyphens.blood` reads the tables.
"""
import collections, re, sys

# One byte for each letter: a dot is where a word begins or ends. Patterns with others, for a few words from French, are left out.
LETTERS = {'.': '.', **{c: c for c in 'abcdefghijklmnopqrstuvwxyz'}, 'ä': ']', 'ö': '^', 'ü': '_', 'ß': '`', 'å': '{', 'é': '|'}

def read(path):
    """The patterns of a file: their letters, and a level for the gap before each one and after the last."""
    if path.endswith('.dic'):
        # A pattern on each line, but for how the file is written and what goes for all of them.
        text, words = '', [x for x in open(path, encoding='latin-1').read().split()[1:] if not re.search('[A-Z]', x)]
        words = [x for x in words if re.search('[^0-9]', x)]
    else:
        text = re.sub('%.*', '', open(path, encoding='utf-8').read())
        words = re.search(r'\\patterns\{(.*?)\}', text, re.S)[1].split()
    # Words that the patterns get wrong become patterns that beat all others.
    for all in re.findall(r'\\hyphenation\{(.*?)\}', text, re.S):
        words += ['.' + re.sub('(?<=[a-z])(-?)(?=[a-z])', lambda m: '9' if m[1] else '8', x) + '.' for x in all.split()]
    out = {}
    for w in words:
        letters, levels = '', [0]
        for c in w:
            if c.isdigit(): levels[-1] = int(c)
            else:
                letters += LETTERS.get(c, '?')
                levels.append(0)
        if '?' not in letters: out[letters] = levels
    # A row needs two letters: what holds for one of them does so whatever comes after it.
    for one in [x for x in out if len(x) == 1]:
        for two in list(LETTERS.values())[1:]:
            levels = out.setdefault(one + two, [0, 0, 0])
            levels[0] = max(levels[0], out[one][0])
        del out[one]
    return sorted(out.items())

lists = [(name.upper(), name, read(path)) for name, path in zip(['English', 'German', 'Swedish'], sys.argv[1:])]
number = lambda levels: sum(x << 4 * i for i, x in enumerate(levels))
seen = collections.Counter(number(levels) for _, _, all in lists for _, levels in all)
order = [n for n, _ in sorted(seen.items(), key=lambda x: (-x[1], x[0]))]
# Those that are used most take one byte, from `/` on, and all others two.
SHORT, LONG = 32, 14
assert all(n < 1 << 64 for n in order) and len(order) <= SHORT + LONG * 94

def code(levels):
    n = order.index(number(levels))
    return chr(0x2F + n) if n < SHORT else chr(0x2F + SHORT + (n - SHORT) // 94) + chr(0x21 + (n - SHORT) % 94)

print("/// Made by tools/hyphens.py from patterns of TeX and LibreOffice, which have licences of their own (HYPHENS-LICENSE.txt): don't edit.\nnamespace font\n")
print('/// How good the places around the letters of a pattern are, those that are used most first: four bits for each place, the lowest for')
print('/// the one before the first letter.')
print(f'priv const HYPHEN_LEVELS: [u64; {len(order)}] = [')
for i in range(0, len(order), 12): print('    ' + ' '.join(f'{n:#x},' for n in order[i:i + 12]))
print(']')
for name, language, all in lists:
    rows = collections.OrderedDict()
    for letters, levels in all: rows.setdefault(letters[:2], []).append((letters[2:], levels))
    print(f'\n/// The patterns of {language}: a line for all that begin with the same two letters, and then for each how many letters it shares with')
    print("/// the one before after those two, from `!` on, unless it is all but the last one, its other letters, and its place in `HYPHEN_LEVELS`.")
    print(f'priv const {name}_PATTERNS: [str; {len(rows)}] = [')
    for start, rest in rows.items():
        row, last = start, ''
        for letters, levels in rest:
            k = 0
            while k < min(len(letters), len(last)) and letters[k] == last[k]: k += 1
            row += ('' if k == max(len(last) - 1, 0) else chr(0x21 + k)) + letters[k:] + code(levels)
            last = letters
        print('    "' + row.replace('\\', '\\\\').replace('"', '\\"').replace('$', '$$') + '",')
    print(']')
