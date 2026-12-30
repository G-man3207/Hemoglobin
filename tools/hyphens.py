#!/usr/bin/env python3
"""Writes engine/font/hyphen_patterns.blood from hyphenation patterns of LibreOffice and TeX: the ones that Chrome has.

    tools/hyphens.py FOLDER > engine/font/hyphen_patterns.blood

The folder has the files of `LANGUAGES`:

- hyph_en_US.dic, hyph_sv.dic and hyph_ru_RU.dic are in en, sv_SE and ru_RU of https://github.com/LibreOffice/dictionaries.
- ushyphex.tex, with words that the first one gets wrong, is in Master/texmf-dist/tex/generic/hyphenex of https://tug.org/svn/texlive/trunk, revision 37354.
- The others are in hyph-utf8/tex/generic/hyph-utf8/patterns/tex of https://github.com/hyphenation/tex-hyphen, German as it was in commit d5c1de1db0, Spanish and
  Portuguese in 7a314a1755.

Their licences are in HYPHENS-LICENSE.txt. `hyphens.blood` reads the tables.
"""
import collections, itertools, os, re, sys

LANGUAGES = [('English', 'hyph_en_US.dic', 'ushyphex.tex'), ('British', 'hyph-en-gb.tex'), ('German', 'hyph-de-1996.tex'), ('Swedish', 'hyph_sv.dic'), ('Danish', 'hyph-da.tex'), ('Norwegian', 'hyph-no.tex'),
    ('Dutch', 'hyph-nl.tex'), ('French', 'hyph-fr.tex'), ('Spanish', 'hyph-es.tex'), ('Italian', 'hyph-it.tex'), ('Portuguese', 'hyph-pt.tex'), ('Galician', 'hyph-gl.tex'), ('Basque', 'hyph-eu.tex'),
    ('Slovenian', 'hyph-sl.tex'), ('Croatian', 'hyph-hr.tex'), ('Estonian', 'hyph-et.tex'), ('Lithuanian', 'hyph-lt.tex'), ('Greek', 'hyph-el-monoton.tex'), ('Ukrainian', 'hyph-uk.tex'), ('Russian', 'hyph_ru_RU.dic')]

def read(*names):
    """The letters of a language, and its patterns: a level for the gap before each letter and after the last. A dot is where a word begins or ends."""
    out = {}
    for name in names:
        text = open(os.path.join(sys.argv[1], name), encoding='latin-1' if name == 'hyph_sv.dic' else 'utf-8').read()
        text = re.sub('%.*', '', text)
        # In those of LibreOffice a pattern is on each line, but for how the file is written and what goes for all of them.
        words = [x for x in text.split()[1:] if not re.search('[A-Z]', x) and re.search('[^0-9]', x)] if name.endswith('.dic') else [x for all in re.findall(r'\\patterns\s*\{(.*?)\}', text, re.S) for x in all.split()]
        for w in words:
            letters, levels = '', [0]
            for c in w.replace("'", '’'):
                if c.isdigit(): levels[-1] = int(c)
                else:
                    letters += c
                    levels.append(0)
            # In English Chrome knows no others, no word goes on behind a hyphen, and Greek has some letters twice.
            if not re.search('[^.a-z]' if name == 'hyph_en_US.dic' else '[-\u1f00-\u1fff]', letters): out[letters] = levels
        # Words that the patterns get wrong, with two letters or more before a hyphen and three after it, become patterns that beat all others.
        for x in [x.lower() for all in re.findall(r'\\hyphenation\s*\{(.*?)\}', text, re.S) for x in all.split() if re.fullmatch(r'([^\W\d]|-)+', x)]:
            word, places = x.replace('-', ''), set(itertools.accumulate(map(len, x.split('-')[:-1])))
            inner = range(2, len(word) - 2)
            if places.intersection(inner) != {k for k in inner if best(out, word)[k + 1] % 2}: out[f'.{word}.'] = [0, 0] + [9 if k in places else 8 for k in range(1, len(word))] + [0, 0]
    # And in Russian a letter that no pattern has.
    known = sorted({c for x in out for c in x} - {'.'} | {*('ё' if name == 'hyph_ru_RU.dic' else '')})
    return known, out

