#!/bin/bash
set +u; mkdir -p out ~/Applications ~/.local/bin; rm -rf ~/Applications/Hemoglobin.app; ditto -xk /tmp/trial.zip ~/Applications; ln -sf ~/Applications/Hemoglobin.app/Contents/MacOS/hemo ~/.local/bin/hemo; ls -l ~/.local/bin/hemo | sed 's/.* \(\/.*\)/  \1/'; ~/.local/bin/hemo --version
python3 - <<'PY'
import json, os, subprocess, time
p = subprocess.Popen([os.path.expanduser('~/.local/bin/hemo'), 'mcp'], stdin=subprocess.PIPE, stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True, cwd='/tmp'); n = 0; out = open('out/mcp.txt', 'w')
def ask(method, params=None, answers=True):
    global n; m = {'jsonrpc': '2.0', 'method': method}
    if answers: n += 1; m['id'] = n
    if params is not None: m['params'] = params
    t = time.time(); p.stdin.write(json.dumps(m) + '\n'); p.stdin.flush()
    if not answers: return
    while True:
        line = p.stdout.readline()
        if not line: print(f'  {method}: it has ended'); return
        out.write(line); a = json.loads(line)
        if a.get('id') == n: return a, 1000 * (time.time() - t)
a, ms = ask('initialize', {'protocolVersion': '2025-06-18', 'capabilities': {}, 'clientInfo': {'name': 'a Mac', 'version': '1'}}); r = a['result']; print(f'  initialize: {ms:.0f} ms, {r["protocolVersion"]}, {r["serverInfo"]}')
ask('notifications/initialized', answers=False)
a, ms = ask('tools/list'); tools = a['result']['tools']; print(f'  tools/list: {ms:.0f} ms, {[t["name"] for t in tools]}')
for tool, given in (('open', {'url': 'data:text/html,<title>Hello</title><button>Hello</button>'}), ('do', {'steps': ['click button "Hello"']}), ('eval', {'script': 'document.title'})):
    a, ms = ask('tools/call', {'name': tool, 'arguments': given}); print(f'  {tool} {json.dumps(given)[:70]}: {ms:.0f} ms, {json.dumps(a.get("result", a.get("error")))[:400]}')
p.stdin.close(); t = time.time(); print(f'  its input ends: {p.wait(20)} after {1000 * (time.time() - t):.0f} ms, it complained of [{p.stderr.read()[:300]}]')
PY
sleep 1; echo "  left: $(pgrep -x hemo | wc -l | tr -d ' ')"; pkill -x hemo; rm -rf ~/Applications/Hemoglobin.app ~/.local/bin/hemo; true
