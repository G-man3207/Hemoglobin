# 200 MB that are the same each time (whole.py knows them), 40 MB a second. With ?half it stops after 100 MB and says so in the log.
import hashlib, http.server, sys, time
LOG = sys.argv[1]; SIZE = 200 << 20
def piece(k): return b''.join(hashlib.sha256(b'%d %d' % (k, i)).digest() for i in range(2048))
print('making'); ALL = [piece(k) for k in range(64)]
class H(http.server.BaseHTTPRequestHandler):
    protocol_version = 'HTTP/1.1'
    def do_GET(self):
        if not self.path.startswith('/big.bin'): self.send_response(404); self.send_header('Content-Length', '0'); self.end_headers(); return
        self.send_response(200); self.send_header('Content-Type', 'application/octet-stream'); self.send_header('Content-Disposition', 'attachment; filename="big.bin"'); self.send_header('Content-Length', str(SIZE)); self.end_headers(); t = time.time()
        try:
            for i in range(SIZE >> 16):
                if 'half' in self.path and i == SIZE >> 17:
                    open(LOG, 'a').write('half\n'); time.sleep(60); return
                # Each 64 KB begin with their number, so that a piece at the wrong place shows.
                self.wfile.write(b'%08d' % i + ALL[i % 64][8:]); late = i * 65536 / (40 << 20) - (time.time() - t)
                if late > 0: time.sleep(late)
            open(LOG, 'a').write('all\n')
        except OSError: open(LOG, 'a').write('away\n')
    def log_message(self, *a): pass
http.server.ThreadingHTTPServer(('127.0.0.1', 8765), H).serve_forever()
