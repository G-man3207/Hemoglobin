#!/usr/bin/python3
# signin.py OUT PROGRAM...: signing in and paying in another window, in the ways that Auth0, MSAL, Firebase, Google, PayPal, 3-D Secure and older shops have. The shop is app.localhost, who one signs in with id.localhost. A real click on each button, one on "Allow"
# in the window that comes, then: what the shop heard, which windows are left and which is in front. KINDS=a,b  In a GNOME session with --unsafe-mode.
import http.server, json, os, queue, re, shutil, subprocess as sp, sys, tempfile, threading, time, urllib.parse as U
sys.stdout.reconfigure(encoding='utf-8'); sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); import hands as g
nap = time.sleep; said = queue.Queue()
OPEN = "const w = window.open(ID + '/login?how=%s&back=' + encodeURIComponent(APP + '/back?do=%s'), 'login', 'width=500,height=600,left=300,top=200'); if (!w) return say('blocked');"
WATCH = " const t = setInterval(() => { if (w.closed) { clearInterval(t); setTimeout(() => say('closed'), 300) } }, 100)"
# What the button does; what somebody does then: a = a click on Allow, w = Ctrl+W, 2 = the button once more, first.
WAYS = {
 'back with a message': (OPEN % ('redirect', 'msg') + WATCH, 'a'), 'a call of the opener': (OPEN % ('redirect', 'call') + WATCH, 'a'), 'reloads the shop': (OPEN % ('redirect', 'reload'), 'a'), 'leads the shop on': (OPEN % ('redirect', 'href'), 'a'),
 'by localStorage': (OPEN % ('redirect', 'ls') + WATCH, 'a'), 'by BroadcastChannel': (OPEN % ('redirect', 'bc') + WATCH, 'a'), 'a form back': (OPEN % ('post', 'msg') + WATCH, 'a'), 'message at once': (OPEN % ('message', '') + WATCH, 'a'),
 'msal': ("const w = window.open('about:blank', 'msal', 'width=483,height=600,top=100,left=100'); if (!w) return say('blocked'); w.location.assign(ID + '/login?how=hash&back=' + encodeURIComponent(APP + '/back?do=stay')); const t = setInterval(() => { if (w.closed) { clearInterval(t); return say('cancelled') } let h = ''; try { h = w.location.hash } catch {} if (h.includes('code')) { clearInterval(t); say('hash ' + h); w.close() } }, 50)", 'a'),
 'a frame by its name': (OPEN % ('frames', '') + WATCH, 'a'), 'firebase': (OPEN % ('firebase', '') + WATCH, 'a'), 'firebase empty first': ("const w = window.open('', 'login', 'width=500,height=600'); if (!w) return say('blocked'); w.location.href = ID + '/login?how=firebase&back='; " + WATCH, 'a'), 'firebase frame comes later': ("const i = document.createElement('iframe'); i.src = ID + '/frame'; i.style = 'position:absolute;width:0;height:0;border:0'; idf.remove(); " + OPEN % ('firebase', '') + " setTimeout(() => document.body.append(i), 400); " + WATCH, 'a'),
 'firebase and focus back': (OPEN % ('firebase', '') + " setTimeout(() => window.focus(), 700);" + WATCH, 'a'), 'brought back by focus()': ("if (window.known) return known.focus(); window.known = window.open(ID + '/login?how=redirect&back=' + encodeURIComponent(APP + '/back?do=msg'), '', 'width=500,height=600')", '2a'),
 'their own storage': (OPEN % ('channel', '') + WATCH, 'a'), 'after a request of 1.5 s': ("await fetch('/slow?1.5'); " + OPEN % ('redirect', 'msg') + WATCH, 'a'), 'after 7 s': ("await new Promise(r => setTimeout(r, 7000)); " + OPEN % ('redirect', 'msg') + WATCH, 'a'),
 'zoid': ("const w = window.open('', 'zoid', 'width=450,height=550'); if (!w) return say('blocked'); w.document.write('<title>Sign in</title><p>Loading'); w.document.close(); const f = document.createElement('form'); f.method = 'post'; f.target = 'zoid'; f.action = ID + '/login?how=redirect&back=' + encodeURIComponent(APP + '/back?do=msg'); document.body.append(f); f.submit(); f.remove();" + WATCH, 'a'),
 'given up': (OPEN % ('redirect', 'msg') + WATCH, 'w'), 'clicked twice': (OPEN % ('redirect', 'msg') + " w.focus();", '2a'), 'who hides from its opener': (OPEN.replace('/login?', '/login?coop&') % ('message', '') + WATCH, 'a'), 'a tab of its own': (OPEN.replace(", 'width=500,height=600,left=300,top=200'", '') % ('redirect', 'msg') + WATCH, 'a'),
 'a link with rel=opener': ("const a = document.createElement('a'); a.href = ID + '/login?how=redirect&back=' + encodeURIComponent(APP + '/back?do=msg'); a.target = '_blank'; a.rel = 'opener'; a.click()", 'a'), 'a form to a window': ("const f = document.createElement('form'); f.method = 'post'; f.target = 'pay'; f.action = ID + '/login?how=redirect&back=' + encodeURIComponent(APP + '/back?do=msg'); f.onsubmit = () => { window.open('', 'pay', 'width=500,height=600') }; document.body.append(f); f.requestSubmit(); f.remove()", 'a'),
 'the same tab': ("document.cookie = 'state=5; samesite=lax'; location.href = ID + '/login?how=redirect&back=' + encodeURIComponent(APP + '/back?do=here')", 'a'), 'the same tab with a form': ("document.cookie = 'state=5; samesite=lax'; location.href = ID + '/login?how=post&back=' + encodeURIComponent(APP + '/back?do=here')", 'a'),
 'a card in a frame': ("const i = document.createElement('iframe'); i.name = 'card'; i.style = 'position:absolute;left:300px;top:100px;width:500px;height:400px'; document.body.append(i); const f = document.createElement('form'); f.method = 'post'; f.target = 'card'; f.action = ID + '/login?how=post&back=' + encodeURIComponent(APP + '/back?do=parent'); document.body.append(f); f.submit()", 'f'), 'a frame that leads all on': ("const i = document.createElement('iframe'); i.style = 'position:absolute;left:300px;top:100px;width:500px;height:400px'; i.src = ID + '/login?how=top&back=' + encodeURIComponent(APP + '/back?do=here'); document.body.append(i)", 'f'),
 'a window of a frame': ("const i = document.createElement('iframe'); i.style = 'position:absolute;left:300px;top:100px;width:500px;height:400px'; i.src = ID + '/widget'; document.body.append(i)", 'fa'),
 # As PayPal does it: the window looks from outside for the frame that opened it, by a long name, and what it finds has to be the one that writes to it.
 'a payment frame': ("const i = document.createElement('iframe'); i.name = LONG; i.style = 'position:absolute;left:300px;top:100px;width:500px;height:400px'; i.src = ID + '/pay'; document.body.append(i)", 'fa')}
