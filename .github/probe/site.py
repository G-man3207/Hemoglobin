# site.py: the folder site/ at http://127.0.0.1:8765, and /secret, which wants a name and a password.
import http.server
class H(http.server.SimpleHTTPRequestHandler):
    def __init__(self, *a): super().__init__(*a, directory='site')
    def do_GET(self):
        if self.path != '/secret': return super().do_GET()
        b = b'<!doctype html><title>Not for you</title><p>Not for you.'; self.send_response(401); self.send_header('WWW-Authenticate', 'Basic realm="The attic"'); self.send_header('Content-Type', 'text/html'); self.send_header('Content-Length', str(len(b))); self.end_headers(); self.wfile.write(b)
    def log_message(self, *a): pass
http.server.ThreadingHTTPServer(('127.0.0.1', 8765), H).serve_forever()
