# files.py: a page with links that download: one that a script makes, one that comes slowly, one whose name the server says, one without a name.
import http.server, time
PAGE = b'''<!doctype html><meta charset=utf-8><title>The page: a \xc3\xbcber "long" title</title><style>body { margin: 0; font: 24px sans-serif } a { position: absolute; left: 0; width: 500px; height: 50px; background: #dde }</style>
<a id=a style="top: 0" download="report one.txt">Made by a script</a><a style="top: 60px" href=/slow>Slow</a><a style="top: 120px" href=/named>Named by the server</a><a style="top: 180px" href=/noname/>Without a name</a><a style="top: 240px" download="there.txt" id=e>One that is there</a><p style="position: absolute; top: 320px">And text.
<script>a.href = URL.createObjectURL(new Blob(['the report'])); e.href = URL.createObjectURL(new Blob(['the new one']))</script>'''
class H(http.server.BaseHTTPRequestHandler):
    def head(s, kind, more={}):
        s.send_response(200); s.send_header('content-type', kind); [s.send_header(k, v) for k, v in more.items()]; s.end_headers()
    def do_GET(s):
        if s.path == '/slow':
            s.head('application/octet-stream', {'content-length': str(2 << 20), 'content-disposition': 'attachment; filename="slow one.bin"'})
            for i in range(32): s.wfile.write(bytes([i]) * 65536); s.wfile.flush(); time.sleep(0.25)
        elif s.path == '/named': s.head('application/zip', {'content-disposition': "attachment; filename*=UTF-8''%C3%84pfel%20und%20Birnen.zip"}); s.wfile.write(b'PK named')
        elif s.path == '/noname/': s.head('application/zip'); s.wfile.write(b'PK no name')
        else: s.head('text/html; charset=utf-8'); s.wfile.write(PAGE)
    def log_message(s, *a): pass
http.server.ThreadingHTTPServer(('127.0.0.1', 8765), H).serve_forever()
