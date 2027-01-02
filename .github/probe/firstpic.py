# firstpic.py LOG: either.py, and /secret asks for a name and a password. both.py with pages /n/NUMBER, whose titles are not in their addresses. The pages of look.py at http://127.0.0.1:8765, and at http://localhost:8766 as another website: /p/NAME is a page called NAME with a sign of its own colour.
import colorsys, http.server, sys, threading, time
LOG = open(sys.argv[1], 'a', encoding='utf-8', buffering=1)
def sign(name):
    paint = ''.join('%02x' % int(v * 255) for v in colorsys.hls_to_rgb(sum(map(ord, name)) * 47 % 360 / 360, .4, .6))
    return "data:image/svg+xml,%%3Csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 16 16'%%3E%%3Crect width='16' height='16' rx='4' fill='%%23%s'/%%3E%%3Ctext x='8' y='12' text-anchor='middle' font-family='sans-serif' font-weight='700' font-size='11' fill='white'%%3E%s%%3C/text%%3E%%3C/svg%%3E" % (paint, name[:1])
NAMES = {'17': 'Calendar', '23': 'Dinner', '31': 'Timetable', '42': 'Station', '43': 'Track', '50': 'Inbox', '61': 'Weather'}
class H(http.server.BaseHTTPRequestHandler):
    protocol_version = 'HTTP/1.1'
    def do_GET(s):
        p = s.path.split('?')[0]
        if '?ms=' in s.path: time.sleep(int(s.path.split('?ms=')[1]) / 1000)
        try:
            if p.startswith('/p/') or p[:3] == '/n/' and p[3:] in NAMES:
                n = NAMES[p[3:]] if p[:3] == '/n/' else p[3:].replace('-', ' '); b = ('<!doctype html><html lang=en><meta charset=utf-8><title>%s</title><link rel=icon href="%s"><style>body { font: 18px/28px sans-serif; margin: 48px; max-width: 640px }</style><h1>%s</h1><p>Everything about %s, for whoever is on the way.<p>%s' % (n, sign(n), n, n.lower(), ' '.join(['The train leaves on time, and the soup is warm.'] * 30))).encode()
                s.send_response(200); s.send_header('Content-Type', 'text/html; charset=utf-8'); s.send_header('Content-Length', str(len(b))); s.end_headers(); s.wfile.write(b)
            elif p == '/secret': s.send_response(401); s.send_header('WWW-Authenticate', 'Basic realm="Garden"'); s.send_header('Content-Length', '0'); s.end_headers()
            else: s.send_response(404); s.send_header('Content-Length', '0'); s.end_headers()
            LOG.write(time.strftime('%H:%M:%S') + '.%03d ' % (time.time() * 1000 % 1000) + s.headers.get('Host', '') + p + '\n')
        except OSError: pass
    def log_message(s, *a): pass
threading.Thread(target=http.server.ThreadingHTTPServer(('127.0.0.1', 8766), H).serve_forever, daemon=True).start()
http.server.ThreadingHTTPServer(('127.0.0.1', 8765), H).serve_forever()
