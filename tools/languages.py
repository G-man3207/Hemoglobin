#!/usr/bin/env python3
"""Writes engine/js/languages.blood from the JSON files of Unicode's CLDR.

    tools/languages.py DIR > engine/js/languages.blood

DIR holds the unpacked cldr-VERSION-json-full.zip from https://github.com/unicode-org/cldr-json/releases.
Chrome 159 has the data of 48.1.0. `language.blood` reads the table and says what is in it.
"""
import collections, itertools, json, os, re, sys

DIR = sys.argv[1]
LANGUAGES = '''am ar bg bn ca cs da de el es et fa fi fil fr gu he hi hr hu id is it ja kn ko lt lv ml mr ms nb nl nn no pl pt ro ru sk sl sr sv
sw ta te th tr uk ur vi zh'''.split()
# In other letters, nobody's usual way to write, or the same as the language alone.
LEFT_OUT = 'ca-ES-valencia el-polyton hi-Latn ms-Arab ms-Arab-BN zh-Latn sr-Cyrl zh-Hans'.split()
CALENDARS = {'th': 'buddhist', 'fa': 'persian'}
# Calendars that pages ask for by name, and the languages that have words of their own for them here. Others get English names of months and eras, in what
# they usually write.
OTHERS = {'islamic': 'en en-GB ar bn de es fa fr hi id ms nl ru sv tr ur', 'hebrew': 'en fr he ru', 'japanese': 'en ja', 'chinese': 'en ko vi zh zh-Hant', 'dangi': 'en ko',
    'roc': 'en zh zh-Hant', 'persian': 'en ar', 'buddhist': 'en', 'indian': 'en hi', 'coptic': 'en ar', 'ethiopic': 'en am'}
FIELDS = 'GyMEdBhHmsv'
STYLES = 'full long medium short'.split()
WIDTHS = 'wide abbreviated narrow'.split()
UNITS = 'year quarter month week day hour minute second'.split()
# How scripts call the parts of a date, and CLDR.
PARTS = {**{u: u for u in 'era year quarter month weekday day hour minute second'.split()}, 'weekOfYear': 'week', 'dayPeriod': 'dayperiod', 'timeZoneName': 'zone'}
COUNTED = 'year month week day hour minute second millisecond microsecond nanosecond'.split()
# How `engine/js/zone.blood` calls the zones that have short names, and the usual ones of those in Europe.
ZONES = {'Europe_Central': 'Central European', 'Europe_Eastern': 'Eastern European', 'Europe_Western': 'Western European', 'America_Eastern': 'Eastern',
    'America_Central': 'Central', 'America_Mountain': 'Mountain', 'America_Pacific': 'Pacific', 'Atlantic': 'Atlantic', 'Newfoundland': 'Newfoundland',
    'India': 'India Standard Time', 'Japan': 'Japan', 'Brasilia': 'Brasilia', 'Amazon': 'Amazon', 'Acre': 'Acre', 'Azores': 'Azores'}
EUROPEAN = {'Central European': 'CET/CEST', 'Eastern European': 'EET/EEST', 'Western European': 'WET/WEST'}
# What things are called in each language, if that isn't as in English: all regions that `engine/js/display_names.blood` knows, and of the rest what pages
# show most. Money also has the currencies of the places where a language is at home.
SPOKEN = LANGUAGES + '''af az be bs cy en eo eu ga gl hy ka kk km ku ky la lb lo mk mn mt my ne pa ps si so sq uz yi yue zu
en-US en-GB en-AU en-CA es-MX es-ES es-419 pt-BR pt-PT fr-CA fr-CH de-AT de-CH zh-Hans zh-Hant nl-BE ar-001 fa-AF'''.split()
WRITTEN = 'Arab Cyrl Deva Hans Hant Latn'.split()
MONEY = 'AUD CAD CHF CNY DKK EUR GBP JPY NOK PLN SEK USD'.split()
LONG_UNITS = '''acre byte celsius centimeter degree fahrenheit foot gigabyte gram hectare inch kilobyte kilogram kilometer kilometer-per-hour liter megabyte
meter meter-per-second mile mile-per-hour milliliter millimeter ounce percent pound terabyte'''.split()
SHORT_UNITS = LONG_UNITS + 'bit fluid-ounce gallon gigabit kilobit megabit petabyte stone terabit yard'.split()
# Those that every language has a name for here, beside the ones of its own places.
LONG_ZONES = 'Europe_Central Europe_Eastern Europe_Western GMT America_Eastern America_Central America_Mountain America_Pacific'.split()
PLURALS = {'zero': 'z', 'one': 'o', 'two': 't', 'few': 'f', 'many': 'm', '1': '1', 'other': ''}

