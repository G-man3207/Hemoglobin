# Servers as developers have them: some listen on 127.0.0.1 alone (ports 9110 to 9119, 9150), some on ::1 alone (9120 to 9129), some on both (9130 to 9139). Nobody is on 9140 to 9149.
import http.server, socket, threading, time
PAGE = b"""<!doctype html><title>home</title><body><script>onload = () => setTimeout(() => { const n = performance.getEntriesByType('navigation')[0]; document.body.textContent = 'connect ' + Math.round(n.connectEnd - n.connectStart) + ' ms, answer after ' + Math.round(n.responseStart - n.fetchStart) + ' ms' }, 0)</script>"""
class Page(http.server.BaseHTTPRequestHandler):
    protocol_version = 'HTTP/1.1'
    def do_GET(s):
        s.send_response(200); s.send_header('Content-Type', 'text/html'); s.send_header('Access-Control-Allow-Origin', '*'); s.send_header('Content-Length', str(len(PAGE))); s.send_header('Connection', 'close'); s.end_headers(); s.wfile.write(PAGE)
    def log_message(s, *a): pass
class Six(http.server.ThreadingHTTPServer):
    address_family = socket.AF_INET6
    def server_bind(s):
        s.socket.setsockopt(socket.IPPROTO_IPV6, socket.IPV6_V6ONLY, 1); super().server_bind()
for p in range(9110, 9120): threading.Thread(target=http.server.ThreadingHTTPServer(('127.0.0.1', p), Page).serve_forever, daemon=True).start()
threading.Thread(target=http.server.ThreadingHTTPServer(('127.0.0.1', 9150), Page).serve_forever, daemon=True).start()
for p in range(9120, 9130): threading.Thread(target=Six(('::1', p), Page).serve_forever, daemon=True).start()
for p in range(9130, 9140):
    threading.Thread(target=http.server.ThreadingHTTPServer(('127.0.0.1', p), Page).serve_forever, daemon=True).start()
    threading.Thread(target=Six(('::1', p), Page).serve_forever, daemon=True).start()
print('ready', flush=True); time.sleep(3600)
