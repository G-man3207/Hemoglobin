# web.py FILE: a website on 127.0.0.2:8123 whose page has pictures from ten other hosts, and says into FILE how long it took.
import http.server, sys
SAYS = "addEventListener('load', () => setTimeout(() => { const n = performance.getEntriesByType('navigation')[0]; fetch('/said' + location.search + '&first=' + (n.responseStart | 0) + '&load=' + (n.loadEventEnd | 0) + '&pictures=' + [...document.images].filter(i => i.naturalWidth).length) }, 50))"
class H(http.server.BaseHTTPRequestHandler):
    protocol_version = 'HTTP/1.1'
    def log_message(self, *a): pass
    def do_GET(self):
        if self.path.startswith('/said'):
            with open(sys.argv[1], 'a') as f: f.write(self.path[6:] + '\n')
        page = self.path.startswith('/?')
        body = ('<!doctype html><title>there</title><p>text</p><script>' + SAYS + '</script>' + ''.join(f'<img src="http://h{i}.example:8123/{i}.svg">' for i in range(10))).encode() if page else b'<svg xmlns="http://www.w3.org/2000/svg" width="9" height="9"/>'
        self.send_response(200); self.send_header('Content-Type', 'text/html' if page else 'image/svg+xml'); self.send_header('Content-Length', str(len(body))); self.end_headers(); self.wfile.write(body)
class S(http.server.ThreadingHTTPServer): request_queue_size = 128
S(('127.0.0.2', 8123), H).serve_forever()
