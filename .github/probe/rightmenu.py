# rightmenu.py NAME=PROGRAM... (win4, 2 January 2027): every event of the right button, of the menu key and of a finger held down, in the page's own order; ^ is where the button, key or finger went up. With real hands. menu: how many windows more than before there are while it is held, and after.
import ctypes, http.server, json, os, subprocess as sp, sys, tempfile, threading, time
sys.stdout.reconfigure(encoding='utf-8'); HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE); import hands as g
P = 28441; WHO = [x.split('=', 1) for x in sys.argv[1:]]; ONLY = (os.environ.get('ONLY') or '').split(); SAID = []; u = g.u
ROWS = 'a b field link nodown noup nomenu noptr gone last nokd noku'.split()
PAGE = '''<!doctype html><meta charset=utf-8><title>menu</title><style>body { margin: 0; height: 610px } body > * { position: absolute; left: 0; width: 500px; height: 40px; font: 20px/40px Arial; box-sizing: border-box }</style>''' + ''.join(
    f'<{t} id={i} style="top: {k * 50}px"{m}</{t.split()[0]}>' for k, (i, t, m) in enumerate([('a', 'div', '>kettle drum words'), ('b', 'div', '>second row'), ('field', 'textarea', '>some words here'), ('link', 'a href=#x', '>a link'), ('nodown', 'div', '>mousedown prevented'), ('noup', 'div', '>mouseup prevented'),
    ('nomenu', 'div', '>contextmenu prevented'), ('noptr', 'div', '>pointerdown prevented'), ('gone', 'div', '>goes at the press'), ('last', 'div', '>last row'), ('nokd', 'textarea', '>keydown prevented'), ('noku', 'textarea', '>keyup prevented')])) + '''<script>let n = 0, moved = false
const say = (what, e) => fetch('/said', { method: 'POST', keepalive: true, body: JSON.stringify([n++, Date.now(), what + ' ' + (e.target.id || e.target.nodeName || '-') + (e.button === undefined ? ' ' + e.key : ` ${e.button}/${e.buttons} ${e.detail} ${Math.round(e.clientX)},${Math.round(e.clientY)}`) + (e.pointerType && e.pointerType !== 'mouse' ? ' ' + e.pointerType : '')]) })
for (const t of ['pointerdown', 'pointerup', 'pointercancel', 'mousedown', 'mouseup', 'click', 'auxclick', 'contextmenu', 'keydown', 'keyup', 'dragstart', 'focusin', 'touchstart', 'touchend']) addEventListener(t, e => { moved = false; say(t, e); if (e.target.id === { mousedown: 'nodown', mouseup: 'noup', contextmenu: 'nomenu', pointerdown: 'noptr', keydown: 'nokd', keyup: 'noku' }[t]) e.preventDefault(); if (t === 'mousedown' && e.target.id === 'gone') e.target.remove() }, true)
addEventListener('pointermove', e => { if (e.buttons && !moved) { moved = true; say('moves', e) } }, true)
document.addEventListener('selectionchange', () => say('selects "' + String(getSelection()).slice(0, 20) + '"', {}))
addEventListener('blur', () => say('blur', {})); addEventListener('focus', () => say('focus', {})); onload = onresize = () => { document.title = 'menu ' + innerHeight }
</script>'''
class Site(http.server.BaseHTTPRequestHandler):
    def log_message(self, *a): pass
    def answer(self, body): self.send_response(200); self.send_header('Content-Type', 'text/html; charset=utf-8'); self.send_header('Content-Length', str(len(body))); self.end_headers(); self.wfile.write(body)
    def do_GET(self): self.answer(PAGE.encode())
    def do_POST(self): SAID.append(json.loads(self.rfile.read(int(self.headers['Content-Length'])))); self.answer(b'')
threading.Thread(target=http.server.ThreadingHTTPServer(('127.0.0.1', P), Site).serve_forever, daemon=True).start()
def every(kinds):
    found = []; Each = ctypes.WINFUNCTYPE(ctypes.c_int, ctypes.c_void_p, ctypes.c_void_p)
    def each(w, _):
        k = ctypes.create_unicode_buffer(60); u.GetClassNameW(w, k, 60)
        if k.value.startswith(kinds) and u.IsWindowVisible(w): found.append(w)
        return 1
    u.EnumWindows(Each(each), None); return found