def best(patterns, word):
    """What the patterns say about each gap in a word with a dot on both sides."""
    text, out = f'.{word}.', [0] * (len(word) + 3)
    for i in range(len(text)):
        for k in range(i + 1, len(text) + 1):
            for n, level in enumerate(patterns.get(text[i:k], [])): out[i + n] = max(out[i + n], level)
    return out

lists = [(name, *read(*files)) for name, *files in LANGUAGES]
number = lambda levels: sum(x << 4 * i for i, x in enumerate(levels))
seen = collections.Counter(number(levels) for _, _, all in lists for levels in all.values())
# Those that are used most take one byte, from `/` on, many others two, and the rest one for each level behind a `T`. The letters of a language are from `U` on.
SHORT, LONG = 30, 7
order = [n for n, _ in sorted(seen.items(), key=lambda x: (-x[1], x[0])) if n < 1 << 64][:SHORT + LONG * 94]
index = {n: i for i, n in enumerate(order)}

def code(levels):
    n = index.get(number(levels))
    if n is None: return 'T' + ''.join(chr(0x21 + x) for x in levels)
    return chr(0x2F + n) if n < SHORT else chr(0x2F + SHORT + (n - SHORT) // 94) + chr(0x21 + (n - SHORT) % 94)

def tree(patterns, code_of):
    """The patterns as nested dicts: what may come after each letter, and under '' how good the places around the letters so far are."""
    root = {}
    for letters, levels in patterns.items():
        at = root
        for c in letters: at = at.setdefault(code_of[c], {})
        at[''] = code(levels)
    return root

def written(tree):
    out = ''
    for letter, below in sorted(tree.items()):
        if letter:
            text = written(below)
            if text and ('' in below or len(below) > 1):
                # Short enough to be looked at, and for `grep`.
                if len(text) > 100: text = '\n' + text
                text = size(len(text)) + text
            out += letter + below.get('', '') + text
    return out

def size(n):
    if n < 12: return chr(0x1F + n)
    digits = ''
    while n: n, digits = n // 94, chr(0x21 + n % 94) + digits
    return chr(0x2A + len(digits)) + digits

print("""/// Made by tools/hyphens.py from patterns of TeX and LibreOffice, which have licences of their own (HYPHENS-LICENSE.txt): don't edit.
///
/// The patterns have `U` for the first letter of their language. They are a tree: the letters that may come next are side by side, in their order. Behind each is its place in
/// `HYPHEN_LEVELS`, or a `T` and its levels, if a pattern ends there. Then come those that may follow it, and before them how many bytes they are: from `!` on for 2 to 11, or behind a `+`, `,` or
/// `-` in one, two or three digits. A letter without a pattern that only one other may follow doesn't say so.
namespace font

/// How good the places around the letters of a pattern are, those that are used most first: four bits for each place, the lowest for the one before the first letter.""")
print(f'priv const HYPHEN_LEVELS: [u64; {len(order)}] = [')
for i in range(0, len(order), 16): print('    ' + ' '.join(f'{x:#x},' for x in order[i:i + 16]))
print(']')
print(f"""
/// The languages whose words can be divided, with their letters and their patterns.
priv const DIVIDED: [(u32, str, str); {len(lists)}] = [""")
for language, known, all in lists:
    assert len(known) <= 42, language
    text = written(tree(all, {'.': '.', **{c: chr(ord('U') + i) for i, c in enumerate(known)}})) + '\n'
    # As many as end no raw string before its time.
    mark = next('#' * k for k in range(1, 20) if '"' + '#' * k not in text)
    print(f'    ({language.upper()}, "{"".join(known)}", r{mark}"{text}"{mark}),')
print(']')
