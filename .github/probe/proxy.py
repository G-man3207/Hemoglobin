# proxy.py LOG: a proxy at 127.0.0.1:3128 and another one at :3129 (HTTP), and one at :1080 (SOCKS 5, and says so if somebody speaks 4), that write down who asks
# for what. Names that end in .test have a page of its own, the others are really asked. At :3130 one that wants to know who asks, by Negotiate and NTLM.
# At :8767 a script that picks a proxy: /proxy.pac.
import select, socket, sys, threading, time
LOG = open(sys.argv[1], 'a', buffering=1)
PAC = 'function FindProxyForURL(url, host) { return host.endsWith(".direct.test") ? "DIRECT" : host == "two.test" ? "PROXY 127.0.0.1:3129; DIRECT" : "PROXY 127.0.0.1:3128" }'
def say(*x): LOG.write(' '.join(map(str, x)) + '\n')
def answer(c, status, body, kind='text/html', more=''): c.sendall(f'HTTP/1.1 {status}\r\nContent-Type: {kind}\r\nContent-Length: {len(body.encode())}\r\n{more}Connection: close\r\n\r\n{body}'.encode())
def carry(a, b):
    while True:
        r, _, _ = select.select([a, b], [], [], 60)
        if not r: return
        for x in r:
            d = x.recv(65536)
            if not d: return
            (b if x is a else a).sendall(d)
def http(c, port):
    head = b''
    while b'\r\n\r\n' not in head:
        d = c.recv(65536)
        if not d: return
        head += d
    lines = head.split(b'\r\n\r\n')[0].decode('latin-1').split('\r\n'); method, to = lines[0].split(' ')[:2]
    if port == 8767: say('script', to, '|', next((x for x in lines if x.lower().startswith('user-agent')), '')); return answer(c, '200 OK', PAC, 'application/x-ns-proxy-autoconfig')
    say(port, method, to, *[x for x in lines if x.lower().startswith('proxy-auth')])
    if port == 3130: return answer(c, '407 Proxy Authentication Required', 'Who are you?', more='Proxy-Authenticate: Negotiate\r\nProxy-Authenticate: NTLM\r\n')
    host = to.split('/')[2] if '://' in to else to
    name, _, gate = host.partition(':'); gate = int(gate or 80)
    if method != 'CONNECT' and (name.endswith('.test') or '.' not in name or name[0].isdigit()): return answer(c, '200 OK', f'<!doctype html><title>by {port}</title><h1>{host} by way of {port}</h1>')
    try: s = socket.create_connection((name, gate), 10)
    except OSError as e: return answer(c, '502 Bad Gateway', str(e))
    if method == 'CONNECT': c.sendall(b'HTTP/1.1 200 Connection established\r\n\r\n')
    else: s.sendall(head.replace(to.encode(), b'/' + to.split('/', 3)[3].encode(), 1))
    carry(c, s); s.close()
def socks(c, port):
    d = c.recv(300)
    if d[:1] == b'\4': say(port, 'SOCKS4', d.hex()); c.sendall(b'\0\x5b' + bytes(6)); return
    c.sendall(b'\5\0'); d = c.recv(300)
    host = d[5:5 + d[4]].decode() if d[3] == 3 else socket.inet_ntoa(d[4:8]); gate = int.from_bytes(d[-2:], 'big'); say(port, 'SOCKS5', f'{host}:{gate}')
    if host.endswith('.test'): c.sendall(b'\5\0\0\1' + bytes(6)); c.recv(65536); return answer(c, '200 OK', f'<!doctype html><title>by {port}</title><h1>{host} by way of {port}</h1>')
    s = socket.create_connection((host, gate), 10); c.sendall(b'\5\0\0\1' + bytes(6)); carry(c, s); s.close()
def one(c, port, how):
    try: how(c, port)
    except Exception as e: say(port, 'broke:', repr(e))
    finally: c.close()
def serve(port, how):
    l = socket.socket(); l.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1); l.bind(('127.0.0.1', port)); l.listen(50)
    while True: c, _ = l.accept(); threading.Thread(target=one, args=(c, port, how), daemon=True).start()
for port, how in [(3128, http), (3129, http), (3130, http), (8767, http), (1080, socks)]: threading.Thread(target=serve, args=(port, how), daemon=True).start()
print('ready', flush=True); time.sleep(1e6)
