#!/bin/bash
. .github/mac-tools.sh; set +u; cp .github/probe/controls.html site/; defaults write -g AppleShowScrollBars WhenScrolling; make_app; U=http://127.0.0.1:8765/controls.html; C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'
H=out/Hemoglobin.app/Contents/MacOS/hemo; $H --session c resize 1200x900 > /dev/null; $H --session c open $U > /dev/null; sleep 2; for k in $(seq 0 40); do $H --session c eval "window.OUT.slice($((k * 3000)), $((k * 3000 + 3000)))" 2>/dev/null | python3 -c "import sys, json; t = sys.stdin.read().strip(); sys.stdout.write(json.loads(t) if t.startswith('\"') else '')"; done > out/controls-ours.txt; $H --session c quit > /dev/null 2>&1
perl -e 'alarm 60; exec @ARGV' "$C" --headless=new --user-data-dir=/tmp/cc --no-first-run --window-size=1200,900 --virtual-time-budget=4000 --dump-dom $U 2>/dev/null | python3 -c "import sys, html, re; m = re.search(r'<pre>(.*?)</pre>', sys.stdin.read(), re.S); print(html.unescape(m[1]) if m else '')" > out/controls-chrome.txt
wc -l out/controls-*.txt; python3 - <<'P'
a, b = ({l.split(' | ')[0]: l.split(' | ')[1].strip() for l in open(f'out/controls-{x}.txt') if ' | ' in l} for x in ('ours', 'chrome')); same = 0
for k in b:
    if a.get(k) == b[k]: same += 1; continue
    print(f'  {k}\n    ours   {a.get(k)}\n    chrome {b[k]}')
print(f'  {same} of {len(b)} are the same')
P
true