APP = '''<!doctype html><title>shop</title><body style="margin:0">''' + ''.join(f'<button style="position:absolute;left:10px;top:{4 + 24 * i}px;width:220px;height:22px" onclick="go({i})">{n}</button>' for i, n in enumerate(WAYS)) + '''<iframe name=idframe id=idf src="http://id.localhost:PORT/frame" style="position:absolute;width:0;height:0;border:0"></iframe><script>
const LONG = 'pay_' + 'x'.repeat(12000) + '_end', APP = location.origin, ID = APP.replace('app.', 'id.'), say = x => fetch('/say?' + encodeURIComponent(x)); window.signedIn = c => say('called ' + c)
addEventListener('message', e => say('message ' + JSON.stringify(e.data) + ' from ' + new URL(e.origin).hostname)); addEventListener('storage', e => { if (e.key == 'code') say('storage ' + e.newValue) }); addEventListener('resize', () => say('inner ' + innerWidth + ' ' + innerHeight)); new BroadcastChannel('auth').onmessage = e => say('channel ' + e.data)
const DO = [''' + ','.join('async () => { ' + c + ' }' for c, _ in WAYS.values()) + ''']; const go = i => DO[i]().catch(e => say('threw ' + e)); if (location.search) say('came to ' + location.search); if (performance.getEntriesByType('navigation')[0].type == 'reload') say('loaded again')</script>'''
BACK = '''<!doctype html><title>back</title>thank you<script>const APP = location.origin, code = new URLSearchParams(location.search).get('code') ?? 'POSTED', say = x => navigator.sendBeacon('/say?' + encodeURIComponent(x))
const DO = { msg() { opener.postMessage({ code }, APP); close() }, call() { opener.signedIn(code); close() }, reload() { opener.location.reload(); close() }, href() { opener.location.href = '/app?signed=' + code; close() }, ls() { localStorage.setItem('code', code + ' ' + Date.now()); close() },
 bc() { new BroadcastChannel('auth').postMessage(code); setTimeout(close, 100) }, stay() {}, parent() { parent.postMessage({ code }, APP) }, here() { say('here ' + code + ' cookies ' + document.cookie + ' sent COOKIES'); setTimeout(() => location.href = '/app', 300) } }
try { DO[new URLSearchParams(location.search).get('do')]() } catch (e) { say('threw ' + e) }</script>'''
LOGIN = '''<!doctype html><title>Sign in</title><style>body{margin:0}button{width:100vw;height:100vh;font:30px sans-serif}</style><button onclick="allow()">Allow</button><script>const q = new URLSearchParams(location.search), back = q.get('back'), url = new URL(back || location.href); url.searchParams.set('code', '7')
const allow = () => { const how = q.get('how'); if (how == 'redirect') location.href = '/ok?to=' + encodeURIComponent(url); if (how == 'hash') location.href = '/ok?to=' + encodeURIComponent(back + '#code=7'); if (how == 'message') { if (!opener) return fetch('/say?no%20opener'); opener.postMessage({ code: 7 }, '*'); close() }
 if (how == 'post') { const f = document.createElement('form'); f.method = 'post'; f.action = back; f.innerHTML = '<input name=code value=7>'; document.body.append(f); f.submit() } if (how == 'frames') { opener.frames['idframe'].postMessage('7', '*'); setTimeout(close, 100) }
 // As in the script of Firebase's own page: which frame of the opener has my address?
 if (how == 'firebase') { let n = 0; for (let i = 0; i < opener.frames.length; i++) { const f = opener.frames[i]; try { if (new URL(f.location.href).pathname == '/frame') { f.postMessage('7', f.location.origin); n++ } } catch {} } if (!n) return fetch('/say?no%20frame'); setTimeout(close, 100) }
 if (how == 'channel') { localStorage.setItem('mine', Date.now()); new BroadcastChannel('id').postMessage('7'); setTimeout(close, 200) } if (how == 'top') top.location.href = url }</script>'''
