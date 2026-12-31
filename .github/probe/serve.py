# serve.py LOG: the page beside this file, and all that it says goes into LOG.
import http.server, os, sys, urllib.parse
D = os.path.dirname(os.path.abspath(__file__)); LOG = open(sys.argv[1], 'a', encoding='utf-8', buffering=1)
class H(http.server.SimpleHTTPRequestHandler):
    def do_POST(s):
        body = s.rfile.read(int(s.headers.get('content-length') or 0)).decode()
        LOG.write('### ' + urllib.parse.unquote_plus(s.path) + '\n' + body + '\n'); s.send_response(204); s.end_headers()
    def log_message(s, *a): pass
http.server.ThreadingHTTPServer(('127.0.0.1', 8765), lambda *a: H(*a, directory=D)).serve_forever()