def load(path):
    with open(os.path.join(DIR, path), encoding='utf-8') as f: return json.load(f)

def supplement(name): return load(f'cldr-core/supplemental/{name}.json')['supplemental']

def written(pattern):
    """A pattern that says how its numbers are written: `ddd` and `yyy` are those that the calendar has signs of its own for, as in 廿一, תשפ״ז and 元年."""
    if isinstance(pattern, str): return pattern
    field, _, digits = pattern['_numbers'].rpartition('=')
    return re.sub(f"'[^']*'|[{field or 'dy'}]+", lambda m: m[0] if m[0][0] == "'" else m[0][0] * 3, pattern['_value'])

def split(pattern):
    """A pattern as (letter, run) for its fields and ('', text) for what stands between them."""
    out = []
    for m in re.finditer(r"'([^']*)'|([a-zA-Z])\2*|[^a-zA-Z']+", pattern):
        if m[2]: out.append((m[2], m[0]))
        elif out and not out[-1][0]: out[-1] = ('', out[-1][1] + (m[1] if m[1] is not None else m[0]))
        else: out.append(('', m[1] if m[1] is not None else m[0]))
    return out

def plain(pattern):
    """With usual spaces: Chrome shows no others in dates."""
    return pattern.replace('\u202f', ' ').replace('\u2009', ' ')

def quoted(pattern):
    """The same pattern with as few quotes as it takes."""
    return plain(''.join(run if letter or not re.search('[a-zA-Z]', run) else f"'{run}'" for letter, run in split(pattern)))

def skeleton(pattern):
    """What a pattern shows, in the order of `FIELDS`. None when it has names that stand alone."""
    runs = [run.replace('z', 'v').replace('r', 'y') for letter, run in split(pattern) if letter and letter not in 'aU']
    return None if any(r[0] in 'cL' for r in runs) else ''.join(sorted(runs, key=lambda r: FIELDS.index(r[0])))

def shortest(forms):
    """The forms of a word: a letter for the kind of number before each but the last, which is for all others. `1` is for 1."""
    last = forms['other']
    return [PLURALS[k] + v for k, v in sorted(forms.items()) if k != 'other' and v != last] + [last]

# --- What a language says -------------------------------------------------------------------------
day_periods = supplement('dayPeriods')['dayPeriodRuleSet']
samples = supplement('plurals')['plurals-type-cardinal']

def names(words, calendar):
    # In a leap year the Hebrew Adar has another name, which goes to the end.
    months = sorted(calendar['months']['format']['wide'], key=lambda k: ('-' in k, int(k.split('-')[0])))
    for letter, own, group, keys in (('M', 'format', 'months', months), ('L', 'stand-alone', 'months', None),
                                     ('E', 'format', 'days', 'sun mon tue wed thu fri sat'.split()), ('c', 'stand-alone', 'days', None)):
        keys = keys or last
        for n, width in zip((4, 3, 5), WIDTHS): words[letter * n] = plain(','.join(calendar[group][own][width][k] for k in keys))
        last = keys
    for n, width in ((1, 'eraAbbr'), (4, 'eraNames'), (5, 'eraNarrow')):
        words['G' * n] = plain(','.join(v for k, v in sorted(calendar['eras'][width].items()) if '-alt' not in k))

def clock(words, tag, calendar):
    periods = calendar['dayPeriods']['format']
    # The short ones in these places only come from a larger one, and nobody shows those.
    wide = tag.startswith(('ko', 'en-IE', 'fr-MA'))
    words['a'] = plain(','.join(periods['wide' if wide else 'abbreviated'][k] for k in ('am', 'pm')))
    rules = day_periods.get(tag) or day_periods[tag.split('-')[0]]
    starts = sorted((int(v['_from'][:2]), k) for k, v in rules.items() if '_from' in v)
    if starts[0][0]: starts.insert(0, (0, starts[-1][1]))
    words['hours'] = ','.join(str(h) for h, _ in starts)
    for n, width in ((4, 'wide'), (1, 'abbreviated'), (5, 'narrow')):
        words['B' * n] = plain(','.join(periods[width][k] for k in [k for _, k in starts] + ['noon'] * ('noon' in rules)))

