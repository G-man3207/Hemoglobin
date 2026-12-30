# day.py LOG: this folder at http://127.0.0.1:8765 and http://localhost:8765, which are two websites for a browser. /said goes into LOG. /slow.jpg comes in twelve parts, half a second apart; /tone.wav is ten seconds of sound; /rows?from=N are fifty rows of a list.
import http.server, math, os, socket, struct, sys, threading, time, urllib.parse
D = os.path.dirname(os.path.abspath(__file__)); LOG = open(sys.argv[1], 'a', encoding='utf-8', buffering=1)
TONE = b''.join(struct.pack('<h', int(12000 * math.sin(2 * math.pi * 440 * i / 22050))) for i in range(220500)); TONE = struct.pack('<4sI4s4sIHHIIHH4sI', b'RIFF', 36 + len(TONE), b'WAVE', b'fmt ', 16, 1, 1, 22050, 44100, 2, 16, b'data', len(TONE)) + TONE
class H(http.server.SimpleHTTPRequestHandler):
    def do_POST(s):
        body = s.rfile.read(int(s.headers.get('content-length') or 0)).decode(); LOG.write(body + '\n'); s.send_response(204); s.send_header('Access-Control-Allow-Origin', '*'); s.end_headers()
    def give(s, kind, data, parts=1):
        s.send_response(200); s.send_header('Content-Type', kind); s.send_header('Content-Length', str(len(data))); s.send_header('Cache-Control', 'no-store'); s.end_headers(); n = len(data) // parts + 1
        for i in range(0, len(data), n):
            s.wfile.write(data[i:i + n]); s.wfile.flush()
            if parts > 1: time.sleep(.5)
    def do_GET(s):
        u = urllib.parse.urlparse(s.path)
        try:
            if u.path == '/slow.jpg': return s.give('image/jpeg', open(D + '/big.jpg', 'rb').read(), 12)
            if u.path == '/tone.wav': return s.give('audio/wav', TONE)
            if u.path == '/rows': n = int(urllib.parse.parse_qs(u.query)['from'][0]); return s.give('text/html', ''.join(f'<p>Row {i}</p>' for i in range(n, n + 50)).encode())
            super().do_GET()
        except (ConnectionError, OSError): pass
    def log_message(s, *a): pass
class Six(http.server.ThreadingHTTPServer):
    address_family = socket.AF_INET6
make = lambda *a: H(*a, directory=D)
try: threading.Thread(target=Six(('::1', 8765), make).serve_forever, daemon=True).start()
except OSError: pass
http.server.ThreadingHTTPServer(('127.0.0.1', 8765), make).serve_forever()
