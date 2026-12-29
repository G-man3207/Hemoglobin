# speed.py LOG: this folder, with the kinds of files that Python on Windows takes from the registry (modules came as text/plain), and what pages say goes into LOG.
import http.server, os, sys
D = os.path.dirname(os.path.abspath(__file__)); LOG = open(sys.argv[1], 'a', encoding='utf-8', buffering=1)
class H(http.server.SimpleHTTPRequestHandler):
    protocol_version = 'HTTP/1.1'
    extensions_map = {'.html': 'text/html; charset=utf-8', '.js': 'text/javascript', '.mjs': 'text/javascript', '.css': 'text/css', '.svg': 'image/svg+xml', '.json': 'application/json', '.png': 'image/png', '.woff2': 'font/woff2', '.woff': 'font/woff', '': 'application/octet-stream'}
    def do_POST(s):
        s.rfile.read(int(s.headers.get('content-length') or 0)); LOG.write('### ' + s.path + '\n'); s.send_response(204); s.end_headers()
    def log_message(s, *a): pass
http.server.ThreadingHTTPServer(('127.0.0.1', 8765), lambda *a: H(*a, directory=D)).serve_forever()