FRAME = '''<script>addEventListener('message', e => { if (e.data == '7') parent.postMessage({ by_frame: 7 }, '*') }); new BroadcastChannel('id').onmessage = e => parent.postMessage({ by_channel: e.data }, '*'); addEventListener('storage', e => parent.postMessage({ by_storage: e.key }, '*'))</script>'''
WIDGET = '''<title>widget</title><style>body{margin:0}button{width:100vw;height:100vh}</style><button onclick="window.open('/login?how=message', 'w', 'width=500,height=600')">Sign in</button><script>addEventListener('message', e => parent.postMessage({ widget: e.data }, '*'))</script>'''
PAY = '''<title>pay</title><style>body{margin:0}button{width:100vw;height:100vh}</style><button onclick="w = window.open('/till', 'till', 'width=500,height=600')">Pay</button><script>let w; addEventListener('message', e => parent.postMessage({ paid: e.data, same: e.source === w }, '*'))</script>'''
TILL = '''<!doctype html><title>Sign in</title><style>body{margin:0}button{width:100vw;height:100vh;font:30px sans-serif}</style><button onclick="allow()">Pay</button><script>const allow = () => { const shop = opener.top, f = shop.frames['pay_' + 'x'.repeat(12000) + '_end']; (f ?? opener).postMessage([f === opener, shop !== opener, shop === opener.parent, shop.length], '*'); setTimeout(close, 100) }</script>'''
class Web(http.server.BaseHTTPRequestHandler):
    def log_message(self, *a): pass
    def put(self, b, *heads):
        b = b.encode(); self.send_response(200); self.send_header('content-type', 'text/html;charset=utf-8'); self.send_header('content-length', str(len(b)))
        for k, v in heads: self.send_header(k, v)
        self.end_headers()
        try: self.wfile.write(b)
        except OSError: pass
    def do_GET(self):
        p, _, q = self.path.partition('?')
        if p == '/say': said.put(U.unquote(q)); self.put('')
        elif p == '/pay': self.put(PAY)
        elif p == '/till': self.put(TILL)
        elif p == '/app': self.put(APP.replace('PORT', str(web.server_port)))
        elif p == '/login': self.put(LOGIN, *([('cross-origin-opener-policy', 'same-origin')] if 'coop' in q else []))
        elif p == '/back': self.put(BACK.replace('COOKIES', self.headers.get('cookie') or 'none').replace('POSTED', 'none'))
        elif p == '/ok': self.send_response(302); self.send_header('location', dict(U.parse_qsl(q))['to']); self.send_header('content-length', '0'); self.end_headers()
        elif p == '/frame': self.put(FRAME)
        elif p == '/widget': self.put(WIDGET)
        elif p == '/slow': nap(float(q)); self.put('')
        else: self.put('')
    def do_POST(self):
        b = self.rfile.read(int(self.headers.get('content-length') or 0)).decode(); p = self.path.partition('?')[0]
        if p == '/back': self.put(BACK.replace('COOKIES', self.headers.get('cookie') or 'none').replace('POSTED', 'by post ' + dict(U.parse_qsl(b)).get('code', 'none')))
        elif p == '/say': said.put(U.unquote(self.path.partition('?')[2])); self.put('')
        else: self.do_GET()
