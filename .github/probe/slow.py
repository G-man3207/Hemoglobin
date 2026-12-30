# slow.py LOG RATE: this folder at http://127.0.0.1:8765, and song.wav (60 s, 176,400 bytes each second) at RATE times what it needs, each connection for itself. What a page says goes into LOG.
import http.server, math, os, struct, sys, time
D = os.path.dirname(os.path.abspath(__file__)); LOG = open(sys.argv[1], 'a', encoding='utf-8', buffering=1); RATE = float(sys.argv[2]) * 176400
one = b''.join(struct.pack('<hh', *[int(9000 * math.sin(2 * math.pi * 440 * i / 44100))] * 2) for i in range(4410)); data = one * 600; SONG = b'RIFF' + struct.pack('<I', 36 + len(data)) + b'WAVEfmt ' + struct.pack('<IHHIIHH', 16, 1, 2, 44100, 176400, 4, 16) + b'data' + struct.pack('<I', len(data)) + data
class H(http.server.SimpleHTTPRequestHandler):
    protocol_version = 'HTTP/1.1'
    def do_POST(s):
        LOG.write(s.rfile.read(int(s.headers.get('content-length') or 0)).decode() + '\n'); s.send_response(204); s.end_headers()
    def do_GET(s):
        if not s.path.startswith('/song.wav'):
            try: super().do_GET()
            except OSError: pass
            return
        r = s.headers.get('range'); a, b = 0, len(SONG) - 1
        if r: x, y = r.split('=')[1].split('-')[:2]; a = int(x or 0); b = int(y) if y else b
        s.send_response(206 if r else 200); s.send_header('content-type', 'audio/wav'); s.send_header('accept-ranges', 'bytes'); s.send_header('content-length', str(b - a + 1))
        if r: s.send_header('content-range', 'bytes %d-%d/%d' % (a, b, len(SONG)))
        s.end_headers(); t, sent = time.perf_counter(), 0
        try:
            while a + sent <= b:
                n = min(int(RATE / 50), b - a - sent + 1); s.wfile.write(SONG[a + sent:a + sent + n]); s.wfile.flush(); sent += n; time.sleep(max(0, t + sent / RATE - time.perf_counter()))
        except OSError: pass
    def log_message(s, *a): pass
http.server.ThreadingHTTPServer(('127.0.0.1', 8765), lambda *a: H(*a, directory=D)).serve_forever()
