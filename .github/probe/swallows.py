# swallows.py LOG: writes down each page that somebody asks for, and what a field said (got?...).
import http.server, sys, urllib.parse
LOG = open(sys.argv[1], 'a', encoding='utf-8', buffering=1)
FIELD = '''<!doctype html><title>field</title><style>input { font-size: 20px; width: 700px }</style><p><input id=f autofocus><p id=n>0<script>
let n = 0; f.onkeydown = e => { if (e.key === 'Enter') { fetch('/got?' + encodeURIComponent(f.value)); f.value = ''; document.getElementById('n').textContent = ++n } }; onfocus = () => f.focus()
</script>'''
class H(http.server.BaseHTTPRequestHandler):
    def do_GET(s):
        path = urllib.parse.unquote(s.path); LOG.write(path + '\n'); name = path.split('/')[-1]
        body = (FIELD if path.startswith('/field') else '' if path.startswith('/got') else f'<!doctype html><title>{name}</title><h1>{name}</h1>{"<p>The train leaves on time, and the soup is warm.</p>" * 60}').encode()
        s.send_response(200); s.send_header('Content-Type', 'text/html; charset=utf-8'); s.send_header('Content-Length', str(len(body))); s.end_headers(); s.wfile.write(body)
    def log_message(s, *a): pass
http.server.ThreadingHTTPServer(('127.0.0.1', 8765), H).serve_forever()
