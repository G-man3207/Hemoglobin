# serve.py LOG: as that of probe-looks, and /slow, which is there at once three times, so that the history knows it, and from then on only after 50 to 1,200 ms, while somebody types already. /late takes three seconds.
import http.server, os, sys, time, urllib.parse
D = os.path.dirname(os.path.abspath(__file__)); LOG = open(sys.argv[1], 'a', encoding='utf-8', buffering=1); asked = {}
class H(http.server.SimpleHTTPRequestHandler):
    def do_GET(s):
        if not s.path.startswith(('/slow', '/late')):
            try: return super().do_GET()
            except OSError: return
        n = asked[s.path] = asked.get(s.path, 0) + 1; LOG.write('GET %s %d\n' % (s.path, n)); time.sleep(3 if s.path.startswith('/late') else [.05, .15, .3, .6, 1.2][n % 5] if n > 3 else 0)
        b = b'<!doctype html><meta charset=utf-8><title>Slow page</title><h1>Slow page</h1>'
        try: s.send_response(200); s.send_header('content-type', 'text/html'); s.send_header('cache-control', 'no-store'); s.send_header('content-length', str(len(b))); s.end_headers(); s.wfile.write(b)
        except OSError: pass
    def do_POST(s):
        body = s.rfile.read(int(s.headers.get('content-length') or 0)).decode()
        LOG.write('### ' + urllib.parse.unquote_plus(s.path) + '\n' + body + '\n'); s.send_response(204); s.end_headers()
    def log_message(s, *a): pass
http.server.ThreadingHTTPServer(('127.0.0.1', 8765), lambda *a: H(*a, directory=D)).serve_forever()
