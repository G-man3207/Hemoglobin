# swallows.py: notes each page that somebody asks for, and what a field said (/got?...). /count: how many that are, /since?N: those after the first N.
import http.server, urllib.parse
ALL = []
FIELD = '''<!doctype html><title>field</title><style>input { font-size: 20px; width: 700px }</style><p><input id=f autofocus><script>
f.onkeydown = e => { if (e.key === 'Enter') { fetch('/got?' + encodeURIComponent(f.value)); f.value = '' } }; onfocus = () => f.focus()
</script>'''
class H(http.server.BaseHTTPRequestHandler):
    def do_GET(s):
        path = urllib.parse.unquote(s.path); name = path.split('/')[-1]
        if path == '/count': body = str(len(ALL))
        elif path.startswith('/since?'): body = '\n'.join(ALL[int(path[7:]):])
        else:
            if 'favicon' not in path: ALL.append(path)
            body = FIELD if path.startswith('/field') else '' if path.startswith('/got') else f'<!doctype html><title>{name}</title><h1>{name}</h1>{"<p>The train leaves on time, and the soup is warm.</p>" * 60}'
        body = body.encode(); s.send_response(200); s.send_header('Content-Type', 'text/html; charset=utf-8'); s.send_header('Content-Length', str(len(body))); s.end_headers(); s.wfile.write(body)
    def log_message(s, *a): pass
http.server.ThreadingHTTPServer(('127.0.0.1', 8765), H).serve_forever()
