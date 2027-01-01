# day.py LOG: this folder at http://127.0.0.1:8765. What a page says goes into LOG, and each request with how fresh it has to be: 'GET /s.css no-cache'.
import http.server, socketserver, os, sys
D = os.path.dirname(os.path.abspath(__file__)); LOG = open(sys.argv[1], 'a', encoding='utf-8', buffering=1)
class H(http.server.SimpleHTTPRequestHandler):
    def do_POST(s):
        body = s.rfile.read(int(s.headers.get('content-length') or 0)).decode(); LOG.write(body + '\n'); s.send_response(204); s.end_headers()
    def end_headers(s):
        if s.command == 'GET': s.send_header('Cache-Control', 'max-age=600')
        super().end_headers()
    def do_GET(s):
        LOG.write('GET %s %s\n' % (s.path, s.headers.get('cache-control') or '-'))
        try: super().do_GET()
        except (ConnectionError, OSError): pass
    def log_message(s, *a): pass
# Without looking for the name of this computer: macOS 26 asks over our window whether Python may look around in the network.
class Here(http.server.ThreadingHTTPServer):
    def server_bind(self): socketserver.TCPServer.server_bind(self); self.server_name, self.server_port = self.server_address[:2]
Here(('127.0.0.1', 8765), lambda *a: H(*a, directory=D)).serve_forever()
