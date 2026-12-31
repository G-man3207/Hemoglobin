import http.server, os
D = os.path.dirname(os.path.abspath(__file__))
class H(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        b = open(os.path.join(D, self.path[1:].split('?')[0]), 'rb').read() if self.path.split('?')[0] in ('/still.html', '/rows.html', '/link.html') else b''
        self.send_response(200 if b else 404); self.send_header('content-type', 'text/html; charset=utf-8'); self.send_header('content-length', str(len(b))); self.end_headers(); self.wfile.write(b)
    def log_message(self, *a): pass
http.server.ThreadingHTTPServer(('127.0.0.1', 8765), H).serve_forever()
