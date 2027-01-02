#!/bin/bash
set +u; H="$HOME/Library/Application Support/hemo"; U=http://127.0.0.1:8765
python3 - <<'PY'
import os, re, urllib.request
get = lambda path: urllib.request.urlopen('https://docs.python.org/3/' + path, timeout=60).read()
os.makedirs('site/3/whatsnew', exist_ok=True); os.makedirs('site/3/_static', exist_ok=True)
page = get('whatsnew/changelog.html'); open('site/3/whatsnew/changelog.html', 'wb').write(page); print(f'  {len(page)} bytes')
for name in sorted(set(re.findall(r'(?:href|src)="\.\./_static/([\w.-]+)', page.decode()))):
    try: open('site/3/_static/' + name, 'wb').write(get('_static/' + name))
    except Exception as e: print(f'  {name}: {e}')
PY
cat > /tmp/long.py <<'PY'
import json, subprocess, sys, time
def go(app, url):
    p = subprocess.Popen([app, 'mcp'], stdin=subprocess.PIPE, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, text=True); n = 0
    def ask(method, params=None, answers=True):
        nonlocal n; m = {'jsonrpc': '2.0', 'method': method}
        if answers: n += 1; m['id'] = n
        if params is not None: m['params'] = params
        p.stdin.write(json.dumps(m) + '\n'); p.stdin.flush()
        while answers:
            a = json.loads(p.stdout.readline())
            if a.get('id') == n: return a
    ask('initialize', {'protocolVersion': '2025-06-18', 'capabilities': {}, 'clientInfo': {'name': 'a Mac', 'version': '1'}}); ask('notifications/initialized', answers=False); ask('tools/call', {'name': 'open', 'arguments': {'url': 'data:text/html,<p>Hello'}})
    t = time.time(); a = ask('tools/call', {'name': 'open', 'arguments': {'url': url}}); s = time.time() - t
    most = max((int(x.split()[0]) for x in subprocess.run(['ps', '-axo', 'rss,command'], capture_output=True, text=True).stdout.splitlines() if 'hemo --page' in x), default=0) / 1024
    p.stdin.close(); p.wait(20); return s, most, 'error' in a or a['result'].get('isError')
which, app, url, goes = sys.argv[1], sys.argv[2], sys.argv[3], int(sys.argv[4]); all = [go(app, url) for _ in range(goes)]
print(f'  {which}: ' + ', '.join(f'{s:.2f} s {m:.0f} MB' + (' WRONG' if w else '') for s, m, w in all))
PY
for load in 0 3; do echo "=== beside $load others"; for i in $(seq $load); do yes > /dev/null & done
  for round in $(seq ${ROUNDS:-3}); do for which in old trial; do [ -f /tmp/$which.zip ] || continue; rm -rf "$H" /tmp/m; mkdir /tmp/m; ditto -xk /tmp/$which.zip /tmp/m; python3 /tmp/long.py $which /tmp/m/Hemoglobin.app/Contents/MacOS/hemo "$U/3/whatsnew/changelog.html" "${GOES:-6}"; pkill -x hemo; sleep 1; done; done
  killall yes 2> /dev/null; sleep 1; done; rm -rf /tmp/m "$H"; true
