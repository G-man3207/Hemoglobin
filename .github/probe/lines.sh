#!/bin/bash
mkdir -p out; sw_vers | tail -2; chmod +x hemo; ./hemo --version; G='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'; "$G" --version
P=$PWD/.github/probe
of_chrome() { "$G" --headless=new --user-data-dir=/tmp/c-$RANDOM --force-device-scale-factor=$2 --virtual-time-budget=20000 --dump-dom "file://$P/px-$1.html" 2>/dev/null | sed 's/<\/pre>.*//; s/.*<pre[^>]*>//' | sed 's/&amp;/\&/g' | grep '^[a-z].*|[0-9]' > out/chrome-$1-$2.txt; }
of_ours() { ./hemo resize 1280x800@$2 > /dev/null; ./hemo open "file://$P/px-$1.html" > /dev/null; sleep 2; ./hemo text | sed 's/^ready//' | grep '^[a-z].*|[0-9]' > out/ours-$1-$2.txt; }
for z in 1 2; do of_chrome lines $z; of_ours lines $z; done
swiftc -O -o /tmp/emoji $P/emoji.swift 2>&1 | grep error; perl -e 'alarm 90; exec @ARGV' /tmp/emoji $P/px-lines.html > out/apple.txt 2>&1; tail -3 out/apple.txt | cut -c1-200
swiftc -O -o /tmp/fontfiles $P/fontfiles.swift 2>&1 | grep error; /tmp/fontfiles > out/fontfiles.txt 2>&1
perl -e 'alarm 120; exec @ARGV' node $P/fallback.mjs > out/fallback.txt 2>&1; wc -l out/*.txt
python3 $P/sbix.py "$(grep -m1 'Apple Color Emoji' out/fontfiles.txt | cut -d' ' -f1-4 | sed 's/ |.*//')" > out/sbix.txt 2>&1; [ -s out/sbix.txt ] && head -3 out/sbix.txt | cut -c1-300
for z in 1 2; do "$G" --headless=new --user-data-dir=/tmp/c-east$z --force-device-scale-factor=$z --window-size=1280,1500 --hide-scrollbars --screenshot=$PWD/out/chrome-east-$z.png "file://$P/px-east.html" 2>/dev/null; ./hemo resize 1280x1500@$z > /dev/null; ./hemo open "file://$P/px-east.html" > /dev/null; sleep 3; ./hemo screenshot out/ours-east-$z.png > /dev/null; done
python3 - <<'Y'
def rows(f): return {l.split('|')[0]: l.strip().split('|')[1:] for l in open(f) if '|' in l}
sizes = [9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 24, 26, 28, 30, 32, 36, 40, 48, 64, 80, 100]
for z in (1, 2):
    a, b = rows(f'out/chrome-lines-{z}.txt'), rows(f'out/ours-lines-{z}.txt'); print(f'--- at {z}: {len(a)} rows of Chrome, {len(b)} of ours')
    for k in a:
        d = [f'{s}: {x} -> {y}' for s, x, y in zip(sizes, a[k], b.get(k, ['?'] * 30)) if x != y]
        if d: print(f'  {k}: {len(d)} differ, ' + ', '.join(d[:12]))
Y
true
