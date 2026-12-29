# iso.py LOG: this folder as a website whose pages may share memory with their Workers (COOP, COEP), with parts of files as films want them. What a page says by /say?... goes into LOG with the time.
import http.server, os, sys, time, urllib.parse
D = os.path.dirname(os.path.abspath(__file__)); LOG = open(sys.argv[1], 'a', encoding='utf-8', buffering=1)
class H(http.server.SimpleHTTPRequestHandler):
    def log_message(s, *a): pass
    def end_headers(s):
        for k, v in (('Cross-Origin-Opener-Policy', 'same-origin'), ('Cross-Origin-Embedder-Policy', 'require-corp'), ('Cross-Origin-Resource-Policy', 'same-origin')): s.send_header(k, v)
        super().end_headers()
    def do_GET(s):
        if s.path.startswith('/say'): LOG.write('%.2f %s\n' % (time.time(), urllib.parse.unquote_plus(s.path[5:]))); s.send_response(204); s.end_headers(); return
        r = s.headers.get('Range')
        if r and '/films/' in s.path:
            d = open(D + s.path.split('?')[0], 'rb').read(); a, b = r[6:].split('-'); a = int(a); b = min(int(b) if b else len(d) - 1, len(d) - 1)
            s.send_response(206); s.send_header('Content-Range', 'bytes %d-%d/%d' % (a, b, len(d))); s.send_header('Content-Length', str(b - a + 1)); s.send_header('Content-Type', 'video/webm'); s.end_headers()
            try: s.wfile.write(d[a:b + 1])
            except OSError: pass
            return
        super().do_GET()
http.server.ThreadingHTTPServer(('127.0.0.1', 8768), lambda *a: H(*a, directory=D)).serve_forever()
