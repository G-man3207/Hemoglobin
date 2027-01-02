#!/bin/bash
mkdir -p out; sw_vers | tail -2; chmod +x hemo; ./hemo --version; G='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'; P=$PWD/.github/probe
swiftc -O -o /tmp/fontfiles $P/fontfiles.swift 2>&1 | grep error; /tmp/fontfiles > out/fontfiles.txt 2>&1
grep '^/' out/fontfiles.txt | cut -d'|' -f3- | tr ',' '\n' | sed 's/^ *//; s/\/.*//' | grep -v '^\.' | sort -u > out/names.txt; wc -l < out/names.txt
swiftc -O -o /tmp/ctwidths $P/ctwidths.swift 2>&1 | grep error; /tmp/ctwidths > out/coretext.txt 2>&1; wc -l < out/coretext.txt; S=/System/Library/Fonts/Supplemental
python3 $P/fontdump.py "$S/Hoefler Text Ornaments.ttf" "$S/Hoefler Text.ttc" /System/Library/Fonts/GeezaPro.ttc "$S"/{Papyrus,Skia,Apple\ Chancery,InaiMathi,GujaratiMT,Gurmukhi,Optima,Didot,AppleGothic,Kefa,KefaIII,NewPeninimMT,PTSans,Futura}.tt[fc] > out/dump.txt 2>&1; ls "$S" | wc -l; [ -n "$ONLY" ] && exit 0
python3 - <<'Y'
import subprocess, urllib.parse, os
names = [l.strip() for l in open('out/names.txt') if l.strip()]; page = 'file://' + os.getcwd() + '/.github/probe/px-families.html#'; G = '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'
def rows(t): return {l.split('|')[0]: l.strip().split('|')[1:] for l in t.replace('&amp;', '&').split('\n') if l.count('|') == 6 and '/' in l}
a, b = {}, {}
for i in range(0, len(names), 12):
    u = page + urllib.parse.quote('|'.join(names[i:i + 12]))
    t = subprocess.run([G, '--headless=new', '--user-data-dir=/tmp/c-fam', '--virtual-time-budget=9000', '--dump-dom', u], capture_output=True, text=True, timeout=90).stdout; a.update(rows(t.split('<pre id="out">')[-1].split('</pre>')[0]))
    subprocess.run(['./hemo', 'open', 'about:blank'], capture_output=True); subprocess.run(['./hemo', 'open', u], capture_output=True, timeout=90); subprocess.run(['sleep', '1.5']); t = subprocess.run(['./hemo', 'text'], capture_output=True, text=True, timeout=60).stdout; b.update(rows(t.replace('ready', '', 1)))
open('out/chrome.txt', 'w').write('\n'.join(k + '|' + '|'.join(v) for k, v in a.items())); open('out/ours.txt', 'w').write('\n'.join(k + '|' + '|'.join(v) for k, v in b.items()))
none = b.get('No Such Font'); menlo = b.get('Menlo'); print(len(a), 'of Chrome,', len(b), 'of ours')
gone, wide, high, fine = [], [], [], 0; near = lambda x, y, k: abs(float(x.split('/')[k]) - float(y.split('/')[k])) <= (0.12 if k == 0 else 0.01)
for f in a:
    x, y = a[f], b.get(f)
    if not y: print('  no line of ours for', f); continue
    if y == menlo and x != a.get('Menlo'): gone.append(f); continue
    w = [s for s, p, q in zip(('regular', 'bold', 'italic', 'light', 'medium', 'black'), x, y) if not near(p, q, 0)]; h = [(p, q) for p, q in zip(x, y) if not (near(p, q, 1) and near(p, q, 2))]
    if w: wide.append(f"{f} ({', '.join(w)}: {x[('regular', 'bold', 'italic', 'light', 'medium', 'black').index(w[0])]} -> {y[('regular', 'bold', 'italic', 'light', 'medium', 'black').index(w[0])]})")
    if h: high.append(f'{f} ({h[0][0]} -> {h[0][1]})')
    if not w and not h: fine += 1
print(f'the same: {fine}'); print(f'not found by ours ({len(gone)}):', ', '.join(gone)); print(f'other widths ({len(wide)}):'); [print('  ', w) for w in wide]; print(f'other lines ({len(high)}):', '; '.join(high))
Y
true
