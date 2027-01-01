# hand.py LOG FEED VERSION: a website that notes which cookies come and what stands in its fields (8770), and what stands for the releases at GitHub (41267). VERSION may be a file that says it, and then each version has a folder of its own in FEED.
import http.server, sys, threading, time, urllib.parse, os
LOG = open(sys.argv[1], 'a', encoding='utf-8', buffering=1); FEED, VERSION = sys.argv[2], sys.argv[3]
def version(): return open(VERSION).read().strip() if os.path.isfile(VERSION) else VERSION
def note(s): LOG.write('%s %s\n' % (time.strftime('%H:%M:%S', time.gmtime()), s))
PAGE = '''<!doctype html><meta charset=utf-8><title>%s</title><style>input,textarea{display:block;margin:12px;width:500px;height:30px;font:18px sans-serif}</style><input id=one><textarea id=two></textarea><input id=secret type=password>
<script>const say = w => fetch('/says/' + document.title + '/' + w + '?' + new URLSearchParams({ one: one.value, two: two.value, secret: secret.value }), { method: 'POST' }); setTimeout(() => say('loaded'), 1500); let t; document.oninput = () => { clearTimeout(t); t = setTimeout(() => say('typed'), 300) }</script>'''
class Site(http.server.BaseHTTPRequestHandler):
    protocol_version = 'HTTP/1.1'
    def do_POST(s):
        s.rfile.read(int(s.headers.get('content-length') or 0)); note('SAYS ' + urllib.parse.unquote_plus(s.path[6:])); s.send_response(204); s.end_headers()
    def do_GET(s):
        if 'favicon' in s.path: s.send_response(404); s.send_header('content-length', '0'); s.end_headers(); return
        note('GET %s with %s' % (s.path, s.headers.get('cookie') or 'no cookie')); body = (PAGE % s.path[1:]).replace('<input id=one>', '<input id=one autofocus>' if s.path == '/keys' else '<input id=one>').encode()
        s.send_response(200); s.send_header('content-type', 'text/html'); s.send_header('cache-control', 'no-cache'); s.send_header('content-length', str(len(body)))
        if s.path == '/login': s.send_header('set-cookie', 'session=signed-in; HttpOnly'); s.send_header('set-cookie', 'stays=blue; Max-Age=864000')
        s.end_headers(); s.wfile.write(body)
    def log_message(s, *a): pass
class Feed(http.server.BaseHTTPRequestHandler):
    def do_GET(s):
        note('FEED ' + s.path); at = s.path.find('/releases'); base, p = s.path[:max(at, 0)], s.path[max(at, 0):]
        if p == '/releases/latest': s.send_response(302); s.send_header('location', base + '/releases/tag/v' + version()); s.send_header('content-length', '0'); s.end_headers(); return
        if p.startswith('/releases/tag/'): body = b'here'
        else:
            v = version(); f = os.path.join(FEED, v if os.path.isfile(VERSION) else '', os.path.basename(p))
            if not p.startswith('/releases/download/v%s/' % v) or not os.path.isfile(f): s.send_response(404); s.send_header('content-length', '0'); s.end_headers(); return
            body = open(f, 'rb').read()
        s.send_response(200); s.send_header('content-type', 'application/octet-stream'); s.send_header('content-length', str(len(body))); s.end_headers(); s.wfile.write(body)
    def log_message(s, *a): pass
threading.Thread(target=http.server.ThreadingHTTPServer(('127.0.0.1', 41267), Feed).serve_forever, daemon=True).start()
http.server.ThreadingHTTPServer(('127.0.0.1', 8770), Site).serve_forever()
