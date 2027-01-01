# drafts.py LOG: a form at /form?NAME that says what stands in it 1.5 s after it is there, and at each F8. It gives a cookie that ends with the browser. LOG: each request for a page with its cookies, and what the forms say.
import http.server, sys, urllib.parse
LOG = open(sys.argv[1], 'a', encoding='utf-8', buffering=1)
FORM = '''<!doctype html><meta charset=utf-8><title>Form %s</title><style>body { font: 18px sans-serif } input, textarea, select, div[contenteditable] { font: inherit; display: block; margin: 4px } div[contenteditable] { border: 1px solid; width: 400px; min-height: 24px }</style>
<form id=f autocomplete=on><input id=name name=name autofocus><textarea id=text name=text rows=2 cols=40></textarea><input type=checkbox id=tick name=tick><select id=list name=list><option>Apples<option>Beans<option>Pears</select><input type=date id=date name=date><input type=range id=slide name=slide min=0 max=10 value=2><div id=editor contenteditable></div><input type=password id=secret name=secret autocomplete=off><input id=code name=code autocomplete=one-time-code><input id=card name=card autocomplete=cc-number></form>
<script>
const $ = id => document.getElementById(id), tell = when => fetch('/said', { method: 'POST', body: when + ' ' + JSON.stringify({ name: $('name').value, text: $('text').value, tick: $('tick').checked, list: $('list').value, date: $('date').value, slide: $('slide').value, editor: $('editor').textContent, secret: $('secret').value.length, code: $('code').value, card: $('card').value, basket: sessionStorage.basket ?? null }) });
const all = ['name', 'text', 'tick', 'list', 'date', 'slide', 'editor', 'secret', 'code', 'card']; let now = 0; addEventListener('keydown', e => { if (e.key === 'F9') { e.preventDefault(); now = (now + 1) % all.length; $(all[now]).focus() } });
addEventListener('keydown', e => { if (e.key === 'F8') { e.preventDefault(); sessionStorage.basket = '3 pears'; tell('typed') } }); addEventListener('load', () => setTimeout(() => tell('there'), 1500))
</script>'''
class H(http.server.BaseHTTPRequestHandler):
    def do_POST(s):
        LOG.write('SAYS ' + s.rfile.read(int(s.headers.get('content-length') or 0)).decode() + '\n'); s.send_response(204); s.end_headers()
    def do_GET(s):
        path = urllib.parse.unquote(s.path)
        if 'favicon' in path: s.send_response(404); s.send_header('Content-Length', '0'); s.end_headers(); return
        LOG.write('GET %s with %s\n' % (path, s.headers.get('cookie') or 'no cookie')); body = FORM.replace('%s', path.split('?')[-1]).encode()
        s.send_response(200); s.send_header('Content-Type', 'text/html; charset=utf-8'); s.send_header('Content-Length', str(len(body)))
        if path.endswith('first'): s.send_header('Set-Cookie', 'signed=in; Path=/')
        s.end_headers(); s.wfile.write(body)
    def log_message(s, *a): pass
http.server.ThreadingHTTPServer(('127.0.0.1', 8765), H).serve_forever()
