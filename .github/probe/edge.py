import base64, json, os, socket, struct, subprocess, sys, tempfile, time, urllib.request
class Tab:
    def __init__(s, port):
        for _ in range(80):
            try: t = [x for x in json.load(urllib.request.urlopen(f'http://127.0.0.1:{port}/json')) if x['type'] == 'page' and x['url'] == 'about:blank'][0]; break
            except Exception: time.sleep(0.2)
        p = t['webSocketDebuggerUrl'].split(str(port), 1)[1]; s.s = socket.create_connection(('127.0.0.1', port), 5); s.s.settimeout(60); s.b = b''; s.n = 0; s.log = []
        s.s.sendall(f'GET {p} HTTP/1.1\r\nHost: 127.0.0.1:{port}\r\nUpgrade: websocket\r\nConnection: Upgrade\r\nSec-WebSocket-Key: {base64.b64encode(os.urandom(16)).decode()}\r\nSec-WebSocket-Version: 13\r\n\r\n'.encode())
        while b'\r\n\r\n' not in s.b: s.b += s.s.recv(4096)
        s.b = s.b.split(b'\r\n\r\n', 1)[1]
    def need(s, n):
        while len(s.b) < n: s.b += s.s.recv(1 << 20)
        r, s.b = s.b[:n], s.b[n:]; return r
    def read(s):
        out = b''
        while True:
            a, b = s.need(2); n = b & 127
            if n == 126: n = struct.unpack('>H', s.need(2))[0]
            elif n == 127: n = struct.unpack('>Q', s.need(8))[0]
            out += s.need(n)
            if a & 0x80: return json.loads(out)
    def ask(s, m, **p):
        s.n += 1; d = json.dumps({'id': s.n, 'method': m, 'params': p}).encode(); k = os.urandom(4); n = len(d)
        s.s.sendall(b'\x81' + (bytes([0x80 | n]) if n < 126 else b'\xfe' + struct.pack('>H', n) if n < 65536 else b'\xff' + struct.pack('>Q', n)) + k + bytes(c ^ k[i % 4] for i, c in enumerate(d)))
        while True:
            x = s.read()
            if x.get('id') == s.n: return x.get('result', x)
            if x.get('method') == 'Runtime.exceptionThrown': s.log.append(json.dumps(x['params'])[:300])
js = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'look.js'), encoding='utf-8').read(); d = tempfile.mkdtemp()
c = subprocess.Popen([r'C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe', '--no-first-run', '--window-size=1500,1000', '--remote-debugging-port=9333', '--user-data-dir=' + d, 'about:blank'])
try:
    t = Tab(9333); t.ask('Page.enable'); t.ask('Page.navigate', url=sys.argv[1]); time.sleep(14)
    r = t.ask('Runtime.evaluate', expression=js, returnByValue=True, awaitPromise=True); open(sys.argv[2], 'w', encoding='utf-8').write(r.get('result', {}).get('value') or json.dumps(r))
finally: c.kill()
