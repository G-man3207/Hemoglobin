# The 200 MB of probe-powercut/big.py (whole.py knows them), 40 MB a second, with an ETag, and from any byte on. ?half: the first answer stops after 100 MB and says so in the log; one that asks for the rest gets all of it.
import hashlib, http.server, re, sys, time
LOG = sys.argv[1]; SIZE = 200 << 20
def piece(k): return b''.join(hashlib.sha256(b'%d %d' % (k, i)).digest() for i in range(2048))
ALL = [piece(k) for k in range(64)]
def say(s): open(LOG, 'a').write(s + '\n')
class H(http.server.BaseHTTPRequestHandler):
    protocol_version = 'HTTP/1.1'
    def do_GET(self):
        if not self.path.startswith('/big.bin'): self.send_response(404); self.send_header('Content-Length', '0'); self.end_headers(); return
        m = re.match(r'bytes=(\d+)-$', self.headers.get('Range') or ''); at = int(m[1]) if m else 0
        say('asked from %.3f MB (%s, If-Range %s)' % (at / 1048576, self.headers.get('Range'), self.headers.get('If-Range')))
        self.send_response(206 if m else 200); self.send_header('Content-Type', 'application/octet-stream'); self.send_header('Content-Disposition', 'attachment; filename="big.bin"'); self.send_header('ETag', '"same"'); self.send_header('Accept-Ranges', 'bytes')
        if m: self.send_header('Content-Range', 'bytes %d-%d/%d' % (at, SIZE - 1, SIZE))
        self.send_header('Content-Length', str(SIZE - at)); self.end_headers(); t = time.time(); first = at
        try:
            while at < SIZE:
                if 'half' in self.path and not m and at == SIZE >> 1: say('half'); time.sleep(60); return
                i = at >> 16; b = (b'%08d' % i + ALL[i % 64][8:])[at & 65535:]; self.wfile.write(b); at += len(b); late = (at - first) / (40 << 20) - (time.time() - t)
                if late > 0: time.sleep(late)
            say('all')
        except OSError: say('away at %.1f MB' % (at / 1048576))
    def log_message(self, *a): pass
http.server.ThreadingHTTPServer(('127.0.0.1', 8765), H).serve_forever()
