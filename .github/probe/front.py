import http.server, sys, urllib.parse
LOG = sys.argv[1]
class H(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        n = self.path[1:].split('?')[0]
        if n == 'say':
            open(LOG, 'a').write(urllib.parse.unquote(self.path.split('?', 1)[1]) + '\n'); b = b''
        elif n in ('Alder', 'Birch', 'Cedar'):
            b = ('<!doctype html><html lang=en><meta charset=utf-8><title>%s</title><h1>%s</h1><p>One of two windows.</p><script>addEventListener("keydown", e => fetch("/say?" + encodeURIComponent("%s: key " + e.key)))</script>' % (n, n, n)).encode()
        else: b = b''
        self.send_response(200); self.send_header('content-type', 'text/html; charset=utf-8'); self.send_header('content-length', str(len(b))); self.end_headers(); self.wfile.write(b)
    def log_message(self, *a): pass
http.server.ThreadingHTTPServer(('127.0.0.1', 8765), H).serve_forever()