def patterns(words, shapes, calendar, clocks, has_eras=False):
    """`clocks` has what joins date and time. `has_eras`: how wide they are matters, since nobody asked for them."""
    formats, seen = calendar['dateTimeFormats'], set()
    for i, style in enumerate(STYLES):
        for kind in ('date', 'time'):
            pattern = written(calendar[kind + 'Formats'][style])
            words[f'{kind}{i}'] = quoted(pattern)
            # The styles can be chosen for single fields too, the first of those that show the same ones.
            key = skeleton(pattern)
            shown = key and re.sub(r'(.)\1+', r'\1', re.sub('MMM+', 'N', key))
            if shown and shown not in seen and not set(shown) & set('Bv') and not re.search('ddd|yyy', key): shapes[key] = quoted(pattern)
            seen.add(shown)
        words[f'at{i}'] = plain(clocks['dateTimeFormats-atTime']['standard'][style]).replace('{0}', '0').replace('{1}', '1')
    for key, pattern in formats['availableFormats'].items():
        # Calendars with eras of their own have `yyyy` where others have `y`.
        short = key.replace('yyyy', 'y')
        if set(key) <= set(FIELDS) and not re.search('EB|vvvv', key) and (short == key or short not in formats['availableFormats']):
            # Swiss German has the year of the week once, where everybody has the year.
            shapes[short] = quoted(pattern).replace('Y', 'y')
    for field in 'Gmsv': shapes[field] = field
    # Scripts ask for `EEE` and never for `E`, so how wide that is in the pattern doesn't matter.
    for key, pattern in shapes.items():
        keep = ("'" if 'EE' not in key else "'Ec") + 'G' * has_eras
        shapes[key] = re.sub(r"'[^']*'|G+|E+|c+", lambda m: m[0] if m[0][0] in keep else m[0][0], pattern)
    # Between two days, between longer parts, between a date with a time and another, and between two times.
    ends = formats['intervalFormats']
    whole = re.sub('{.}', 'd', ends['intervalFormatFallback'])
    for i, pattern in enumerate((ends['d']['d'], ends['yMMMd']['y'], whole, ends['Hm']['H'])): words[f'dash{i}'] = dash(pattern)
    # What only the second time has behind it: `9:07–15:30 Uhr`.
    parts = split(ends['Hm']['H'])
    letter, behind = parts[-1]
    if not letter and sum(behind in text for letter, text in parts if not letter) == 1: words['dash3'] += ';' + plain(behind)
    words['join'] = plain(clocks['dateTimeFormats']['medium']).replace('{0}', '0').replace('{1}', '1')
    # Nothing where the pattern for the same fields says it already.
    for i, key in enumerate(('yMMMMEEEEd', 'yMMMMd', 'yMMMd')):
        if shapes.get(key) == words[f'date{i}']: words[f'date{i}'] = ''
    # With a time zone, people ask for what the style shows.
    long = quoted(calendar['timeFormats']['long'])
    letters = {letter for letter, _ in split(long)}
    if 'B' not in letters: shapes['hmsv' if letters & set('hK') else 'Hmsv'] = long.replace('z', 'v')
    for field, item in zip('GyMEdhmsv', 'Era Year Month Day-Of-Week Day Hour Minute Second Timezone'.split()):
        words['+' + field] = re.sub(r'[{}]', '', formats['appendItems'][item])

def dash(pattern):
    """What stands between the two ends of a range."""
    parts = split(pattern)
    again = next((i for i, part in enumerate(parts) if i and part[0] == parts[0][0]), None)
    # Some say the era or the year only once.
    if again is None: return plain(re.search(r'\s*[–～~至-]\s*', pattern)[0])
    between = plain(parts[again - 1][1])
    found = re.search(r'\s*[–～~至-]\s*$', between)
    return found[0] if found else re.sub(r'^\S+', '', between)

def relative(words, fields):
    """Lists of the units, for three widths: `in` and `ago` have what a time in the future and in the past looks like,
    with `*` where the counted unit goes, and then the units. Empty is what equals the next wider width, or `in`."""
    words['fields'] = ','.join(fields[u]['displayName'] for u in ('month', 'day', 'hour', 'minute', 'second'))
    last = dict.fromkeys(('near', 'in', 'ago'), [''] * 9)
    def put(key, i, list, others): words[f'{key}{i}'] = ';'.join('' if x == y else x for x, y in zip(list, others))
    for i, width in enumerate(('', '-short', '-narrow')):
        units = [fields[u + width] for u in UNITS]
        near = [','.join(u.get(f'relative-type-{n}', '') for n in (-1, 0, 1, -2, 2)) for u in units]
        shown = {'near': [x.strip(',') for x in near]}
        put('near', i, shown['near'], last['near'])
        for key, time in (('in', 'future'), ('ago', 'past')):
            forms = [{k.split('-')[-1]: v.replace('{0}', '0') for k, v in u['relativeTime-type-' + time].items()} for u in units]
            every, choices = [v for f in forms for v in f.values()], []
            before = os.path.commonprefix(every)
            behind = os.path.commonprefix([v[len(before):][::-1] for v in every])[::-1]
            # Whole words are more often the same for both times.
            for end in behind, re.sub('^[^ ]*', '', behind):
                inner = lambda f: {k: v[len(before):len(v) - len(end)] for k, v in f.items()}
                cut = [f'{before}*{end}'] + [','.join(shortest(inner(f))) for f in forms]
                put(key, i, cut, last[key] if key == 'in' else [last[key][0]] + shown['in'][1:])
                choices.append((len(words[f'{key}{i}']), words[f'{key}{i}'], cut))
            _, words[f'{key}{i}'], shown[key] = min(choices)
        last = shown

