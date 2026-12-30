# hasty.py LOG: pages as /NAME.ANSWERS_AFTER.PAINTS_AFTER, in ms, with a link to what stands behind the question mark, and what they heard of keys.
import http.server, sys, time, urllib.parse
LOG = open(sys.argv[1], 'a', encoding='utf-8', buffering=1)
PAGE = '''<!doctype html><meta charset=utf-8><title>%s</title><script src="/late.%s.js?%s"></script><body style="margin:0;font:20px sans-serif"><a style="display:block;width:600px;height:300px;background:#cde" href="/%s">next</a><input id=i><p>words and more words
<script>let keys = '', t
addEventListener('keydown', e => { if (e.key.length > 1 || e.ctrlKey) return; keys += e.key; clearTimeout(t); t = setTimeout(() => fetch('/keys/%s/' + encodeURIComponent(keys), { method: 'POST' }), 200) }, true)
%s</script>'''
MORE = {
    'own': '''addEventListener('keydown', e => { if (e.ctrlKey && e.key == 'k') { e.preventDefault(); const from = performance.now(); while (performance.now() - from < 400); i.focus() } }); i.oninput = () => fetch('/field/' + encodeURIComponent(i.value), { method: 'POST' })''',
    'busy': '''setInterval(() => { const from = performance.now(); while (performance.now() - from < 700); }, 710)''',
}
# What somebody clicks before the shortcut: a list that opens, a frame whose document doesn't come, and one that is busy.
PLACES = {
    'list': '<select style="position:absolute;left:0;top:0;width:600px;height:300px;font:20px sans-serif"><option>one<option>two<option>three</select>',
    'slowframe': '<iframe style="position:absolute;left:0;top:0;width:600px;height:300px" src="/never.20000.0"></iframe>',
    'busyframe': '<iframe style="position:absolute;left:0;top:0;width:600px;height:300px" src="/busy"></iframe>',
    'plainframe': '<iframe style="position:absolute;left:0;top:0;width:600px;height:300px" src="/inside"></iframe>',
}
class H(http.server.BaseHTTPRequestHandler):
    protocol_version = 'HTTP/1.1'
    def note(s, what): LOG.write('%.3f %s %s\n' % (time.time(), what, urllib.parse.unquote(s.path)))
    def do_POST(s):
        s.rfile.read(int(s.headers.get('content-length') or 0)); s.note('SAID'); s.send_response(204); s.end_headers()
    def do_GET(s):
        path, _, after = s.path[1:].partition('?'); parts = path.split('.')
        if parts[0] == 'favicon': s.send_response(404); s.send_header('content-length', '0'); s.end_headers(); return
        if parts[0] == 'late': time.sleep(int(parts[1]) / 1000); body, kind = b'', 'text/javascript'
        else:
            s.note('GET'); wait, late = (parts + ['0', '0'])[1:3]; time.sleep(int(wait) / 1000)
            body, kind = (PAGE % (parts[0], late, parts[0], after, parts[0], MORE.get(parts[0], '')) + PLACES.get(parts[0], '')).encode(), 'text/html'
        s.send_response(200); s.send_header('content-type', kind); s.send_header('cache-control', 'no-store'); s.send_header('content-length', str(len(body))); s.end_headers(); s.wfile.write(body)
    def log_message(s, *a): pass
http.server.ThreadingHTTPServer(('127.0.0.1', 8768), H).serve_forever()
