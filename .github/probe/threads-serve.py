# serve.py PORT: what lies here, with the headers for shared memory. What a page posts to /result goes to result.txt.
import http.server, sys
class H(http.server.SimpleHTTPRequestHandler):
    extensions_map = {**http.server.SimpleHTTPRequestHandler.extensions_map, '.js': 'text/javascript', '.wasm': 'application/wasm'}
    def end_headers(s):
        s.send_header('Cross-Origin-Opener-Policy', 'same-origin'); s.send_header('Cross-Origin-Embedder-Policy', 'require-corp'); s.send_header('Cache-Control', 'no-store')
        super().end_headers()
    def do_POST(s):
        x = s.rfile.read(int(s.headers['Content-Length'])).decode()
        open('result.txt', 'a').write(x + '\n'); s.send_response(204); s.end_headers()
    def log_message(s, *a): pass
http.server.ThreadingHTTPServer(('127.0.0.1', int(sys.argv[1])), H).serve_forever()
