# day.py LOG: pages for a day with 0.8.1 at http://127.0.0.1:8765. /p/NAME is a page called NAME, /new has everything to press, /big.txt and /two.txt are files to save. What a page says goes into LOG.
import http.server, sys, time
LOG = open(sys.argv[1], 'a', encoding='utf-8', buffering=1)
NEW = '''<!doctype html><html lang=en><meta charset=utf-8><title>New things</title><style>body { margin: 0; font: 20px/30px sans-serif } body > * { position: absolute; margin: 0; left: 20px } button, a, textarea, #ed { width: 420px; height: 34px; box-sizing: border-box } #ed, textarea { border: 1px solid; font: inherit; resize: none; overflow: hidden }</style>
<button id=hold style="top:10px">count</button><a id=link href="#" style="top:50px">a link</a><button id=asks style="top:90px">asks</button>
<div id=ed contenteditable style="top:130px"></div><textarea id=ta style="top:170px"></textarea>
<p id=word style="top:210px" lang=ja>検索 会社概要</p><a id=save1 href="/big.txt" download style="top:250px">big</a><a id=save2 href="/two.txt" download style="top:290px">two</a>
<script>let n = 0, l = 0, q = 0; const say = s => fetch('/say', { method: 'POST', body: 'new ' + s })
hold.onclick = () => say('held ' + ++n); link.onclick = e => { e.preventDefault(); say('link ' + ++l) }; asks.onclick = () => { ++q; const r = confirm('Is that so?'); say('asked ' + q + ' ' + r) }
ed.oninput = () => say('ed ' + ed.innerHTML); ta.oninput = () => say('ta ' + ta.value)
document.onselectionchange = () => { const s = getSelection() + ''; if (s) say('selected ' + s) }
onload = () => say('places ' + [innerWidth, innerHeight].join(' ') + ' ' + ['hold', 'link', 'asks', 'ed', 'ta', 'word', 'save1', 'save2'].map(k => { const r = document.getElementById(k).getBoundingClientRect(); return k + '=' + [r.x, r.y, r.width, r.height].map(Math.round).join(' ') }).join(';'))
</script>'''
SHEETS = '<!doctype html><meta charset=utf-8><title>Four sheets</title><style>h1 { break-after: page; font-size: 90px }</style><h1>Sheet 1</h1><h1>Sheet 2</h1><h1>Sheet 3</h1><h1>Sheet 4</h1>'
class H(http.server.BaseHTTPRequestHandler):
    protocol_version = 'HTTP/1.1'
    def give(s, body, kind='text/html; charset=utf-8', more=()):
        b = body.encode() if isinstance(body, str) else body; s.send_response(200); s.send_header('Content-Type', kind); s.send_header('Content-Length', str(len(b))); [s.send_header(*m) for m in more]; s.end_headers(); s.wfile.write(b)
    def do_POST(s):
        LOG.write(s.rfile.read(int(s.headers.get('content-length') or 0)).decode() + '\n'); s.send_response(204); s.end_headers()
    def do_GET(s):
        p = s.path.split('?')[0]
        try:
            if p.startswith('/p/'): LOG.write('GET %s\n' % p); s.give('<!doctype html><title>%s</title><h1>%s</h1><p>all about %s' % ((p[3:],) * 3))
            elif p == '/new': s.give(NEW)
            elif p == '/sheets': s.give(SHEETS)
            elif p in ('/big.txt', '/two.txt'): s.give('x' * 5000, 'text/plain')
            else: s.send_response(404); s.send_header('Content-Length', '0'); s.end_headers()
        except OSError: pass
    def log_message(s, *a): pass
http.server.ThreadingHTTPServer(('127.0.0.1', 8765), H).serve_forever()
