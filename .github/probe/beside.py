# beside.py: a page in Chrome, Edge and ours one after another, each in a window at the same place, and what the page says of itself (win4, 2 January 2027). `for who, b in browsers(PAGE): b.at(x, y)` puts the mouse on a point of the page; `b.said` is what the page posts to /said; `b.ask(js)` has the page run a script and answers what it gives.
import ctypes, http.server, json, os, subprocess as sp, sys, tempfile, threading, time
sys.stdout.reconfigure(encoding='utf-8'); HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE); import hands as g
u = g.u; P = 28451; WHO = [x.split('=', 1) for x in sys.argv[1:]]; LEFT, MIDDLE, RIGHT = (2, 4), (32, 64), (8, 16)
# The page asks for its next script all the time; what comes of it goes back.
LISTEN = '''<script>(async () => { for (;;) { try { const r = await (await fetch('/next' + location.search)).json(); if (r) { let a; try { a = await (0, eval)(r) } catch (e) { a = 'threw ' + e } await fetch('/gave', { method: 'POST', body: JSON.stringify(a === undefined ? null : a) }) } } catch (e) { await new Promise(r => setTimeout(r, 200)) } } })(); onload = onresize = () => document.title = 'beside ' + innerHeight</script>'''
class State: page = ''; ask = None; gave = None; said = []; who = ''
class Site(http.server.BaseHTTPRequestHandler):
    def log_message(self, *a): pass
    def answer(self, body, kind='text/html; charset=utf-8'): self.send_response(200); self.send_header('Content-Type', kind); self.send_header('Cache-Control', 'no-store'); self.send_header('Content-Length', str(len(body))); self.end_headers(); self.wfile.write(body)
    def do_GET(self):
        if not self.path.startswith('/next'): return self.answer((State.page + LISTEN).encode())
        # The page of the browser before this one may still ask, and its answer would be lost.
        who = self.path.partition('?')[2]
        for _ in range(100):
            if State.ask is not None and who == State.who: a, State.ask = State.ask, None; return self.answer(json.dumps(a).encode(), 'application/json')
            time.sleep(.02)
        self.answer(b'null', 'application/json')
    def do_POST(self):
        x = json.loads(self.rfile.read(int(self.headers['Content-Length']))); self.answer(b'')
        if self.path == '/gave': State.gave = (x,)
        else: State.said.append(x)
def every(kinds):
    found = []; Each = ctypes.WINFUNCTYPE(ctypes.c_int, ctypes.c_void_p, ctypes.c_void_p)
    def each(w, _):
        k = ctypes.create_unicode_buffer(60); u.GetClassNameW(w, k, 60)
        if k.value.startswith(kinds) and u.IsWindowVisible(w): found.append(w)
        return 1
    u.EnumWindows(Each(each), None); return found
def title(w): t = ctypes.create_unicode_buffer(400); u.GetWindowTextW(w, t, 400); return t.value
def button(b, down): u.mouse_event(b[0 if down else 1], 0, 0, 0, 0)
class Browser:
    def at(s, x, y): u.SetCursorPos(int(s.left + x), int(s.top + y)); u.mouse_event(1, 0, 0, 0, 0); time.sleep(.03)
    def click(s, x, y, n=1, b=LEFT):
        s.at(x, y)
        for _ in range(n): button(b, 1); time.sleep(.02); button(b, 0); time.sleep(.06)
        time.sleep(.25)
    def ask(s, js):
        State.gave = None; State.ask = js
        for _ in range(200):
            if State.gave is not None: return State.gave[0]
            time.sleep(.02)
        return 'NO ANSWER'
def write(text):
    for ch in text:
        k = u.VkKeyScanW(ord(ch)); vk, shift = k & 0xFF, k & 0x100
        if shift: g.press(0x10, 1)
        g.press(vk, 1); time.sleep(.012); g.press(vk, 0)
        if shift: g.press(0x10, 0)
        time.sleep(.01)
def browsers(page):
    State.page = page; server = http.server.ThreadingHTTPServer(('127.0.0.1', P), Site); threading.Thread(target=server.serve_forever, daemon=True).start()
    for who, program in WHO:
        mine = who in ('next', 'old'); KIND = ('Hemoglobin',) if mine else ('Chrome_WidgetWin',); home = tempfile.mkdtemp(); before = every(KIND); State.said = []; State.who = who; b = Browser()
        p = sp.Popen([program, *([] if mine else ['--user-data-dir=' + home, '--no-first-run', '--no-default-browser-check']), f'http://127.0.0.1:{P}/?{who}'], env={**os.environ, 'LOCALAPPDATA': home} if mine else None, stderr=sp.DEVNULL)
        for _ in range(120):
            new = [w for w in every(KIND) if w not in before and title(w).startswith('beside')]
            if new: break
            time.sleep(.25)
        if not new: print(f'=== {who}: no window'); continue
        w = b.w = new[0]; time.sleep(2); u.SetWindowPos(w, None, 20, 20, 1000, 720, 0x40); time.sleep(1.5); g.all_ours = lambda: [w]; g.bring(w); time.sleep(.3)
        r = b.frame = g.frame(w); b.left, b.top = b.ask('[(outerWidth - innerWidth) / 2, innerHeight]'); b.top = r[1] + r[3] - b.top; b.left = r[0] + (1 if mine else 0); print(f'=== {who}', flush=True)
        # Where the page begins to the left, asked with the mouse itself.
        b.ask('void addEventListener("mousemove", e => window.lastAt = [e.clientX, e.clientY])'); b.at(300, 300); time.sleep(.2); b.at(310, 310); time.sleep(.2); got = b.ask('window.lastAt')
        if isinstance(got, list): b.left += 310 - got[0]; b.top += 310 - got[1]
        yield who, b
        sp.run(['taskkill', '/T', '/F', '/PID', str(p.pid)], capture_output=True); [sp.run(['taskkill', '/F', '/IM', f], capture_output=True) for f in ('hemo.exe', 'chrome.exe', 'msedge.exe')]; time.sleep(1.5)