def lists(words, tag):
    for key, kind in (('and', 'standard'), ('or', 'or'), ('unit', 'unit')):
        for i, width in enumerate(('', '-short', '-narrow')):
            p = main(tag, 'misc', 'listPatterns')[f'listPattern-type-{kind}{width}']
            p = {k: re.fullmatch(r'\{0\}(.*)\{1\}', v)[1] for k, v in p.items()}
            assert p['start'] == p['middle']
            words[f'{key}{i}'] = p['end'] if p['middle'] == ', ' and p['2'] == p['end'] else ';'.join((p['end'], p['middle'], p['2']))

def counted(words, tag):
    """What a number of years, months and so on looks like, for three widths. Empty is what equals the next wider width."""
    units, before = main(tag, 'units', 'units'), [''] * len(COUNTED)
    for i, width in enumerate(('long', 'short', 'narrow')):
        entries = [units[width]['duration-' + u] for u in COUNTED]
        shown = [','.join(shortest({k.split('-')[-1]: v.replace('{0}', '0') for k, v in x.items() if k.startswith('unitPattern-count-') and '-case-' not in k})) for x in entries]
        words[f'count{i}'] = ';'.join('' if x == y else x for x, y in zip(shown, before))
        before = shown

def zones(words, tag):
    """How far a time zone is from UTC, if that isn't as in English, and the short names. `US`, `EU` and `GMT` stand for the usual ones there."""
    names = main(tag, 'dates', 'timeZoneNames')['timeZoneNames']
    shape = f"{names['gmtFormat'].replace('{0}', '0')};{names['hourFormat']}"
    words['gmt'] = '' if shape == 'GMT0;+HH:mm;-HH:mm' else shape
    short = {ZONES[k]: v['short'] for k, v in names.get('metazone', {}).items() if k in ZONES and 'standard' in v.get('short', {})}
    own = {k: '/'.join(dict.fromkeys((v['standard'], v.get('daylight', v['standard'])))) for k, v in short.items() if '∅' not in v['standard']}
    out = ['US'] if own.get('Eastern') == 'EST/EDT' else []
    if out: own = {k: v for k, v in own.items() if k in EUROPEAN or k not in list(ZONES.values())[3:9]}
    if EUROPEAN.items() <= own.items():
        out.append('EU')
        own = {k: v for k, v in own.items() if k not in EUROPEAN}
    if names['metazone'].get('GMT', {}).get('short', {}).get('standard') == 'GMT': out.append('GMT')
    words['zones'] = ','.join(out + [f'{k}={v}' for k, v in own.items()])

def can_be(language, kind, digits):
    """Whether some number with so many digits before the point is of this kind."""
    examples = samples[language].get(f'pluralRule-count-{kind}', '').partition('@')[2]
    return kind == 'other' or any(len(n) == digits for n in re.findall(r'(?<![\d.])\d+', examples))

def compact(formats, language):
    """From which power of ten on a name is used, what it counts in if that is another one, and its forms, with `0` for the
    number: `3=0 tn;6=0 mn`."""
    out, last = [], None
    for power in range(3, 15):
        # Swahili has another one for numbers below zero.
        forms = {k.split('-count-')[1]: v.replace("'", '').split(';')[0] for k, v in formats.items() if k.startswith(str(10 ** power) + '-')}
        zeros = re.search('0+', forms['other'])[0]
        forms = {k: re.sub('0+', '0', v) for k, v in forms.items()}
        if forms['other'] == '0':
            assert not last
            continue
        # The same name as for the last power, in all forms that a number of this size can have.
        usable = lambda forms: {k: forms.get(k, forms['other']) for k in PLURALS if k != '1' and can_be(language, k, len(zeros))}
        unit = power - len(zeros) + 1
        if last and last[0] == unit and usable(last[1]) == usable(forms) and '1' not in forms: continue
        last = unit, forms
        out.append((str(power) if unit == power else f'{power}/{unit}') + '=' + ','.join(shortest(forms)))
    return ';'.join(out)

def main(tag, package, name):
    x = load(f'cldr-{package}-full/main/{tag}/{name}.json')['main'][tag]
    return next(v for k, v in x.items() if k != 'identity')

