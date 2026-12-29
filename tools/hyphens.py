#!/usr/bin/env python3
"""Writes engine/font/hyphen_patterns.blood from the hyphenation patterns of LibreOffice for American English and Swedish, and those of TeX for British English
and German: the ones that Chrome has.

    tools/hyphens.py hyph_en_US.dic ushyphex.tex hyph-en-gb.tex hyph-de-1996.tex hyph_sv.dic > engine/font/hyphen_patterns.blood

- The first one and the last are in en and sv_SE of https://github.com/LibreOffice/dictionaries.
- Words that those of English get wrong are in Master/texmf-dist/tex/generic/hyphenex of https://tug.org/svn/texlive/trunk, revision 37354.
- The others are in hyph-utf8/tex/generic/hyph-utf8/patterns/tex of https://github.com/hyphenation/tex-hyphen, German as it was in commit d5c1de1db0.

Their licences are in HYPHENS-LICENSE.txt. `hyphens.blood` reads the tables.
"""
import collections, itertools, re, sys

# One byte for each letter: a dot is where a word begins or ends. Patterns with others, for a few words from French, are left out.
LETTERS = {'.': '.', **{c: c for c in 'abcdefghijklmnopqrstuvwxyz'}, **dict(zip('äöüßåéçñ', ']^_`{|}~'))}

def read(*paths):
    """The patterns of files: their letters, and a level for the gap before each one and after the last."""
    out = {}
    for path in paths:
        text = open(path, encoding='latin-1' if path.endswith('sv.dic') else 'utf-8').read()
        text = re.sub('%.*', '', text)
        # In those of LibreOffice a pattern is on each line, but for how the file is written and what goes for all of them.
        words = [x for x in text.split()[1:] if not re.search('[A-Z]', x) and re.search('[^0-9]', x)] if path.endswith('.dic') else [x for all in re.findall(r'\\patterns\{(.*?)\}', text, re.S) for x in all.split()]
        for w in words:
            letters, levels = '', [0]
            for c in w:
                if c.isdigit(): levels[-1] = int(c)
                else:
                    letters += LETTERS.get(c, '?')
                    levels.append(0)
            if '?' not in letters: out[letters] = levels
        # Words that the patterns get wrong, with two letters or more before a hyphen and three after it, become patterns that beat all others.
        for x in [x.lower() for all in re.findall(r'\\hyphenation\{(.*?)\}', text, re.S) for x in all.split() if re.fullmatch('[A-Za-z-]+', x)]:
            word, places = x.replace('-', ''), set(itertools.accumulate(map(len, x.split('-')[:-1])))
            inner = range(2, len(word) - 2)
            if places.intersection(inner) != {k for k in inner if best(out, word)[k + 1] % 2}: out[f'.{word}.'] = [0, 0] + [9 if k in places else 8 for k in range(1, len(word))] + [0, 0]
    # A row needs two letters: what holds for one of them does so whatever comes after it.
    for one in [x for x in out if len(x) == 1]:
        for two in list(LETTERS.values())[1:]:
            levels = out.setdefault(one + two, [0, 0, 0])
            levels[0] = max(levels[0], out[one][0])
        del out[one]
    return sorted(out.items())

def best(patterns, word):
    """What the patterns say about each gap in a word with a dot on both sides."""
    text, out = f'.{word}.', [0] * (len(word) + 3)
    for i in range(len(text)):
        for k in range(i + 1, len(text) + 1):
            for n, level in enumerate(patterns.get(text[i:k], [])): out[i + n] = max(out[i + n], level)
    return out

us, extra, *others = sys.argv[1:]
lists = [('ENGLISH', 'American English', read(us, extra))] + [(name.upper(), name, read(path)) for name, path in zip(['British', 'German', 'Swedish'], others)]
number = lambda levels: sum(x << 4 * i for i, x in enumerate(levels))
seen = collections.Counter(number(levels) for _, _, all in lists for _, levels in all)
# Those that are used most take one byte, from `/` on, many others two, and the rest one for each level behind a `\`.
SHORT, LONG = 32, 13
order = [n for n, _ in sorted(seen.items(), key=lambda x: (-x[1], x[0])) if n < 1 << 64][:SHORT + LONG * 94]
index = {n: i for i, n in enumerate(order)}

def code(levels):
    n = index.get(number(levels))
    if n is None: return '\\' + ''.join(chr(0x21 + x) for x in levels)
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
    print("/// the one before after those two, from `!` on and behind a `-` if there are 12 or more, unless it is all but the last one, its other letters, and its place in `HYPHEN_LEVELS`, or a `\\` and its levels.")
    print(f'priv const {name}_PATTERNS: [str; {len(rows)}] = [')
    for start, rest in rows.items():
        row, last = start, ''
        for letters, levels in rest:
            k = 0
            while k < min(len(letters), len(last)) and letters[k] == last[k]: k += 1
            row += ('' if k == max(len(last) - 1, 0) else chr(0x21 + k) if k < 12 else '-' + chr(0x21 + k - 12)) + letters[k:] + code(levels)
            last = letters
        print('    "' + row.replace('\\', '\\\\').replace('"', '\\"').replace('$', '$$') + '",')
    print(']')
