import http.server, sys, time
NAP = b'''<!doctype html><title>naps</title><script>
let late = [], beats = [], last = 0
new EventSource('/ticks').onmessage = e => late.push(Date.now() - e.data)
setInterval(() => { const now = performance.now(); if (last) beats.push(now - last); last = now }, 1000)
const mid = (x, q) => Math.round(x.sort((a, b) => a - b)[Math.floor((x.length - 1) * q)])
document.onvisibilitychange = () => { if (document.hidden) { late = []; beats = []; last = 0 } else { const [a, b] = [late, beats]; document.title = `${a.length} ticks, late by ${mid(a, .5)} ms in the middle, ${mid(a, .9)} at nine tenths, ${mid(a, 1)} at most; ${b.length} beats of its own, ${mid(b, .5)} ms apart, ${mid(b, 1)} at most` } }
</script>'''
class Here(http.server.BaseHTTPRequestHandler):
    def log_message(self, *a): pass
    def do_GET(self):
        self.send_response(200)
        if self.path == '/nap':
            self.send_header('Content-Type', 'text/html'); self.end_headers(); self.wfile.write(NAP); return
        try:
            if self.path == '/ticks':
                self.send_header('Content-Type', 'text/event-stream'); self.end_headers()
                while True: self.wfile.write(b'data: %d\n\n' % (time.time() * 1000)); self.wfile.flush(); time.sleep(1)
            size, piece = 50_000_000, 250_000
            self.send_header('Content-Type', 'application/octet-stream'); self.send_header('Content-Disposition', f'attachment; filename={self.path[1:]}'); self.send_header('Content-Length', str(size)); self.end_headers()
            for i in range(size // piece): self.wfile.write(b'x' * piece); time.sleep(0.2)
        except OSError: pass
http.server.HTTPServer.server_bind = lambda self: (http.server.socketserver.TCPServer.server_bind(self), setattr(self, 'server_name', 'here'), setattr(self, 'server_port', 8766))
http.server.ThreadingHTTPServer(('127.0.0.1', 8766), Here).serve_forever()
