#!/bin/bash
. .github/mac-tools.sh; set +u; cp .github/probe/macfields.html site/; cat > /tmp/fam.swift <<'S'
import Cocoa
print("window.MORE = \(String(data: try! JSONSerialization.data(withJSONObject: NSFontManager.shared.availableFontFamilies.filter { !$0.hasPrefix(".") }), encoding: .utf8)!)")
S
swiftc -o /tmp/fam /tmp/fam.swift 2>&1 | grep error; /tmp/fam > site/families.js; echo "$(grep -o '","' site/families.js | wc -l) families"
make_app; U=http://127.0.0.1:8765/macfields.html; C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'
out/Hemoglobin.app/Contents/MacOS/hemo --session f --once open $U then wait 1500 then eval "window.OUT" 2>/dev/null | sed 's/\\n/\n/g; s/^"//; s/"$//' > out/fields-ours.txt
perl -e 'alarm 60; exec @ARGV' "$C" --headless=new --user-data-dir=/tmp/cf --no-first-run --virtual-time-budget=4000 --dump-dom $U 2>/dev/null | sed -n '/<pre>/,/<\/pre>/p' | sed 's/.*<pre>//; s/<\/pre>.*//' > out/fields-chrome.txt
wc -l out/fields-*.txt; echo '--- those that differ by more than a pixel at 14 px or five at 100: font, ours, Chrome'; python3 - <<'P'
a, b = ({l.split(' | ')[0]: l.split(' | ')[1].strip() for l in open(f'out/fields-{x}.txt') if ' | ' in l} for x in ('ours', 'chrome')); same = 0
for k in b:
    x, y = a.get(k, 'missing'), b[k]
    try: d = [abs(float(p) - float(q)) for p, q in zip(x.split(), y.split())]; far = any(v > (5 if i < 5 else 1) for i, v in enumerate(d))
    except ValueError: far = x != y
    if far: print(f'  {k}\n    ours   {x}\n    chrome {y}')
    else: same += 1
print(f'  {same} of {len(b)} are the same')
import math
zeros, neither, follow = [], [], 0
for k, y in b.items():
    try: v = [float(z) for z in y.split()]; f20, f5, area, zero, x = v[:5]
    except ValueError: continue
    a1, a0 = (max(w, math.floor(w + .5)) for w in (x, zero)); up = lambda w: math.ceil(w - 1e-3)
    if abs(up(20 * a1) - area) <= 1 and f20 > area: follow += 1
    elif abs(up(20 * a0) - area) <= 1 and f20 == area: zeros.append(k)
    else: neither.append(f'{k} ({y})')
print(f'Chrome: {follow} go by the x, by the zero: {zeros}'); print('  neither:', *neither, sep='\n    ')
P
true
