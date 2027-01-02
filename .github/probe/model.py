# model.py: a language model that somebody runs at home, or what looks like one to "Explain": port 8080.
import http.server, socketserver, json
class H(http.server.BaseHTTPRequestHandler):
    def do_POST(s):
        q = json.loads(s.rfile.read(int(s.headers['content-length'])))['messages'][0]['content']; a = json.dumps({'choices': [{'message': {'content': 'It is a greeting.\nPeople say it when they meet. Asked was: ' + q[-40:].strip()}}]}).encode()
        s.send_response(200); s.send_header('content-type', 'application/json'); s.send_header('content-length', str(len(a))); s.end_headers(); s.wfile.write(a)
    def log_message(s, *a): pass
# Without looking for the name of this computer: macOS 26 asks over our window whether Python may look around in the network.
class Here(http.server.ThreadingHTTPServer):
    def server_bind(self): socketserver.TCPServer.server_bind(self); self.server_name, self.server_port = self.server_address[:2]
Here(('127.0.0.1', 8080), H).serve_forever()
