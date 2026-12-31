# star.py LOG: pages /p0 ... whose script moves a bar with each picture and says each gap between two pictures of 30 ms and more, with the time of day. The next picture waits until the window took the last one, so a window that stands still is a gap here.
import http.server, sys
LOG = open(sys.argv[1], 'a', encoding='utf-8', buffering=1)
PAGE = '''<!doctype html><meta charset=utf-8><title>Page NAME</title><body style="margin: 0; font: 24px sans-serif"><h1>Page NAME</h1><div id=b style="width: 200px; height: 40px; background: #06c; position: absolute"></div><script>
let last = performance.now(); const turn = t => { const now = performance.now(), gap = now - last; if (gap >= 30) navigator.sendBeacon('/said', `gap ${Math.round(gap)} ${Math.round(performance.timeOrigin + last)} NAME`); last = now; b.style.left = now / 4 % 600 + 'px'; requestAnimationFrame(turn) }; requestAnimationFrame(turn)
setTimeout(() => navigator.sendBeacon('/said', 'here NAME'), 300)</script>'''
class H(http.server.BaseHTTPRequestHandler):
    def do_GET(s):
        b = PAGE.replace('NAME', s.path.strip('/')).encode(); s.send_response(200); s.send_header('content-type', 'text/html'); s.send_header('content-length', str(len(b))); s.end_headers(); s.wfile.write(b)
    def do_POST(s): LOG.write(s.rfile.read(int(s.headers.get('content-length') or 0)).decode() + '\n'); s.send_response(204); s.end_headers()
    def log_message(s, *a): pass
http.server.ThreadingHTTPServer(('127.0.0.1', 8765), H).serve_forever()
