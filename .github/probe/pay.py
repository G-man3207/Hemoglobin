# pay.py OUT PROGRAM...: PayPal's own buttons on a little page (fresh's, exp/fresh/pay/paypal.html). A click on the yellow one: what its window shows after 3 and 12 seconds, and what the shop hears once somebody closes it.
import hands as g, http.server, os, queue, re, shutil, subprocess as sp, sys, tempfile, threading, time, urllib.parse as U
nap = time.sleep; said = queue.Queue(); out = sys.argv[1]
SHOP = '''<!doctype html><title>shop</title><body style="font:20px sans-serif"><h1>A little shop</h1><p id=s>nothing yet</p><div id=b style="width:400px"></div>
<script src="https://www.paypal.com/sdk/js?client-id=test&currency=USD&components=buttons"></script>
<script>const say = x => { s.textContent += ' | ' + x; fetch('/say?' + encodeURIComponent(x)) }; paypal.Buttons({ createOrder: (d, a) => a.order.create({ purchase_units: [{ amount: { value: '1.00' } }] }), onCancel: () => say('cancelled'), onError: e => say('error ' + e), onClick: d => say('clicked ' + d.fundingSource) }).render('#b').then(() => say('there'))</script>'''
class Web(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        p, _, q = self.path.partition('?'); b = SHOP.encode() if p == '/' else b''
        if p == '/say': said.put(U.unquote(q))
        self.send_response(200); self.send_header('content-type', 'text/html; charset=utf-8'); self.send_header('content-length', str(len(b))); self.end_headers(); self.wfile.write(b)
    def log_message(self, *a): pass
web = http.server.ThreadingHTTPServer(('127.0.0.1', 0), Web); web.daemon_threads = True; threading.Thread(target=web.serve_forever, daemon=True).start(); AT = f'http://127.0.0.1:{web.server_port}/'
END = re.compile(r' [-\u2014] (Hemoglobin.*|Google Chrome|(Personal|Profile 1) - Microsoft.*|Microsoft.*)$'); EACH = g.c.WINFUNCTYPE(g.c.c_int, g.c.c_void_p, g.c.c_void_p)
def wins():
    found, front = [], g.u.GetForegroundWindow()
    def each(w, m):
        k, t = g.c.create_unicode_buffer(100), g.c.create_unicode_buffer(400); g.u.GetClassNameW(w, k, 100); g.u.GetWindowTextW(w, t, 400)
        if g.u.IsWindowVisible(w) and k.value in ('Hemoglobin', 'Chrome_WidgetWin_1') and t.value: found.append([END.sub('', t.value), w == front, *g.frame(w), w])
        return 1
    g.u.EnumWindows(EACH(each), None); return found
def lay(w, x, y, wide, high):
    g.u.ShowWindow(w, 9); o = g.wt.RECT(); g.u.GetWindowRect(w, g.c.byref(o)); r = g.frame(w); g.u.SetWindowPos(w, None, x - r[0] + o.left, y - r[1] + o.top, wide + o.right - o.left - r[2], high + o.bottom - o.top - r[3], 0x14)
def hit(x, y): g.u.SetCursorPos(int(x), int(y)); g.u.mouse_event(1, 0, 0, 0, 0); nap(0.1); g.u.mouse_event(2, 0, 0, 0, 0); nap(0.03); g.u.mouse_event(4, 0, 0, 0, 0)
def heard():
    got = []
    while not said.empty(): got.append(said.get())
    return got
def yellow(p, x0, y0):
    """The middle of the first wide yellow thing in a picture."""
    w, h, row, _, q, _ = p
    for y in range(0, h, 4):
        run = 0
        for x in range(0, w, 4):
            r, gr, b = q[y * row + x * 4], q[y * row + x * 4 + 1], q[y * row + x * 4 + 2]
            run = run + 4 if r > 235 and 170 < gr < 225 and b < 130 else 0
            if run > 140: return x0 + x - 70, y0 + y + 14
def front_colours(w):
    """How many colours are in the middle of a window: a white one has one."""
    p = g.picture(w[2] + 20, w[3] + 90, max(50, w[4] - 40), max(50, w[5] - 130), f'{out}/x.png'); return len({bytes(p[4][i:i + 3]) for i in range(0, len(p[4]), 4 * 37)})
for prog in sys.argv[2:]:
    who = next((x for x in ('chrome', 'edge') if x in prog.lower()), None) or os.path.basename(os.path.dirname(prog)); home = tempfile.mkdtemp(prefix='pay-'); env = {**os.environ, 'LOCALAPPDATA': home}
    p = sp.Popen([prog, f'--user-data-dir={home}/c', '--no-first-run', '--no-default-browser-check', AT] if who in ('chrome', 'edge') else [prog, AT], env=env, stdout=sp.DEVNULL, stderr=sp.DEVNULL)
    for _ in range(80):
        nap(0.25)
        if any(w[0].startswith('shop') for w in wins()): break
    nap(1); shop = next((w for w in wins() if w[0].startswith('shop')), None)
    if not shop: print(f'{who}: NO SHOP: {wins()}', flush=True); p.kill(); continue
    lay(shop[6], 60, 40, 1000, 900); g.bring(shop[6]); got = []
    for _ in range(160):
        nap(0.25); got += heard()
        if 'there' in got: break
    nap(4); x0, y0, w0, h0 = g.frame(shop[6]); at = yellow(g.picture(x0, y0, w0, h0, f'{out}/{who}-1-shop.png'), x0, y0); print(f'{who}: the shop heard {got}, the yellow button is at {at}', flush=True)
    if at:
        hit(*at)
        for k, s in ((2, 3), (3, 9)):
            nap(s); g.picture(0, 0, 1920, 1080, f'{out}/{who}-{k}-{s}s.png'); new = [w for w in wins() if not w[0].startswith('shop')]; print(f'  after {3 if k == 2 else 12} s: {", ".join(("*" if w[1] else "") + repr(w[0][:60]) + f" {w[4]}x{w[5]}, {front_colours(w)} colours" for w in new) or "NO WINDOW"} | heard {heard()}', flush=True)
        if new: g.bring(new[0][6]); [g.press(*x) for x in ((0x11, 1), (0x57, 1), (0x57, 0), (0x11, 0))]
        nap(3); g.picture(0, 0, 1920, 1080, f'{out}/{who}-4-closed.png'); print(f'  closed: {", ".join(("*" if w[1] else "") + repr(w[0][:60]) for w in wins())} | heard {heard()}', flush=True)
    [sp.run(['taskkill', '/F', '/T', '/IM', x], capture_output=True) for x in ('hemo.exe', 'chrome.exe', 'msedge.exe')]; p.wait(); shutil.rmtree(home, ignore_errors=True); nap(1)
