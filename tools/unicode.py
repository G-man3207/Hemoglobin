#!/usr/bin/env python3
"""Writes engine/js/unicode_tables.blood from the files of the Unicode Character Database.

    tools/unicode.py DIR > engine/js/unicode_tables.blood

DIR holds, from https://www.unicode.org/Public/VERSION/ucd (and its emoji and extracted folders):
UnicodeData, PropList, DerivedCoreProperties, DerivedNormalizationProps, DerivedBinaryProperties,
Scripts, ScriptExtensions, PropertyAliases, PropertyValueAliases, CompositionExclusions, emoji-data,
emoji-sequences and emoji-zwj-sequences, all .txt. `unicode.blood` reads the tables.
"""
import collections, itertools, os, sys

DIR = sys.argv[1]
TOP = 0x110000

def lines(name):
    for line in open(os.path.join(DIR, name + '.txt'), encoding='utf-8'):
        f = [x.strip() for x in line.split('#')[0].split(';')]
        if f[0]: yield f

def ranges(name):
    """(first, end, fields) for every line about one range of characters."""
    for f in lines(name):
        if ' ' in f[0]: continue
        a, _, b = f[0].partition('..')
        yield int(a, 16), int(b or a, 16) + 1, f[1:]

# --- Numbers as text ------------------------------------------------------------------------------
# A digit is a printable character other than `"`, `$` and `\`: 92 of them. The last digit of a
# number is below LAST, the ones before it are above, highest first.
LAST = 60
DIGITS = [chr(c) for c in range(32, 127) if chr(c) not in '"$\\']

def number(n):
    out = DIGITS[n % LAST]; n //= LAST
    while n: out = DIGITS[LAST + n % (92 - LAST)] + out; n //= 92 - LAST
    return out

def deltas(marks):
    return ''.join(number(b - a) for a, b in zip([0] + sorted(marks), sorted(marks)))

def runs(values):
    at = 0
    for c in range(1, len(values) + 1):
        if c == len(values) or values[c] != values[at]: yield at, c, values[at]; at = c

def flip(marks, a, b):
    """Adds the range to a set of characters, given as the places where membership changes."""
    marks ^= {a, b} - {TOP}

# --- General categories ---------------------------------------------------------------------------
CATS = 'Lu Ll Lt Lm Lo Mn Mc Me Nd Nl No Pc Pd Ps Pe Pi Pf Po Sm Sc Sk So Zs Zl Zp Cc Cf Cs Co Cn'.split()
GROUPS = {'LC': ('Lu', 'Lt'), 'L': ('Lu', 'Lo'), 'M': ('Mn', 'Me'), 'N': ('Nd', 'No'), 'P': ('Pc', 'Po'),
          'S': ('Sm', 'So'), 'Z': ('Zs', 'Zp'), 'C': ('Cc', 'Cn')}
gc, first = ['Cn'] * TOP, 0
for f in lines('UnicodeData'):
    c = int(f[0], 16)
    if f[1].endswith('Last>'): gc[first:c] = [f[2]] * (c - first)
    first = c; gc[c] = f[2]
cat_marks = collections.defaultdict(set)
for a, b, v in runs(gc): flip(cat_marks[v], a, b)

def gc_table():
    """(length, category) runs. Category 30 is `Lu Ll Lu Ll ...`."""
    out, todo, i = '', list(runs(gc)), 0
    while i < len(todo):
        j = i
        while j < len(todo) and todo[j][1] - todo[j][0] == 1 and todo[j][2] == ('Lu', 'Ll')[(j - i) % 2]: j += 1
        if j - i > 2: out += number(j - i - 1) + DIGITS[30]; i = j; continue
        a, b, v = todo[i]; out += number(b - a - 1) + DIGITS[CATS.index(v)]; i += 1
    return out

# --- Normalization --------------------------------------------------------------------------------
classes, decompositions = [0] * TOP, {}
for f in lines('UnicodeData'):
    classes[int(f[0], 16)] = int(f[3])
    if f[5]:
        parts = f[5].split()
        compat = parts[0].startswith('<')
        decompositions[int(f[0], 16)] = (compat, tuple(int(x, 16) for x in parts[compat:]))

