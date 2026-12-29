# /slow.bin comes for 24 seconds, /film.html plays a film without an end, everything else is a page of one word.
import http.server, time
class H(http.server.BaseHTTPRequestHandler):
    def do_GET(s):
        s.send_response(200)
        if s.path.startswith('/slow.bin'):
            s.send_header('content-type', 'application/octet-stream'); s.send_header('content-disposition', 'attachment; filename="slow.bin"'); s.send_header('content-length', '98304'); s.end_headers()
            for i in range(96): s.wfile.write(b'x' * 1024); s.wfile.flush(); time.sleep(.25)
        else:
            film = '<video id=v muted autoplay width=640 height=360></video><script>const c = document.createElement("canvas"), g = c.getContext("2d"); setInterval(() => { g.fillStyle = `hsl(${Date.now() / 10 % 360} 90% 50%)`; g.fillRect(0, 0, 300, 150) }, 50); v.srcObject = c.captureStream(20); v.play()</script>'
            b = ('<!doctype html><title>awake</title>' + (film if 'film' in s.path else 'a page')).encode(); s.send_header('content-type', 'text/html'); s.send_header('content-length', str(len(b))); s.end_headers(); s.wfile.write(b)
    def log_message(s, *a): pass
http.server.ThreadingHTTPServer(('127.0.0.1', 8765), H).serve_forever()
