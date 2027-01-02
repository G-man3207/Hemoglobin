import http.server, sys, urllib.parse
ALL = []; BUSY = [0]; FIELD = [1]
PAGE = '''<!doctype html><meta charset=utf-8><title>%s</title><style>input { font: 24px sans-serif; width: 700px }</style><p><input id=f %s><script>
onkeydown = e => { if (e.ctrlKey && e.code === 'KeyL') { const from = Date.now(); while (Date.now() - from < %d); } }; f.oninput = () => fetch('/heard?' + encodeURIComponent(f.value)); onfocus = () => %d && f.focus(); history.replaceState(0, '', '/here')
</script>'''
class H(http.server.BaseHTTPRequestHandler):
    def do_GET(s):
        path = urllib.parse.unquote(s.path); body = ''
        if path == '/count': body = str(len(ALL))
        elif path.startswith('/since?'): body = '\n'.join(ALL[int(path[7:]):])
        elif path.startswith('/busy?'): BUSY[0] = int(path[6:])
        elif path.startswith('/field?'): FIELD[0] = int(path[7:])
        else:
            if 'favicon' not in path: ALL.append(path)
            if not path.startswith('/heard'): body = PAGE % (path.split('/')[-1].split('=')[-1], 'autofocus' if FIELD[0] else 'hidden', BUSY[0], FIELD[0])
        body = body.encode(); s.send_response(200); s.send_header('Content-Type', 'text/html; charset=utf-8'); s.send_header('Content-Length', str(len(body))); s.end_headers(); s.wfile.write(body)
    def log_message(s, *a): pass
http.server.ThreadingHTTPServer(('127.0.0.1', 8765), H).serve_forever()
