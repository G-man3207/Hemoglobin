# alone.py: this folder at http://127.0.0.1:8766, so that its pages are isolated from all others and have shared memory.
import http.server, os
D = os.path.dirname(os.path.abspath(__file__))
class H(http.server.SimpleHTTPRequestHandler):
    def end_headers(s):
        for k, v in (('Cross-Origin-Opener-Policy', 'same-origin'), ('Cross-Origin-Embedder-Policy', 'require-corp'), ('Cache-Control', 'no-store')): s.send_header(k, v)
        super().end_headers()
    def log_message(s, *a): pass
http.server.ThreadingHTTPServer(('127.0.0.1', 8766), lambda *a: H(*a, directory=D)).serve_forever()