def class_table():
    out, at = '', 0
    for a, b, v in runs(classes):
        if v: out += number(a - at) + number(b - a - 1) + number(v); at = b
    return out

def decomposition_table():
    """For each run of characters whose decompositions differ at most in the first character, which stays
    or goes up by one: how many characters were left out before it; a digit that is 1 for compatibility
    ones, plus 2 for a run where it stays or 4 where it goes up, plus 6 times the length less 1; the run's
    length less 1, if it is a run; the length less 8, if it is 8 or more; the first character, as the
    difference from the last first one, doubled, or doubled less 1 below zero; the places of the others in
    `rest`."""
    entries, items, i = [], sorted(decompositions.items()), 0
    while i < len(items):
        c, (compat, to) = items[i]; n, step = 1, None
        while i + n < len(items) and items[i + n][0] == c + n:
            k, other = items[i + n][1]; up = other[0] - items[i + n - 1][1][1][0]
            if k != compat or other[1:] != to[1:] or up not in (0, 1) or step not in (None, up): break
            step = up; n += 1
        entries.append((c, n, step, compat, to)); i += n
    rest = [x for x, _ in collections.Counter(x for e in entries for x in e[4][1:]).most_common()]
    place = {x: i for i, x in enumerate(rest)}
    out, at, last = '', 0, 0
    for c, n, step, compat, to in entries:
        d = to[0] - last; last = to[0]
        out += number(c - at) + DIGITS[compat + (0 if n == 1 else 2 + 2 * step) + 6 * (min(len(to), 8) - 1)]
        out += (number(n - 1) if n > 1 else '') + (number(len(to) - 8) if len(to) >= 8 else '')
        out += number(2 * d if d >= 0 else -2 * d - 1) + ''.join(number(place[x]) for x in to[1:])
        at = c + n
    return ''.join(map(number, rest)), out

# --- Scripts --------------------------------------------------------------------------------------
# Runs go on over characters without a script, which the reader takes out by their category.
values = {}
for f in lines('PropertyValueAliases'): values.setdefault(f[0], []).append(f[1:])
long_of = {n: f[1] for f in values['sc'] for n in f}
script = [None] * TOP
for a, b, f in ranges('Scripts'): script[a:b] = [f[0]] * (b - a)
last = 'Common'
for c in range(TOP):
    assert (script[c] is None) == (gc[c] in ('Cn', 'Co', 'Cs'))
    last = script[c] = script[c] or last
script_runs = list(runs(script))
counts = collections.Counter(v for _, _, v in script_runs)
SCRIPTS = sorted(counts, key=lambda s: (-counts[s], s))
script_table = ''.join(number(b - a - 1) + number(SCRIPTS.index(v)) for a, b, v in script_runs)

ext = [()] * TOP
for a, b, f in ranges('ScriptExtensions'): ext[a:b] = [tuple(sorted(SCRIPTS.index(long_of[s]) for s in f[0].split()))] * (b - a)
ext_runs = list(runs(ext))
ext_lists = [k for k, _ in collections.Counter(v for _, _, v in ext_runs if v).most_common()]
ext_list_table = ''.join(number(len(l)) + ''.join(map(number, l)) for l in ext_lists)
ext_table = ''.join(number(b - a - 1) + number(ext_lists.index(v) + 1 if v else 0) for a, b, v in ext_runs)

