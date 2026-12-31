# A few pages that set a cookie and keep something: /NAME.
import http.server, sys
class H(http.server.BaseHTTPRequestHandler):
    protocol_version = 'HTTP/1.1'
    def do_GET(self):
        name = self.path[1:].split('?')[0] or 'start'
        b = ('<!doctype html><meta charset=utf-8><title>%s</title><h1>%s</h1><p>words about %s' % (name, name, name) + '<script>localStorage.setItem("was", "%s")</script>' % name).encode()
        self.send_response(404 if name.startswith('favicon') else 200); self.send_header('Content-Type', 'text/html'); self.send_header('Set-Cookie', 'c_%s=1; Max-Age=9999999; Path=/' % name.replace('.', '')); self.send_header('Content-Length', str(len(b))); self.end_headers(); self.wfile.write(b)
    def log_message(self, *a): pass
http.server.ThreadingHTTPServer(('127.0.0.1', 8765), H).serve_forever()