web = http.server.ThreadingHTTPServer(('127.0.0.1', 0), Web); web.daemon_threads = True; web.handle_error = lambda *a: None; threading.Thread(target=web.serve_forever, daemon=True).start(); AT = f'http://app.localhost:{web.server_port}/app'
out = sys.argv[1]
END = re.compile(r' [-\u2014] (Hemoglobin.*|Google Chrome|(Personal|Profile 1) - Microsoft.*|Microsoft.*)$'); EACH = g.c.WINFUNCTYPE(g.c.c_int, g.c.c_void_p, g.c.c_void_p)
def wins():
    out, front = [], g.u.GetForegroundWindow()
    def each(w, m):
        k, t = g.c.create_unicode_buffer(100), g.c.create_unicode_buffer(400); g.u.GetClassNameW(w, k, 100); g.u.GetWindowTextW(w, t, 400)
        if g.u.IsWindowVisible(w) and k.value in ('Hemoglobin', 'Chrome_WidgetWin_1') and t.value: out.append([END.sub('', t.value), w == front, *g.frame(w), w])
        return 1
    g.u.EnumWindows(EACH(each), None); return out
def lay(w, x, y, wide, high):
    """So that what one sees of it is there: around that Windows has some more."""
    g.u.ShowWindow(w, 9); o = g.wt.RECT(); g.u.GetWindowRect(w, g.c.byref(o)); r = g.frame(w); g.u.SetWindowPos(w, None, x - r[0] + o.left, y - r[1] + o.top, wide + o.right - o.left - r[2], high + o.bottom - o.top - r[3], 0x14)
def hit(x, y): g.u.SetCursorPos(int(x), int(y)); g.u.mouse_event(1, 0, 0, 0, 0); nap(0.1); g.u.mouse_event(2, 0, 0, 0, 0); nap(0.03); g.u.mouse_event(4, 0, 0, 0, 0)
def heard():
    got = []
    while not said.empty(): got.append(said.get())
    return got
names = [n for n in WAYS if n in os.environ.get('KINDS', ','.join(WAYS)).split(',')]
for prog in sys.argv[2:]:
    who = next((x for x in ('chrome', 'edge') if x in prog.lower()), None) or os.path.basename(os.path.dirname(prog))
    for name in names:
        home = tempfile.mkdtemp(prefix='si-'); env = {**os.environ, 'LOCALAPPDATA': home, **{f'XDG_{k}_HOME': f'{home}/{k}' for k in ('CONFIG', 'DATA', 'CACHE', 'STATE')}}; i = list(WAYS).index(name)
        args = [prog, f'--user-data-dir={home}/c', '--no-first-run', '--no-default-browser-check', AT] if who in ('chrome', 'edge') else [prog, AT]
        p = sp.Popen(args, env=env, stdout=sp.DEVNULL, stderr=sp.DEVNULL)
        for _ in range(60):
            nap(0.25)
            if any(w[0].startswith('shop') for w in wins()): break
        nap(1.5); shop = next((w for w in wins() if w[0].startswith('shop')), None)
        if not shop: print(f'{who:7}{name:28} NO SHOP: {wins()}', flush=True); p.kill(); continue
        lay(shop[6], 700, 60, 1100, 950); g.bring(shop[6]); nap(0.8); size = [x for x in heard() if x.startswith('inner')]; wide, high = (int(x) for x in size[-1].split()[1:]) if size else (1084, 761); x0, y0, w0, h0 = g.frame(shop[6]); edge = (w0 - wide) // 2
        top = y0 + h0 - high - edge; button = (x0 + edge + 120, top + 4 + 24 * i + 11)
        hit(*button); nap(9 if name == 'after 7 s' else 3 if 'request' in name else 1.6); steps = []
        for c in WAYS[name][1]:
            if c == '2': hit(*button); nap(1.2)
            if c == 'f': hit(x0 + edge + 550, top + 300); nap(1.6)
            if c in 'aw':
                w = next((w for w in wins() if w[0].startswith('Sign in') and w[1]), None) or next((w for w in wins() if w[0].startswith('Sign in')), None); steps.append(f'{w[4]}x{w[5]}' if w else 'NO WINDOW')
                if w and c == 'a': hit(w[2] + w[4] // 2, w[3] + w[5] // 2 + 40)
                if w and c == 'w': [g.press(*x) for x in ((0x11, 1), (0x57, 1), (0x57, 0), (0x11, 0))]
                nap(1.8)
        g.picture(300, 60, 1600, 1000, f'{out}/{who}-{i:02}.png')
        print(f'{who:7}{name:28}{" ".join(steps):10} | {" + ".join(heard())[:200] or "NOTHING HEARD"} | {", ".join(("*" if w[1] else "") + w[0][:24] for w in wins())}', flush=True)
        [sp.run(['taskkill', '/F', '/T', '/IM', x], capture_output=True) for x in ('hemo.exe', 'chrome.exe', 'msedge.exe')]; p.wait(); shutil.rmtree(home, ignore_errors=True); nap(0.4)