# --- Binary properties ----------------------------------------------------------------------------
BINARY = '''ASCII ASCII_Hex_Digit Alphabetic Any Assigned Bidi_Control Bidi_Mirrored Case_Ignorable Cased
Changes_When_Casefolded Changes_When_Casemapped Changes_When_Lowercased Changes_When_NFKC_Casefolded
Changes_When_Titlecased Changes_When_Uppercased Dash Default_Ignorable_Code_Point Deprecated Diacritic Emoji
Emoji_Component Emoji_Modifier Emoji_Modifier_Base Emoji_Presentation Extended_Pictographic Extender Grapheme_Base
Grapheme_Extend Hex_Digit IDS_Binary_Operator IDS_Trinary_Operator ID_Continue ID_Start Ideographic Join_Control
Logical_Order_Exception Lowercase Math Noncharacter_Code_Point Pattern_Syntax Pattern_White_Space Quotation_Mark
Radical Regional_Indicator Sentence_Terminal Soft_Dotted Terminal_Punctuation Unified_Ideograph Uppercase
Variation_Selector White_Space XID_Continue XID_Start'''.split()
has = collections.defaultdict(set)
for name in ('PropList', 'DerivedCoreProperties', 'DerivedNormalizationProps', 'DerivedBinaryProperties', 'emoji-data'):
    for a, b, f in ranges(name):
        if len(f) == 1: flip(has[f[0]], a, b)
has['Any'] = {0}; has['ASCII'] = {0, 128}; has['Assigned'] = {0} ^ cat_marks['Cn']
aliases = {f[1]: f for f in lines('PropertyAliases')}

def encode(marks):
    """A set as the categories that come close and where it differs from them."""
    marks, mask = set(marks), 0
    while True:
        n, x = min((len(deltas(marks ^ cat_marks[x])), x) for x in CATS)
        if n >= len(deltas(marks)): break
        marks ^= cat_marks[x]; mask ^= 1 << CATS.index(x)
    return ''.join(DIGITS[mask >> s & 63] for s in (0, 6, 12, 18, 24)) + deltas(marks)

def names(entries): return ';'.join(' '.join(dict.fromkeys(e)) for e in entries)

# --- Emoji of several characters ------------------------------------------------------------------
sequences = collections.defaultdict(set)
for f in itertools.chain(lines('emoji-sequences'), lines('emoji-zwj-sequences')):
    if ' ' in f[0]: sequences[f[1]].add(tuple(int(x, 16) for x in f[0].split()))
    else:
        a, _, b = f[0].partition('..')
        sequences[f[1]] |= {(c,) for c in range(int(a, 16), int(b or a, 16) + 1)}
def members(p):
    m = sorted(has[p]); return {c for a, b in zip(m[::2], m[1::2]) for c in range(a, b)}
TONES = range(0x1F3FB, 0x1F400)
shown = members('Emoji_Presentation')

# What `unicode.blood` makes from the properties has to be what the files say.
assert sequences['Basic_Emoji'] == {(c,) for c in shown - members('Regional_Indicator')} | {
    (c, 0xFE0F) for c in members('Emoji') - shown if c > 0x7F}
assert sequences['Emoji_Keycap_Sequence'] == {(ord(c), 0xFE0F, 0x20E3) for c in '#*0123456789'}
assert sequences['RGI_Emoji_Modifier_Sequence'] == {(c, t) for c in members('Emoji_Modifier_Base') - {0x1F46A} for t in TONES}
assert sequences['RGI_Emoji_Tag_Sequence'] == {(0x1F3F4, *(0xE0000 + ord(c) for c in r), 0xE007F) for r in ('gbeng', 'gbsct', 'gbwls')}
flags = ''.join(chr(c - 0x1F1E6 + 65) for s in sorted(sequences['RGI_Emoji_Flag_Sequence']) for c in s)