def title(w): t = ctypes.create_unicode_buffer(400); u.GetWindowTextW(w, t, 400); return t.value
LEFT, MIDDLE, RIGHT = (2, 4), (32, 64), (8, 16)
def to(x, y): u.SetCursorPos(x, y); u.mouse_event(1, 0, 0, 0, 0); time.sleep(.06)
def button(b, down): u.mouse_event(b[0 if down else 1], 0, 0, 0, 0)
for who, program in WHO:
    KIND = ('Hemoglobin',) if who in ('next', 'old') else ('Chrome_WidgetWin',); home = tempfile.mkdtemp(); before = every(KIND); at = f'http://127.0.0.1:{P}/'
    b = sp.Popen([program, *([] if who in ('next', 'old') else ['--user-data-dir=' + home, '--no-first-run', '--no-default-browser-check']), at], env={**os.environ, 'LOCALAPPDATA': home} if who in ('next', 'old') else None, stderr=sp.DEVNULL)
    for _ in range(120):
        new = [w for w in every(KIND) if w not in before and title(w).startswith('menu')]
        if new: break
        time.sleep(.25)
    if not new: print(f'=== {who}: no window'); continue
    w = new[0]; time.sleep(2); u.SetWindowPos(w, None, 20, 20, 1000, 720, 0x40); time.sleep(1.5); g.all_ours = lambda: [w]; g.bring(w); time.sleep(.3)
    r = g.frame(w); high = int(title(w).split()[1]); top = r[1] + r[3] - high; X = r[0] + 60; Y = lambda row: top + ROWS.index(row) * 50 + 20; to(X + 560, top + 515); button(LEFT, 1); button(LEFT, 0); time.sleep(.5)
    print(f'=== {who}: page at {r[0]},{top}, {high} high', flush=True)
    def case(name, down, up, hold=.45, keep=False):
        """`down` presses, `up` lets go. What came before that by the page's clock stands before the ^."""
        if ONLY and not any(o in name for o in ONLY): return
        if u.GetForegroundWindow() != w and 'open' not in name and 'again' not in name: print(f'  (in front was {g.who()})'); g.bring(w); time.sleep(.3)
        del SAID[:]; had = len(every(KIND + ('#32768',))); down(); time.sleep(hold); held = len(every(KIND + ('#32768',))) - had; t = time.time() * 1000; up(); time.sleep(.6); after = len(every(KIND + ('#32768',))) - had
        said = sorted(SAID); one = [x[2] for x in said if x[1] < t]; two = [x[2] for x in said if x[1] >= t]
        print(f'  {name}: {" | ".join(one)} ^ {" | ".join(two)}   [menu {held} ^ {after}]', flush=True)
        if name in ('plain', 'a menu is open, right click elsewhere'): g.picture(*r, f'out/{who}-{name.replace(" ", "-").replace(",", "")}.png')
        if not keep:
            g.press(27, 1); g.press(27, 0); time.sleep(.35)
            if len(every(KIND + ('#32768',))) > had or who in ('next', 'old'): g.press(27, 1); g.press(27, 0); time.sleep(.25)
    def rb(row, x=None): return lambda: (to(x or X, Y(row)), button(RIGHT, 1))
    def ru(row=None, x=None, y=None): return lambda: (row and to(x or X, Y(row)), y and to(x, y), button(RIGHT, 0))
    def drag(a, c): return lambda: (to(X, Y(a)), button(RIGHT, 1), time.sleep(.1), [to(X + 10 * k, Y(a) + (Y(c) - Y(a)) * k // 6) for k in range(1, 7)])
    case('plain', rb('a'), ru()); case('field', rb('field'), ru()); case('link', rb('link'), ru())
    case('moved to the next row', drag('a', 'b'), ru()); case('moved over a link and back', drag('link', 'last'), ru('link'))
    case('mousedown prevented', rb('nodown'), ru()); case('mouseup prevented', rb('noup'), ru()); case('contextmenu prevented', rb('nomenu'), ru()); case('pointerdown prevented', rb('noptr'), ru()); case('gone at the press', rb('gone'), ru())
    case('let go outside the window', rb('a'), ru(x=r[0] + r[2] + 60, y=top + 20)); case('let go over the address', rb('a'), ru(x=X + 300, y=top - 30))
    case('the left one held', lambda: (to(X, Y('a')), button(LEFT, 1), time.sleep(.1), button(RIGHT, 1)), lambda: (button(RIGHT, 0), time.sleep(.3), button(LEFT, 0)))
    case('quick', rb('a'), ru(), hold=0)
    case('a menu opens', rb('a'), ru(), keep=True); case('a menu is open, right click elsewhere', rb('last'), ru(), keep=True); case('and again in the same place', rb('last'), ru(), keep=True); case('a menu is open, left click elsewhere', lambda: (to(X, Y('b')), button(LEFT, 1)), lambda: button(LEFT, 0))
    case('the menu key', lambda: g.press(0x5D, 1), lambda: g.press(0x5D, 0)); case('Shift and F10', lambda: (g.press(0x10, 1), g.press(0x79, 1)), lambda: (g.press(0x79, 0), g.press(0x10, 0)))
    to(X, Y('field')); button(LEFT, 1); button(LEFT, 0); time.sleep(.3); case('the menu key in a field', lambda: g.press(0x5D, 1), lambda: g.press(0x5D, 0))
    for row in 'nokd', 'noku': to(X, Y(row)); button(LEFT, 1); button(LEFT, 0); time.sleep(.3); case('the menu key with ' + ('keydown' if row == 'nokd' else 'keyup') + ' prevented', lambda: g.press(0x5D, 1), lambda: g.press(0x5D, 0))
    # Windows lifts a pretended finger that isn't told of again every few milliseconds.
    def finger(row, ms, far=0): return lambda: (g.touch('down', X, Y(row)), [(time.sleep(.03), g.touch('move', X + far * k * 30 // ms, Y(row))) for k in range(ms // 30)])
    lift = lambda: g.touch('up')
    case('a finger held down for 1.5 s', finger('a', 1500), lift, hold=0); case('a finger held down for 0.3 s', finger('b', 300), lift, hold=0); case('a finger held down on a link', finger('link', 1500), lift, hold=0); case('a finger held down in a field', finger('field', 1500), lift, hold=0); case('a finger held down, contextmenu prevented', finger('nomenu', 1500), lift, hold=0)
    case('pressed beside the page, let go in it', lambda: (to(r[0] + r[2] + 60, top + 20), button(RIGHT, 1)), ru('a'))
    sp.run(['taskkill', '/T', '/F', '/PID', str(b.pid)], capture_output=True); [sp.run(['taskkill', '/F', '/IM', f], capture_output=True) for f in ('hemo.exe', 'chrome.exe', 'msedge.exe')]; time.sleep(1.5)
