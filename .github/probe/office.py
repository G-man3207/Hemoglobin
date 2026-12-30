# office.py LOG: the computers of an office, all of them this one: a page for each address (80 and 8080), /negotiate wants a sign-in of Windows (Negotiate, NTLM), /both that or a name and a password. Notes who asked for what, and with which sign-in.
import http.server, sys, threading, socket
LOG = open(sys.argv[1], 'a', encoding='utf-8', buffering=1)
class S(http.server.BaseHTTPRequestHandler):
    protocol_version = 'HTTP/1.1'
    def do_HEAD(s): s.do_GET()
    def do_GET(s):
        host, a = s.headers.get('host'), s.headers.get('authorization') or ''
        if 'favicon' in s.path: s.send_response(404); s.send_header('content-length', '0'); s.end_headers(); return
        LOG.write('%s %s%s %s| %s\n' % (s.command, host, s.path, ('signs in with ' + a.split(' ')[0] + ' ') if a else '', 'Edge' if 'Edg/' in (s.headers.get('user-agent') or '') else 'ours')); wants = []
        if s.path.startswith(('/negotiate', '/both')) and not a.startswith('Basic'): wants = ['Negotiate', 'NTLM'] + (['Basic realm="The office"'] if 'both' in s.path else [])
        body = b'' if wants and 'empty' in s.path else ('<!doctype html><meta charset=utf-8><title>%s%s</title><h1>%s</h1>' % (host, s.path, 'You have to sign in' if wants else 'Hello from ' + host)).encode()
        s.send_response(401 if wants else 200)
        for w in wants: s.send_header('www-authenticate', w)
        s.send_header('content-type', 'text/html'); s.send_header('content-length', str(len(body))); s.end_headers()
        if s.command != 'HEAD': s.wfile.write(body)
    def log_message(s, *a): pass
class Both(http.server.ThreadingHTTPServer):
    address_family = socket.AF_INET6
    def server_bind(s): s.socket.setsockopt(socket.IPPROTO_IPV6, socket.IPV6_V6ONLY, 0); super().server_bind()
threading.Thread(target=Both(('::', 8080), S).serve_forever, daemon=True).start(); Both(('::', 80), S).serve_forever()