parents = supplement('parentLocales')['parentLocales']['parentLocale']
# `hu-Latn-HU` for `hu`.
likely = supplement('likelySubtags')['likelySubtags']
# Prices in money that ended lately, such as the Bulgarian lev, are still around.
in_use = {code for region in supplement('currencyData')['currencyData']['region'].values() for entry in region
          for code, x in entry.items() if x.get('_to', '9') > '2023' and '_tender' not in x}

def symbols(tag):
    """What currencies are called. Ukrainians write `грн`."""
    entries = main(tag, 'numbers', 'currencies')['currencies']
    return {c: x.get('symbol-alt-variant' if c == 'UAH' else 'symbol', x.get('symbol', c)) for c, x in entries.items() if c in in_use}

def numbers(words, tag):
    """Under `number` the signs, and under `amount` what a percentage and money below zero look like, also for accountants.
    Digits other than Latin ones can have their own."""
    x = main(tag, 'numbers', 'numbers')
    own = words['numbering'] = x['defaultNumberingSystem']
    digits = re.compile('[#0][#,.0]*')
    def below(pattern):
        above, _, under = (digits.sub('0', p) for p in pattern.partition(';'))
        # `±` is a space unless there is a sign.
        return under.replace('-', '±') if under and above == under.replace('-', '\xa0') else under or '-' + above
    for system in ('latn', x['otherNumberingSystems']['native']):
        if f'symbols-numberSystem-{system}' not in x: continue
        end = '' if system == 'latn' else '-' + system
        s, money = x[f'symbols-numberSystem-{system}'], x[f'currencyFormats-numberSystem-{system}']
        shape = x[f'decimalFormats-numberSystem-{system}']['standard']
        signs = ';'.join([
            s['decimal'], s['group'], x['minimumGroupingDigits'] + 'i' * ('##,##0' in shape), s['minusSign'], s['plusSign'], s['percentSign'],
            s['nan'], s['exponential'], s['approximatelySign'], x[f'miscPatterns-numberSystem-{system}']['range'][3:-3],
            s.get('currencyDecimal', s['decimal']), s.get('currencyGroup', s['group'])])
        amount = ';'.join(below(p) for p in (x[f'percentFormats-numberSystem-{system}']['standard'], money['standard'], money['accounting']))
        if system in ('latn', own) or signs != words['number']: words['number' + end] = signs
        if system in ('latn', own) or amount != words['amount']: words['amount' + end] = amount
    for i, width in enumerate(('long', 'short')):
        words[f'compact{i}'] = compact(x[f'decimalFormats-numberSystem-{own}'][width]['decimalFormat'], tag.split('-')[0])
    # Symbols that differ from those of the parent, or after `*` those that aren't the code itself.
    money, above = symbols(tag), symbols(parents.get(tag, tag.rpartition('-')[0]).replace('und', '') or 'en')
    lists = ['*'] + [f'{c}={s}' for c, s in money.items() if s != c], [f'{c}={s}' for c, s in money.items() if s != above[c]]
    words['money'] = min((','.join(x) for x in lists), key=len)

def read_other(tag, name):
    """The words of a language for another calendar."""
    words, shapes = {}, {}
    calendar = main(tag, f'cal-{name}', f'ca-{name}')['calendars'][name]
    # Of the eras of Japan only those since 1868. The Chinese calendar has none.
    eras = calendar.get('eras', {'eraAbbr': {'0': ''}, 'eraNames': {'0': ''}, 'eraNarrow': {'0': ''}})
    names(words, {**calendar, 'eras': {k: {str(i): x for i, x in enumerate([x for n, x in v.items() if '-alt' not in n][-5:])} for k, v in eras.items()}})
    gregorian = main(tag, 'dates', 'ca-gregorian')['calendars']['gregorian']
    clock(words, tag, gregorian)
    # Chrome joins date and time as in the usual calendar, whatever this one says.
    patterns(words, shapes, calendar, gregorian, True)
    if 'monthPatterns' in calendar: words['leap'] = calendar['monthPatterns']['format']['abbreviated']['leap'].replace('{0}', '0')
    if 'cyclicNameSets' in calendar:
        # Each of the sixty names is one of ten and one of twelve.
        years = [calendar['cyclicNameSets']['years']['format']['abbreviated'][str(i + 1)].replace('\xa0', ' ') for i in range(60)]
        between = next((c for c in '- ' if c in years[0]), '')
        halves = [y.split(between) if between else (y[0], y[1:]) for y in years]
        words['U'] = ';'.join((','.join(h[0] for h in halves[:10]), ','.join(h[1] for h in halves[:12]), between))
        assert all(h[0] == halves[i % 10][0] and h[1] == halves[i % 12][1] for i, h in enumerate(halves))
    return shapes, words

