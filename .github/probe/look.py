# look.py LOG: http://127.0.0.1:8765: /p/NAME is a page called NAME, /new asks for whatever a page can ask for, /big.txt is a file to save, /in takes a password. What a page says goes into LOG.
import http.server, sys
LOG = open(sys.argv[1], 'a', encoding='utf-8', buffering=1)
NEW = '''<!doctype html><html lang=en><meta charset=utf-8><title>Shops near you</title><style>body { font: 18px/28px sans-serif; margin: 40px } button, input { font: inherit; margin: 4px 0 }</style><h1>Shops near you</h1><p>Fresh bread since 1923.</p>
<p><button onclick="navigator.geolocation.getCurrentPosition(() => say('place'), e => say('no place ' + e.code))">Where am I?</button> <button onclick="navigator.mediaDevices.getUserMedia({ video: true, audio: true }).then(() => say('sees'), e => say('no camera ' + e.name))">Scan a code</button>
<button onclick="Notification.requestPermission().then(x => say('offers ' + x))">Tell me about offers</button> <a href="/big.txt" download>The price list</a></p>
<form action="/in" method=post><input name=user aria-label="Your name" autocomplete=username> <input name=pass type=password aria-label="Your password" autocomplete=current-password> <button>Sign in</button></form>
<script>const say = s => fetch('/say', { method: 'POST', body: 'new ' + s }); onload = () => say('places ' + innerWidth + ' ' + innerHeight)</script>'''
class H(http.server.BaseHTTPRequestHandler):
    protocol_version = 'HTTP/1.1'
    def give(s, body, kind='text/html; charset=utf-8'):
        b = body.encode(); s.send_response(200); s.send_header('Content-Type', kind); s.send_header('Content-Length', str(len(b))); s.end_headers(); s.wfile.write(b)
    def do_POST(s):
        b = s.rfile.read(int(s.headers.get('content-length') or 0)).decode()
        if s.path == '/in': return s.give('<!doctype html><title>Signed in</title><h1>Welcome back</h1><p>Your basket is empty.')
        LOG.write(b + '\n'); s.send_response(204); s.end_headers()
    def do_GET(s):
        p = s.path.split('?')[0]
        try:
            if p.startswith('/p/'): s.give('<!doctype html><title>%s</title><h1>%s</h1><p>all about %s' % ((p[3:],) * 3))
            elif p == '/new': s.give(NEW)
            elif p == '/big.txt': s.give('x' * 5000, 'text/plain')
            else: s.send_response(404); s.send_header('Content-Length', '0'); s.end_headers()
        except OSError: pass
    def log_message(s, *a): pass
http.server.ThreadingHTTPServer(('127.0.0.1', 8765), H).serve_forever()
