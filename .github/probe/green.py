# green.py: http://127.0.0.1:8765/ is a page that is all green.
import http.server
B = b'<!doctype html><meta charset=utf-8><title>Green</title><style>html { background: #0a8c3c }</style><p>Here'
class H(http.server.BaseHTTPRequestHandler):
    protocol_version = 'HTTP/1.1'
    def do_GET(s):
        ok = s.path == '/'; s.send_response(200 if ok else 404); s.send_header('Content-Type', 'text/html; charset=utf-8'); s.send_header('Content-Length', str(len(B) if ok else 0)); s.end_headers(); s.wfile.write(B if ok else b'')
    def log_message(s, *a): pass
http.server.ThreadingHTTPServer(('127.0.0.1', 8765), H).serve_forever()
