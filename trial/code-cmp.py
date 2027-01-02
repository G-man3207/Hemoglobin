#!/usr/bin/env python3
"""code-cmp.py SHOTS: what letters.py's page about code said in each build and in Chromium: in how many cases are all letters of one width, and where is width or height of a line another than in Chromium?"""
import html, json, pathlib, sys
def read(f):
    # Ours says the text of the page first, cut short, and then the answer to `eval` as a string of JSON. Chromium gives the page itself.
    t = f.read_text(errors='replace'); line = next((l for l in t.splitlines() if l.startswith('"CODE')), None); t = json.loads(line) if line else html.unescape(t)
    return json.loads(t[t.index('CODE[') + 4:t.index(']EDOC') + 1]) if ']EDOC' in t else None
D = pathlib.Path(sys.argv[1]); right = read(D / 'chromium-code.txt')
for f in sorted(D.glob('*-code.txt')):
    got = read(f)
    if not got: print(f'code, {f.stem[:-5]}: NOTHING SAID: {f.read_text(errors="replace")[:200]!r}'); continue
    bad = [f'{l} {n}' for l, n, i, m, h in got if abs(i - m) > .2]; print(f'code, {f.stem[:-5]}: {len(got) - len(bad)} of {len(got)} of one width' + (f'; NOT: {", ".join(bad[:12])}' if bad else ''))
    if right and f.stem != 'chromium-code':
        off = [f'{a[0]} {a[1]}: {a[3] / 10:.2f} wide {a[4]} high, there {b[3] / 10:.2f} and {b[4]}' for a, b in zip(got, right) if abs(a[3] - b[3]) > 1 or abs(a[4] - b[4]) > 1]; print(f'  other than Chromium in {len(off)}' + (': ' + ' | '.join(off[:8]) if off else ''))