def read(tag, own_calendar):
    language, words, shapes = tag.split('-')[0], {}, {}
    name = CALENDARS.get(language, 'gregorian') if own_calendar else 'gregorian'
    gregorian = main(tag, 'dates', 'ca-gregorian')['calendars']['gregorian']
    calendar = gregorian if name == 'gregorian' else main(tag, f'cal-{name}', f'ca-{name}')['calendars'][name]
    names(words, calendar)
    clock(words, tag, gregorian)
    patterns(words, shapes, calendar, gregorian)
    relative(words, main(tag, 'dates', 'dateFields')['fields'])
    # The rest of English is in the code.
    if language == 'en': return shapes, {k: v for k, v in words.items() if not re.match('near|in|ago', k)}
    lists(words, tag)
    counted(words, tag)
    zones(words, tag)
    numbers(words, tag)
    words['calendar'] = name.replace('gregorian', 'gregory')
    return shapes, words

# --- What things are called ------------------------------------------------------------------------
def regions():
    """Those with an English name."""
    with open(os.path.join(os.path.dirname(os.path.abspath(__file__)), '../engine/js/display_names.blood'), encoding='utf-8') as f: text = f.read()
    return re.findall(r'([A-Z\d]+):', re.search(r'REGION_NAMES: str = """(.*?)"""', text, re.S)[1])

def forms_of(entry, start): return {k[len(start):]: v for k, v in entry.items() if k.startswith(start) and '-case-' not in k}

def zone_labels(homes):
    """CLDR's names for the zones of some places and for `LONG_ZONES`, and how `engine/js/zone.blood` calls them."""
    kinds = {}
    def walk(entry, name):
        if isinstance(entry, list): kinds[name] = entry[-1]['usesMetazone']['_mzone']
        else: [walk(x, f'{name}/{k}'.strip('/')) for k, x in entry.items()]
    walk(supplement('metaZones')['metaZones']['metazoneInfo']['timezone'], '')
    known = load('cldr-bcp47/bcp47/timezone.json')['keyword']['u']['tz']
    here = {kinds.get(name) for code, x in known.items() if isinstance(x, dict) and code.replace('jeruslm', 'il')[:2].upper() in homes for name in x.get('_alias', '').split()}
    english = main('en', 'dates', 'timeZoneNames')['timeZoneNames']['metazone']
    names = {k: x['long'] for k, x in english.items() if 'long' in x}
    return {k: names[k]['standard'].removesuffix(' Standard Time') if 'daylight' in names[k] else names[k]['standard'] for k in [*LONG_ZONES, *sorted(here - {None, *LONG_ZONES})] if k in names}

def called(tag):
    """Names by what they are for, see `language.blood`."""
    out, places = {}, main(tag, 'localenames', 'territories')['territories']
    languages, scripts = main(tag, 'localenames', 'languages')['languages'], main(tag, 'localenames', 'scripts')['scripts']
    # Of these Chrome takes the short name, and here the one with both.
    for c in ('HK', 'MO', 'PS'): places[c] = places.pop(f'{c}-alt-short', places[c])
    places['FK'] = places.get('FK-alt-variant', places['FK'])
    for codes, table in ((regions(), places), (SPOKEN, languages), (WRITTEN, scripts)):
        for c in codes:
            if c in table: out[c] = ';'.join(dict.fromkeys((table[c], table.get(f'{c}-alt-short', table[c]))))
    shape = main(tag, 'localenames', 'localeDisplayNames')['localeDisplayPattern']
    out['()'] = re.sub('[{}]', '', shape['localePattern']) + ';' + shape['localeSeparator'][3:-3]
    # Of the place that the tag names, or of all where the language is at home.
    paid = supplement('currencyData')['currencyData']['region']
    homes = {tag.split('-')[-1]} if tag.split('-')[-1] in paid else {t.split('-')[-1] for t in [*tags, likely[tag.split('-')[0]], likely.get(tag, tag)] if t.split('-')[0] == tag.split('-')[0]}
    here = {code for t in homes for entry in paid.get(t, []) for code, x in entry.items() if '_to' not in x and '_tender' not in x}
    money = main(tag, 'numbers', 'currencies')['currencies']
    for c in sorted({*MONEY, *here}):
        name, counted = money.get(c, {}).get('displayName', c), forms_of(money.get(c, {}), 'displayName-count-')
        if name == c: continue
        forms = ','.join(shortest(counted)) if counted else name
        # What it is called is mostly the form for one of it.
        out[c] = forms if name == counted.get('one', counted.get('other', name)) else f'{name};{forms}'
    x = main(tag, 'numbers', 'numbers')
    out['¤'] = ','.join(shortest({k: re.sub('[{}]', '', v) for k, v in forms_of(x[f"currencyFormats-numberSystem-{x['defaultNumberingSystem']}"], 'unitPattern-count-').items()}))
    units = main(tag, 'units', 'units')
    for i, (width, names) in enumerate((('long', LONG_UNITS), ('short', SHORT_UNITS), ('narrow', SHORT_UNITS))):
        entries = {k.partition('-')[2]: v for k, v in units[width].items()}
        # Where it is a sign, `amount` has the pattern.
        for u in names:
            if i == 0 or u != 'percent': out[f'{i}{u}'] = ','.join(shortest({k: v.replace('{0}', '0') for k, v in forms_of(entries[u], 'unitPattern-count-').items()}))
    zones = main(tag, 'dates', 'timeZoneNames')['timeZoneNames']
    for k, name in zone_labels(homes).items():
        long = zones.get('metazone', {}).get(k, {}).get('long')
        if long: out[name] = ';'.join((long['standard'], long['daylight'], long.get('generic', long['standard']))) if 'daylight' in long else long['standard']
    # Only the summer there has a name of its own.
    summer = zones['zone'].get('Europe', {}).get('London', {}).get('long', {}).get('daylight')
    if summer: out['British'] = f';{summer}'
    utc = zones['zone']['Etc'].get('UTC', {}).get('long', {}).get('standard')
    if utc: out['Coordinated Universal Time'] = utc
    fields = main(tag, 'dates', 'dateFields')['fields']
    for name, field in PARTS.items():
        wide = [fields[field + width]['displayName'] for width in ('', '-short', '-narrow')]
        while len(wide) > 1 and wide[-1] == wide[-2]: wide.pop()
        out['-' + name] = ';'.join(wide)
    return out

