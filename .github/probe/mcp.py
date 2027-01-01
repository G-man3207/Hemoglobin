# mcp.py HEMO FOLDER: an agent that finds the command of the plugin in FOLDER among those of `hemo mcp`, and calls it.
import json, subprocess, sys
p = subprocess.Popen([sys.argv[1], '--session', 'mcp-try', '--plugin', sys.argv[2], 'mcp'], stdin=subprocess.PIPE, stdout=subprocess.PIPE, stderr=subprocess.PIPE)
def ask(n, method, **params):
    p.stdin.write((json.dumps({'jsonrpc': '2.0', 'id': n, 'method': method, 'params': params}) + '\n').encode()); p.stdin.flush(); return json.loads(p.stdout.readline())
r = ask(1, 'initialize', protocolVersion='2025-06-18', capabilities={}, clientInfo={'name': 'try', 'version': '1'}); print('   agent: server', r['result']['serverInfo'])
p.stdin.write(b'{"jsonrpc":"2.0","method":"notifications/initialized"}\n'); p.stdin.flush()
tools = ask(2, 'tools/list')['result']['tools']; print('   agent: tools', ', '.join(t['name'] for t in tools))
def call(n, name, args):
    r = ask(n, 'tools/call', name=name, arguments=args); print('   agent:', name, json.dumps(args), '->', json.dumps(r.get('result', r.get('error')))[:400])
for k, args in enumerate([{'steps': [['commands']]}, {'steps': [['shout', 'hello', 'there']]}, {'steps': [['shout'], ['nothing-like-that']]}]): call(10 + k, 'do', args)
p.stdin.close(); p.wait(20)
