# films.py LOG: this folder, with parts of files as films want them. What a page says by /seen?... goes into LOG with the time.
import http.server, os, sys, time
D = os.path.dirname(os.path.abspath(__file__)); LOG = open(sys.argv[1], 'a', encoding='ascii', buffering=1)
class H(http.server.SimpleHTTPRequestHandler):
    def log_message(s, *a): pass
    def do_GET(s):
        if s.path.startswith('/seen'):
            LOG.write('%.2f %s\n' % (time.time(), s.path[6:])); s.send_response(204); s.end_headers(); return
        r = s.headers.get('Range')
        if r and '/films/' in s.path:
            d = open(D + s.path.split('?')[0], 'rb').read(); a, b = r[6:].split('-'); a = int(a); b = min(int(b) if b else len(d) - 1, len(d) - 1)
            s.send_response(206); s.send_header('Content-Range', 'bytes %d-%d/%d' % (a, b, len(d))); s.send_header('Content-Length', str(b - a + 1)); s.send_header('Content-Type', 'video/webm' if 'webm' in s.path else 'video/mp4'); s.end_headers()
            try: s.wfile.write(d[a:b + 1])
            except OSError: pass
            return
        super().do_GET()
http.server.ThreadingHTTPServer(('127.0.0.1', 8767), lambda *a: H(*a, directory=D)).serve_forever()
