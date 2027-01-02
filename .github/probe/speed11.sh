#!/bin/bash
. .github/mac-tools.sh; set +u; H="$HOME/Library/Application Support/hemo"; l=${LEFT:-old}; r=${RIGHT:-trial}; sysctl -n machdep.cpu.brand_string hw.ncpu | tr '\n' ' '; echo
for w in left right; do z=$l; [ $w = right ] && z=$r; rm -rf /tmp/s-$w; mkdir /tmp/s-$w; ditto -xk /tmp/$z.zip /tmp/s-$w; echo "  $w is $z, $(/tmp/s-$w/Hemoglobin.app/Contents/MacOS/hemo --version)"; done
cat > /tmp/speed11.py <<'PY'
import json, os, random, statistics as st, subprocess as sp, sys, time
pairs, n = int(os.environ.get('PAIRS', 60)), os.environ.get('N', '1'); d, began = [], time.time(); most = float(os.environ.get('MOST', 900)) - 120
ASK = 'JSON.stringify(Object.fromEntries(Object.entries(benchmarkClient.metrics).filter(x => !x[0].startsWith("Iteration") && !x[0].includes("/")).map(x => [x[0], x[1].mean])))'
def one(w, k):
    out = sp.run([f'/tmp/s-{w}/Hemoglobin.app/Contents/MacOS/hemo', '--session', f'{w}{k}', '--once', 'open', f'https://browserbench.org/Speedometer3.1/?iterationCount={n}&startAutomatically', 'then', 'wait', 'script=benchmarkClient._hasResults', '200000', 'then', 'eval', ASK], capture_output=True, text=True, timeout=260).stdout
    i = out.rfind('"{'); return json.loads(json.loads(out[i:out.rfind('}"') + 2])) if i >= 0 else None
for k in range(pairs):
    if time.time() - began > most: break
    p = {}
    for w in (('left', 'right') if k % 2 else ('right', 'left')):
        try: p[w] = one(w, k)
        except Exception as e: print('  no result', k, w, repr(e)[:200], flush=True)
    if p.get('left') and p.get('right'): d.append(p)
json.dump(d, open('out/speed11.json', 'w')); r = random.Random(1)
def line(name, q, better):
    m = st.median(q); b = sorted(st.median(r.choices(q, k=len(q))) for _ in range(4000)); print(f'  {name:42s} {(m - 1) * 100:+5.1f} % ({(b[100] - 1) * 100:+.1f} to {(b[3900] - 1) * 100:+.1f}), the best of each {(better(p["right"][name] for p in d) / better(p["left"][name] for p in d) - 1) * 100:+5.1f} %')
print(f'  {len(d)} pairs in {(time.time() - began) / 60:.0f} minutes. Right beside left, the middle of all pairs (95 of 100 lie within); for Score more is better, for the rest less')
for name in ['Score', 'Geomean'] + [k for k in d[0]['left'] if k not in ('Score', 'Geomean')]:
    if all(p['left'].get(name) and p['right'].get(name) for p in d): line(name, [p['right'][name] / p['left'][name] for p in d], max if name == 'Score' else min)
print('  scores, left | right:', ', '.join(f"{p['left']['Score']:.1f} | {p['right']['Score']:.1f}" for p in d))
PY
python3 -u /tmp/speed11.py; rm -rf /tmp/s-left /tmp/s-right "$H"; true