# --- Leaving out what is already there -------------------------------------------------------------
known = load('cldr-core/availableLocales.json')['availableLocales']['full']
tags = [t for t in known if t.split('-')[0] in LANGUAGES and t not in LEFT_OUT]
# Only dates and times: names, numbers and all else are in the code.
ENGLISH = [t for t in known if re.fullmatch(r'en(-[A-Z]{2}|-\d+)?', t)]
def usual(tag): return tag.replace('sr-Cyrl', 'sr').replace('zh-Hans', 'zh')
def parent(tag): return usual(parents.get(tag, tag.rpartition('-')[0]).replace('und', ''))
def line(tag): return [parent(tag)] + (line(parent(tag)) if parent(tag) else [])

def next_key(key):
    """Where the reader goes on when nothing is written under `key`."""
    if key[0] in 'Lc' and set(key) == {key[0]}: return key.replace('L', 'M').replace('c', 'E')
    if key[0] in 'MEGB' and set(key) == {key[0]}: return key[0] * {'M': 3, 'E': 3}.get(key[0], 1) if len(key) > 3 else None
    if key[-1] in '123' and key[:-1] not in ('date', 'time'): return key[:-1] + str(int(key[-1]) - 1)

def look(chain, key):
    while key:
        for row in chain:
            if key in row: return row[key]
        key = next_key(key)

def pruned(words, chain):
    """What a row has to say itself. Money isn't looked up in a single row."""
    row, steps = {}, lambda k: 0 if k is None else 1 + steps(next_key(k))
    for key in sorted(words, key=steps):
        if (words[key] if key == 'money' else look([row] + chain, key) != words[key]): row[key] = words[key]
    return row

def widths(key): return {m[0][0]: len(m[0]) for m in re.finditer(r'(.)\1*', key)}
def is_name(field, n): return field in 'EGB' or field == 'M' and n > 2
def rank(field, n): return 100 + {4: 3, 5: 0}.get(n, 2) if is_name(field, n) else n

def also(key, want):
    """An era can follow a year, and a time zone the hour, where no pattern has them."""
    return {f for f, after in (('G', 'y'), ('v', 'hH')) if f in want and f not in key and set(after) & set(key)}

def closest(shapes, want):
    """The key with the most of the fields, then the closest widths. As `pattern_distance` has it."""
    def cost(key):
        more, had = also(key, want), widths(key)
        far = sum(abs(rank(f, n) - rank(f, want[f])) for f, n in had.items()) + 50 * len(more)
        return len(want) - len(had) - len(more), far, FIELDS.index(key[0]), -len(key)
    return min((k for k in shapes if set(k) <= set(want)), key=cost, default=None)

def fitted(shapes, want):
    """The pattern the reader finds for these fields, with the widths that are wanted. None if it had to append some."""
    key = closest(shapes, want)
    if not key or set(want) - set(key) - also(key, want): return
    had, out = widths(key), ''
    for letter, run in split(shapes[key]):
        field = letter.replace('L', 'M').replace('c', 'E')
        if letter and field in 'GyMEd' and field in had and want[field] != had[field]:
            # A number never becomes a name, nor a name a number.
            if is_name(field, len(run)) == is_name(field, want[field]) == is_name(field, had[field]): run = letter * want[field]
        out += run if letter or not re.search('[a-zA-Z]', run) else f"'{run}'"
    return out + ''.join(' ' + f for f in sorted(also(key, want)))

