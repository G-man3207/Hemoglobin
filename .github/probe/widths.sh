#!/bin/bash
mkdir -p out; sw_vers; chmod +x hemo; ./hemo --version; ./hemo resize 1280x800@1 > /dev/null; G='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'
for p in widths scripts; do F="file://$PWD/.github/probe/px-$p.html"
  "$G" --headless=new --user-data-dir=/tmp/c-$p --virtual-time-budget=20000 --dump-dom "$F" 2>/dev/null | sed 's/<\/pre>.*//; s/.*<pre[^>]*>//' | sed 's/&amp;/\&/g' | grep '|' > out/chrome-$p.txt
  ./hemo open "$F" > /dev/null; sleep 2; ./hemo text | sed 's/^ready//' | grep '|' > out/ours-$p.txt; wc -l out/*-$p.txt | head -2
done
python3 - <<'Y'
for p in ('widths', 'scripts'):
    a = [l.strip().split('|') for l in open(f'out/chrome-{p}.txt')]; b = {tuple(x[:3] if len(x) > 4 else x[:1]): x for x in (l.strip().split('|') for l in open(f'out/ours-{p}.txt'))}
    n = bad = 0
    for x in a:
        k = tuple(x[:3] if len(x) > 4 else x[:1]); y = b.get(k)
        if not y: print('  not there:', k); continue
        o = len(k); n += 1; d = []
        for i in range(o, len(x)):
            u, v = (s.replace('high ', '') for s in (x[i], y[i] if i < len(y) else '0'))
            if abs(float(u) - float(v)) > max(0.6, 0.004 * float(u)) : d.append(f'{x[i]} -> {y[i] if i < len(y) else "?"}')
        if d: bad += 1; print('  ', ' '.join(k) + ':', ', '.join(d[:9]))
    print(f'{p}: {bad} of {n} rows differ')
Y
true