def zwj_table():
    """Groups of `KIND` + first characters + a space before each of the ways to go on. U+200D between all
    characters and U+FE0F after those that need it are left out. KIND: 0 as it is, 1 also with each tone
    after the first character, 2 with a tone after the first and the last, 3 with two different ones."""
    tones = collections.defaultdict(set)
    for s in sequences['RGI_Emoji_ZWJ_Sequence']:
        bare = [c for c in s if c not in TONES and c != 0xFE0F and c != 0x200D]
        made = []
        for i, c in enumerate(s):
            if c in TONES or c in (0xFE0F, 0x200D): continue
            toned = i + 1 < len(s) and s[i + 1] in TONES
            made += [0x200D] * bool(made) + [c] + ([s[i + 1]] if toned else [] if c in shown else [0xFE0F])
        assert made == list(s)
        tones[tuple(bare)].add(tuple(c for c in s if c in TONES))
    kinds = collections.defaultdict(set)
    for s, t in tones.items():
        by_count = {n: {x for x in t if len(x) == n} for n in (0, 1, 2)}
        assert (len(by_count[0]), len(by_count[1])) in ((1, 0), (1, 5), (0, 0)) and len(by_count[2]) in (0, 20, 25)
        if by_count[0]: kinds[s[1:], '1' if by_count[1] else '0'].add(s[0])
        if by_count[2]: kinds[s[1:], '2' if len(by_count[2]) == 25 else '3'].add(s[0])
    groups = collections.defaultdict(list)
    for (rest, kind), firsts in kinds.items(): groups[kind, ''.join(map(chr, sorted(firsts)))].append(''.join(map(chr, rest)))
    return ';'.join(kind + firsts + ' ' + ' '.join(sorted(rests)) for (kind, firsts), rests in sorted(groups.items()))

# --- Writing --------------------------------------------------------------------------------------
def doc(text):
    """A docstring as a comment of at most 100 columns."""
    out, line = [], '///'
    for w in text.split():
        if len(line) + 1 + len(w) > 100: out.append(line); line = '///'
        line += ' ' + w
    return '\n'.join(out + [line])

version = open(os.path.join(DIR, 'Scripts.txt')).readline().split('-')[1].rsplit('.', 1)[0]
print('''/// Unicode %s, made by tools/unicode.py: don't edit. `unicode.blood` says how to read it.
namespace js

/// Lengths and categories of runs of characters, in the order of `CATEGORIES`.
priv const CATEGORY_TABLE: str = "%s"

priv const CATEGORIES: str = "%s"

/// Categories that stand for several: their names, and the first and the last of them.
priv const CATEGORY_GROUPS: [(str, u32, u32); %d] = [
%s
]
''' % (version, gc_table(), names([c] + next(f[1:] for f in values['gc'] if f[0] == c) for c in CATS),
       len(GROUPS), '\n'.join('    ("%s", %d, %d),' % (' '.join(next(f for f in values['gc'] if f[0] == g)), *map(CATS.index, m))
                               for g, m in GROUPS.items())))
print('''/// Lengths and scripts of runs, in the order of `SCRIPTS`. They go on over unassigned characters.
priv const SCRIPT_TABLE: str = "%s"

priv const SCRIPTS: str = "%s"

/// The lists of scripts that characters have as Script_Extensions, each after its length.
priv const EXTENSION_LISTS: str = "%s"

/// Lengths of runs, and 0 or the place of their list plus 1.
priv const EXTENSION_TABLE: str = "%s"
''' % (script_table, names([f[0], f[1]] + f[2:] for s in SCRIPTS for f in values['sc'] if f[1] == s), ext_list_table, ext_table))
print('''/// Properties that a character has or hasn't: their names, then for each a set of categories and where
/// the property differs from it.
priv const PROPERTIES: str = "%s"

priv const PROPERTY_TABLES: [str; %d] = [
%s
]
''' % (names(aliases.get(p, [p]) for p in BINARY), len(BINARY), '\n'.join('    "%s",' % encode(has[p]) for p in BINARY)))
print('''/// The two letters of every flag.
priv const EMOJI_FLAGS: str = "%s"

%s
priv const EMOJI_JOINED: str = "%s"
''' % (flags, doc(zwj_table.__doc__), zwj_table()))
rest, table = decomposition_table()
print('''/// The canonical combining classes other than 0: characters left out, the length of the run less 1, the
/// class.
priv const CLASS_TABLE: str = "%s"

/// Characters that decompositions have after the first one.
priv const DECOMPOSITION_REST: str = "%s"

%s
priv const DECOMPOSITION_TABLE: str = "%s"

/// Characters that composition leaves in pieces: each as the difference from the last.
priv const COMPOSITION_EXCLUSIONS: str = "%s"''' % (
    class_table(), rest, doc(decomposition_table.__doc__), table, deltas([int(f[0], 16) for f in lines('CompositionExclusions')])))
