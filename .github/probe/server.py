# server.py FOLDER: stands for github.com and shop.example on a test machine, with the certificate in FOLDER. The file `newest` there says which version is
# the newest, and VERSION.zip is what one gets of it.
import http.server, os, ssl, sys, urllib.parse

folder = sys.argv[1]
SIGN_IN = '''<!doctype html><html lang=en><title>Sign in</title><style>body { font: 16px system-ui; margin: 40px } input { display: block; margin: 10px 0; width: 260px; height: 30px }</style><h1>Shop</h1>
<form action=/in method=post><input name=name autocomplete=username aria-label=Name><input name=password type=password autocomplete=current-password aria-label=Password><button>Sign in</button></form>
<script>const say = () => { const [n, p] = document.querySelectorAll('input'); document.title = `Sign in [${n.value}] [${p.value}]` }; addEventListener('input', say); addEventListener('change', say)</script>'''


class Answer(http.server.BaseHTTPRequestHandler):
    protocol_version = 'HTTP/1.1'

    def say(self, status, body=b'', kind='text/html; charset=utf-8', **headers):
        self.send_response(status)
        for name, value in {'Content-Type': kind, 'Content-Length': len(body), **headers}.items():
            self.send_header(name, str(value))
        self.end_headers()
        self.wfile.write(body)

    def do_GET(self):
        newest, path = open(os.path.join(folder, 'newest')).read().strip(), urllib.parse.urlsplit(self.path).path
        if self.headers.get('Host') != 'github.com':
            return self.say(200, (SIGN_IN if path == '/' else f'<!doctype html><title>Page {path[1:]}</title><h1>Page {path[1:]}</h1>').encode())
        at = '/G-man3207/Hemoglobin/releases/'
        if path == at + 'latest':
            return self.say(302, Location=f'https://github.com{at}tag/v{newest}')
        if path.startswith(at + 'tag/'):
            return self.say(200, b'<!doctype html><title>Release</title>')
        version = newest if path.startswith(at + 'latest/download/') else path.removeprefix(at + 'download/v').split('/')[0]
        file = os.path.join(folder, version + '.zip')
        if path.endswith('/hemoglobin-windows-x86_64.zip') and os.path.exists(file):
            return self.say(200, open(file, 'rb').read(), 'application/zip')
        self.say(404, b'nothing')

    def do_POST(self):
        self.rfile.read(int(self.headers.get('Content-Length', 0)))
        self.say(200, b'<!doctype html><title>Welcome</title><h1>Welcome</h1>')

    def log_message(self, how, *words):
        with open(os.path.join(folder, 'log.txt'), 'a') as f:
            f.write(f'{self.headers.get("Host") if hasattr(self, "headers") else ""} {how % words}\n')


server = http.server.ThreadingHTTPServer(('127.0.0.1', 443), Answer)
context = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
context.load_cert_chain(os.path.join(folder, 'own.pem'), os.path.join(folder, 'own.key'))
server.socket = context.wrap_socket(server.socket, server_side=True)
server.serve_forever()
