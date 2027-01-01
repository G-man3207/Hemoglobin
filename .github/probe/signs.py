# signs.py OUT: the pages beside this file at http://127.0.0.1:8765, and what one of them sends to /NAME goes into OUT/NAME.txt
import http.server, os, re, sys
D = os.path.dirname(os.path.abspath(__file__)); OUT = sys.argv[1]
class H(http.server.SimpleHTTPRequestHandler):
    def do_POST(s):
        body = s.rfile.read(int(s.headers.get('content-length') or 0)); name = re.sub(r'[^\w.-]', '_', s.path[1:])[:80]
        with open(os.path.join(OUT, name + '.part'), 'wb') as f: f.write(body)
        os.replace(os.path.join(OUT, name + '.part'), os.path.join(OUT, name + '.txt')); s.send_response(204); s.end_headers()
    def log_message(s, *a): pass
http.server.ThreadingHTTPServer(('127.0.0.1', 8765), lambda *a: H(*a, directory=D)).serve_forever()