def variants(key):
    """The widths of a key, and the others that scripts can ask for with the same kind of month."""
    had = widths(key)
    other = {'M': (3, 4, 5) if had.get('M', 0) > 2 else (1, 2), 'd': (1, 2), 'E': (3, 4)}
    either = [f for f in other if f in had]
    return [had] + [{**had, **dict(zip(either, w))} for w in itertools.product(*(other[f] for f in either))]

full = {usual(t): read(t, True) for t in [*tags, *ENGLISH]}
for t in CALENDARS: full[t + '-gregory'] = read(t, False)
tops = [t for t in full if not parent(t) and t != 'en']
def common(part):
    """What most languages say, for those things that all of them say and that nothing else can stand for."""
    root = {}
    for key in full['sv'][part]:
        if next_key(key) or key == 'money' if part else set(key) & set('Gv') and key not in ('G', 'Gy', 'v'): continue
        if not all(key in full[t][part] for t in tops): continue
        value, n = collections.Counter(full[t][part][key] for t in tops).most_common(1)[0]
        if n > 2: root[key] = value
    return root
rows = {'': (common(0), common(1))}
# What an inner row leaves out of the names is as in the one it goes on with, and at the end as in English.
all_names, own_names = {usual(t): called(t) for t in ['en', *tags]}, {'': {}}
def row(chain, shapes, words):
    """What a language says itself that goes on with those in `chain`."""
    given, above, own, n = shapes, {k: v for c in reversed(chain) for k, v in rows[c][0].items()}, {}, -1
    # What only the parent has would show here too, so it gets what this one shows without it.
    for key in sorted(set(above) - set(shapes)): shapes = {**shapes, key: fitted(given, widths(key)) or above[key]}
    want = {key: [fitted(given, w) for w in variants(key)] for key in shapes}
    while n < len(own):
        # What is put in can change what others get.
        n = len(own)
        for key in sorted(shapes, key=lambda k: (len(set(k)), len(k))):
            if [fitted({**above, **own}, w) for w in variants(key)] != want[key]: own[key] = shapes[key]
    return own, pruned(words, [rows[c][1] for c in chain])

for t in sorted(full, key=lambda t: (t in ENGLISH, len(line(t)), t)):
    chain = line(t)
    rows[t] = row(chain, *full[t])
    said = dict(all_names['en'])
    for c in reversed(chain): said.update(own_names[c])
    own_names[t] = {k: v for k, v in all_names.get(t, {}).items() if said.get(k) != v}
    if not any(rows[t]) and not own_names[t] and parent(t) == t.split('-')[0]: del rows[t]
ups = {t: parent(t) for t in rows}

# The rows of other calendars go on with that of the language, or with another of these if that is shorter.
for name, spoken in OTHERS.items():
    for t in spoken.split():
        home, others = [t, *line(t)] if t in rows else [''], [x for x in ups if x.rpartition('-')[2] in OTHERS and x.startswith('en-' if t[:2] == 'en' else t + '-')]
        def up(tag): return [tag] + (up(ups[tag]) if tag else [])
        read_words = read_other(t, name)
        best = min((up(x) for x in [home[0], *others]), key=lambda c: len(str(row(c, *read_words))))
        rows[f'{t}-{name}'], ups[f'{t}-{name}'], own_names[f'{t}-{name}'] = row(best, *read_words), best[0], {}

# --- Writing --------------------------------------------------------------------------------------
def literal(entries):
    text = ''.join(f'|{k}:{v}' for k, v in entries.items()) + '|'
    assert not any(c in k + v for k, v in entries.items() for c in '|\\')
    text = re.sub('[\xa0\u061c\u2000-\u200f\u2028-\u202f\u2060-\u206f]', lambda m: '\\u{%X}' % ord(m[0]), text)
    return '"' + text.replace('$', '$$').replace('"', '\\"') + '"'

version = load('cldr-core/package.json')['version']
order = list(rows)
print(f'''/// CLDR {version} from Unicode, made by tools/languages.py: don't edit. `language.blood` says how to read it.
namespace js

priv const LANGUAGES: [(str, u64, str, str, str); {len(rows)}] = [''')
for tag in order: print(f'    ("{tag}", {order.index(ups[tag])}, {literal(rows[tag][0])}, {literal(rows[tag][1])}, {literal(own_names[tag])}),')
print(']')
