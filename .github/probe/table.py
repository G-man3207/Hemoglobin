#!/usr/bin/python3
# table.py BUILD [states=a,b] [ends=x,y] [out=DIR] [from=N] [scale=1.25] [wild=SEED,DEEDS] [hasty=SEED,DEEDS]: STATES times ENDINGS in a real window of GNOME (a shell with --unsafe-mode, input by g.py).
# A page is brought into a state by a real hand (scrolled in a box, still gliding, a button held, a menu open, a film over the full screen ...), and then something takes it away
# (reload, another page, Back, another tab, closing, its process killed, another size or scale ...). After each pair: does the browser live, does the page answer, and does the window
# look the same after a change of tab and back? In the session of its user: box.sh as trixie day python3 /exp/tools/fresh-table/table.py /exp/hemo-X out=/out/table
import http.server, json, os, queue, shutil, signal, subprocess as sp, sys, tempfile, threading, time, urllib.parse
sys.stdout.reconfigure(encoding='utf-8'); sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); import hands as g; HERE = os.path.dirname(os.path.abspath(__file__))
BUILD = sys.argv[1]; opt = dict(a.split('=', 1) for a in sys.argv[2:]); OUT = opt.get('out', 'out'); os.makedirs(OUT, exist_ok=True)
BASE = float(opt.get('scale', 1)); nap = time.sleep; answers = queue.Queue(); lines = {}; hello = queue.Queue(); slow = 0.0; count = 0

PAGE = '''<!doctype html><meta charset=utf-8><title>%(n)s</title><style>
* { box-sizing: border-box } body { margin: 0; font: 15px/20px sans-serif } header { position: sticky; top: 0; height: 40px; background: #135; color: #fff; z-index: 3; padding: 10px }
aside { position: fixed; right: 20px; top: 60px; width: 110px; height: 90px; background: #fd8; z-index: 2 } .row { height: 40px; border-bottom: 1px solid #999; padding: 9px }
#box, iframe { width: 420px; height: 260px; overflow: auto; border: 2px solid #000; margin: 10px; display: inline-block; vertical-align: top } #side { width: 420px; height: 70px; overflow-x: auto; white-space: nowrap; margin: 10px }
#side b { display: inline-block; width: 120px; height: 50px } video { width: 300px; height: 170px; background: #000 } #an { width: 60px; height: 40px; background: #c33 } #an.go { animation: a 1s infinite alternate linear } @keyframes a { to { transform: translateX(300px) } }
#ed { width: 420px; min-height: 50px; border: 1px solid #000; margin: 10px }</style>
<header>head of %(n)s</header><aside>stays</aside><div id=box></div><iframe id=f src="/frame"></iframe><div id=side></div>
<button id=full>Full</button> <select id=sel><option>one<option>two<option>three</select> <input type=date id=date value=2026-12-30> <a id=ln href="/short">a link to drag</a> <span id=tx>words that can be selected with the mouse</span>
<div id=ed contenteditable>editor</div><video id=v muted loop playsinline src="/film.mp4"></video><canvas id=c width=200 height=100></canvas><div id=an></div><div id=rows></div><script>
const id = %(n)s, color = i => `hsl(${i * 37 %% 360} 60%% ${70 + i %% 3 * 8}%%)`, fill = (e, n, f) => { let s = ''; for (let i = 0; i < n; i++) s += f(i); e.innerHTML = s }
fill(box, 200, i => `<div class=row style="background:${color(i)}">box ${i}</div>`); fill(rows, 300, i => `<div class=row style="background:${color(i + 7)}">row ${i} of the page</div>`); fill(side, 40, i => `<b style="background:${color(i)}">${i}</b>`)
full.onclick = () => v.requestFullscreen(); let on = 0; const spin = () => { on = 1; let k = 0; const x = c.getContext('2d'), f = () => { if (!on) return; x.fillStyle = color(k++); x.fillRect(k %% 200, 0, 9, 100); requestAnimationFrame(f) }; f() }
const quiet = () => { on = 0; v.remove(); an.className = ''; document.activeElement?.blur(); getSelection().removeAllRanges(); return 1 }, place = e => { const r = e.getBoundingClientRect(); return [r.x + r.width / 2, r.y + r.height / 2, r.width, r.height] }
const es = new EventSource('/cmd?' + id); es.onmessage = e => { const [k, code] = JSON.parse(e.data); let v; try { v = eval(code) } catch (x) { v = 'threw ' + x } fetch('/say?' + new URLSearchParams({ k, v: JSON.stringify(v ?? null) })).catch(() => {}) }
fetch('/hello?' + id)</script>'''
FRAME = '<!doctype html><style>body{margin:0;font:15px sans-serif}p{margin:0;height:36px;padding:8px}</style>' + ''.join(f'<p style="background:hsl({i * 53 % 360} 50% 80%)">frame {i}' for i in range(150))
SHORT = '<!doctype html><title>short</title><body style="background:#cfc"><h1>short</h1><script>fetch("/hello?short")</script>'

class Web(http.server.BaseHTTPRequestHandler):
    protocol_version = 'HTTP/1.1'
    def log_message(self, *a): pass
    def send(self, body, type='text/html', status=200, more=()):
        body = body if isinstance(body, bytes) else body.encode(); self.send_response(status); self.send_header('content-type', type); self.send_header('content-length', str(len(body))); [self.send_header(*m) for m in more]; self.end_headers(); self.wfile.write(body)
    def do_GET(self):
        path, _, q = self.path.partition('?')
        try:
            if path == '/page': nap(slow); self.send(PAGE % {'n': q})
            elif path == '/frame': self.send(FRAME)
            elif path == '/short': nap(slow); self.send(SHORT)
            elif path == '/half':  # a page that never ends
                self.send_response(200); self.send_header('content-type', 'text/html'); self.send_header('connection', 'close'); self.end_headers(); self.wfile.write((PAGE % {'n': q}).encode()); self.wfile.flush(); nap(6); self.close_connection = True
            elif path == '/film.mp4':
                b = open(HERE + '/frag.mp4', 'rb').read(); self.send(b, 'video/mp4')
            elif path == '/doc.pdf': self.send(g.paper(), 'application/pdf')
            elif path == '/hello': hello.put(q); self.send('')
            elif path == '/say': answers.put(dict(urllib.parse.parse_qsl(q))); self.send('')
            elif path == '/cmd':
                l = lines[q] = queue.Queue(); self.send_response(200); self.send_header('content-type', 'text/event-stream'); self.send_header('connection', 'close'); self.end_headers(); self.close_connection = True
                while True:
                    try: self.wfile.write(('data: ' + json.dumps(l.get(timeout=2)) + '\n\n').encode()); self.wfile.flush()
                    except queue.Empty: self.wfile.write(b': \n\n'); self.wfile.flush()
            else: self.send('', status=404)
        except OSError: pass
web = http.server.ThreadingHTTPServer(('127.0.0.1', 0), Web); web.daemon_threads = True; web.handle_error = lambda *a: None; threading.Thread(target=web.serve_forever, daemon=True).start(); PORT = web.server_port; AT = f'127.0.0.1:{PORT}'

home = tempfile.mkdtemp(prefix='table-'); env = {**os.environ, 'LOCALAPPDATA': home, **{f'XDG_{k}_HOME': f'{home}/{k}' for k in ('CONFIG', 'DATA', 'CACHE', 'STATE')}}; errors = open(f'{OUT}/stderr.txt', 'ab+'); browser = None
def begin(*args):
    global browser
    browser = sp.Popen([BUILD, *args], env=env, stdout=errors, stderr=errors)
    for _ in range(80):
        nap(0.1)
        if window(): break
    nap(0.4); js('w.move_resize_frame(true, 100, 100, 1200, 900); w.activate(global.get_current_time())'); nap(0.3)
def js(code): return g.js(code, browser.pid)
def window(): return js('const r = w.get_frame_rect(); return [r.x, r.y, r.width, r.height, w.is_fullscreen()]')
def alive(): return browser.poll() is None
def said():
    errors.flush(); errors.seek(said.at if hasattr(said, 'at') else 0); b = errors.read(); said.at = errors.tell(); return b.decode('utf8', 'replace').strip()
now = 0
def run(code, wait=2.0):
    """Has the page that came last run this, and answers what it says; None when it doesn't answer."""
    global now
    l = lines.get(run.page); now += 1
    if not l: return None
    while not answers.empty(): answers.get()
    l.put([now, code]); end = time.time() + wait
    while time.time() < end:
        try: a = answers.get(timeout=max(0.01, end - time.time()))
        except queue.Empty: return None
        if a['k'] == str(now): return json.loads(a['v'])
run.page = ''
def came(name, wait=4.0):
    end = time.time() + wait
    while time.time() < end:
        try:
            if hello.get(timeout=max(0.01, end - time.time())) == name: return True
        except queue.Empty: return False
    return False
def type_address(u): g.key('C-l'); nap(0.08); [g.key('S-;' if c == ':' else 'S-/' if c == '?' else c) for c in u]; g.key('enter')
def fresh():
    """A new page in the tab in front, that nobody has touched."""
    global count, slow
    slow = 0; count += 1; name = str(count)
    while not hello.empty(): hello.get()
    old = run.page; l = lines.get(old)
    if l: l.put([0, f"location.href = '/page?{name}'"])
    run.page = name
    if (l and came(name, 1.5)): pass
    else:
        type_address(f'{AT}/page?{name}')
        if not came(name): return False
    for _ in range(40):
        if name in lines: break
        nap(0.05)
    nap(0.25); return True
def spot(what):
    p = run(f"[...place({what}), innerWidth, innerHeight, visualViewport.scale]"); w = window()
    return (w[0] + (w[2] - p[4]) + p[0], w[1] + (w[3] - p[5]) + p[1], p) if p and w else (w[0] + 300, w[1] + 400, None)
def to(x, y): g.ev(f'desk.to({x},{y})'); nap(0.03)
def button(b, on): g.ev(f'desk.button({b},{on})'); nap(0.03)
def wheel(n):
    for _ in range(abs(n)): g.ev(f'desk.click({1 if n > 0 else 0})'); nap(0.015)
def glide(x, y, dx, dy, n=8):
    for i in range(1, n + 1): to(x + dx * i / n, y + dy * i / n)
def over_page(): w = window(); to(w[0] + 700, w[1] + 780)
def click(what, b=1): x, y, _ = spot(what); to(x, y); button(b, 1); button(b, 0)

def s_rest(): pass
def s_page_glides(): over_page(); wheel(6)
def s_page(): s_page_glides(); nap(0.6)
def s_box_glides(): x, y, _ = spot('box'); to(x, y); wheel(6)
def s_box(): s_box_glides(); nap(0.6)
def s_box_and_page(): s_box(); over_page(); wheel(3); nap(0.5)
def s_frame_glides(): x, y, _ = spot('f'); to(x, y); wheel(6)
def s_frame(): s_frame_glides(); nap(0.6)
def s_side(): x, y, _ = spot('side'); to(x, y); g.ev(f"desk.key({g.MODS['S']},1)"); wheel(4); g.ev(f"desk.key({g.MODS['S']},0)"); nap(0.4)
def s_fingers(): x, y, _ = spot('box'); to(x, y); [(g.ev('desk.finger(22,0)'), nap(0.01)) for _ in range(12)]; g.ev('desk.finger(0,1)')
def s_fingers_page(): over_page(); [(g.ev('desk.finger(22,0)'), nap(0.01)) for _ in range(12)]; g.ev('desk.finger(0,1)')
def s_touch(): x, y, _ = spot('box'); g.ev(f'desk.touch(0,{x},{y + 80})'); [(g.ev(f'desk.t.notify_touch_motion(GLib.get_monotonic_time(),0,{x},{y + 80 - i * 14})'), nap(0.012)) for i in range(12)]; lift.append('touch')
def s_bar(): w = window(); x, y = w[0] + w[2] - 7, w[1] + 150; to(x, y); button(1, 1); glide(x, y, 0, 160); lift.append('button')
def s_film(): run('v.play(), 1'); nap(0.5)
def s_film_scrolled(): run('v.play(), v.scrollIntoView({ block: "center" }), 1'); nap(0.4); over_page(); wheel(1); nap(0.3)
def s_film_full(): click('full'); nap(0.3); run('v.play(), 1'); nap(0.8)
def s_moves(): run('an.scrollIntoView({ block: "center" }), an.className = "go"'); nap(0.3)
def s_canvas(): run('c.scrollIntoView({ block: "center" }), spin(), 1'); nap(0.3)
def s_canvas_and_box(): run('spin(), 1'); s_box_glides()
def s_large(): [g.key('C-=') for _ in range(3)]; nap(0.3); x, y, _ = spot('box'); to(x, y); wheel(4); nap(0.3); after.append(lambda: g.key('C-0'))
def s_selects(): x, y, p = spot('tx'); to(x - 100, y); button(1, 1); glide(x - 100, y, 160, 0); lift.append('button')
def s_selects_down(): x, y, p = spot('tx'); w = window(); to(x - 100, y); button(1, 1); glide(x - 100, y, 100, w[1] + w[3] + 30 - y); nap(0.4); lift.append('button')
def s_list(): click('sel'); nap(0.3)
def s_date(): x, y, p = spot('date'); to(x + (p[2] / 2 - 12 if p else 0), y); button(1, 1); button(1, 0); nap(0.3)
def s_menu(): over_page(); button(3, 1); button(3, 0); nap(0.3)
def s_asks(): run('setTimeout(() => alert("question"), 30), 1'); nap(0.35)
def s_find(): g.key('C-f'); nap(0.1); [g.key(c) for c in 'row']; nap(0.3); after.append(lambda: g.key('esc'))
def s_drags(): x, y, _ = spot('ln'); to(x, y); button(1, 1); glide(x, y, 90, 60); nap(0.2); lift.append('button')
def s_types(): click('ed'); [g.key(c) for c in 'some']
def s_half(): global count; count += 1; run.page_old = run.page; lines[run.page].put([0, f"location.href = '/half?{count}'"]); run.page = str(count); came(str(count), 2); nap(0.2); x, y, _ = spot('box'); to(x, y); wheel(5)
def s_pdf(): lines[run.page].put([0, "location.href = '/doc.pdf'"]); nap(1.0); over_page(); wheel(5); nap(0.2)
def s_side_tabs(): g.key('C-S-s'); nap(0.4); s_box_glides(); after.append(lambda: g.key('C-S-s'))
def s_tools(): g.key('58'); nap(0.8); s_box_glides(); after.append(lambda: g.key('58'))  # F12

def e_reload(): global slow; slow = 0.5; g.key('f5'); nap(1.1)
def e_reload_all(): global slow; slow = 0.5; g.key('C-S-r'); nap(1.1)
def e_reload_twice(): global slow; slow = 0.3; g.key('f5'); nap(0.12); g.key('f5'); nap(1.0)
def go(where):
    l = lines.get(run.page)
    if l: l.put([0, f"location.href = '{where}'"])
def e_short(): global slow; slow = 0.4; go('/short'); nap(0.9)
def e_short_and_back(): e_short(); g.key('A-left'); nap(0.9)
def e_address(): type_address(f'{AT}/short'); nap(0.6)
def e_blank(): type_address('about:blank'); nap(0.4); g.key('A-left'); nap(0.8)
def e_nowhere(): type_address('127.0.0.1:9'); nap(0.5); g.key('A-left'); nap(0.8)
def e_back(): g.key('A-left'); nap(0.6); g.key('A-right'); nap(0.7)
def e_tab(): g.key('C-tab'); nap(0.25); g.key('C-tab'); nap(0.3)
def e_new_tab(): g.key('C-t'); nap(0.35); g.key('C-w'); nap(0.35)
def shot(name):
    w = window(); w and 'shots' in opt and g.picture(w[0], w[1], w[2], w[3], f'{OUT}/shot-{count}-{name}.png')
def e_close():
    shot('1-before'); g.key('C-w'); t0 = time.time()
    for k in range(8 if 'film' in opt else 0): shot(f'2-after-{(time.time() - t0) * 1000:.0f}')
    nap(max(0, 0.35 - (time.time() - t0))); shot('2-closed'); print('  after Ctrl+W:', 'the browser lives' if alive() else f'GONE, code {browser.returncode}', '|', g.title(), '|', g.who(), flush=True); g.key('C-S-t'); nap(1.0); shot('3-again')
def e_kill():
    for p in g.pages(browser.pid): g.kill(p)
    nap(0.5); g.key('f5'); nap(0.8)
def e_small(): js('w.minimize()'); nap(0.45); js('w.unminimize(); w.activate(global.get_current_time())'); nap(0.5)
def e_large(): js('w.maximize(3)'); nap(0.5); js('w.unmaximize(3)'); nap(0.5)
def e_tile(): g.key('Super-left'); nap(0.5); g.key('Super-down'); nap(0.4); js('w.move_resize_frame(true, 100, 100, 1200, 900)'); nap(0.2)
def e_full(): g.key('f11'); nap(0.6); g.key('f11'); nap(0.6)
def e_scale(): g.scales([1.5 if BASE != 1.5 else 1.25, BASE]); nap(0.5); g.scales([BASE, BASE]); nap(0.5); js('w.move_resize_frame(true, 100, 100, 1200, 900)'); nap(0.2)
ODD = 1.7 if BASE != 1.7 else 1.5
def e_tab_scale(): g.key('C-tab'); g.scales([ODD, BASE]); nap(0.4); g.key('C-tab'); g.scales([BASE, BASE]); nap(0.5); js('w.move_resize_frame(true, 100, 100, 1200, 900)'); nap(0.2)
def e_new_tab_scale(): g.key('C-t'); g.scales([ODD, BASE]); nap(0.4); g.key('C-w'); g.scales([BASE, BASE]); nap(0.5); js('w.move_resize_frame(true, 100, 100, 1200, 900)'); nap(0.2)
def e_size(): js('w.move_resize_frame(true, 100, 100, 1031, 737)'); nap(0.3); js('w.move_resize_frame(true, 100, 100, 1200, 900)'); nap(0.4)
def e_space(): g.ev('global.workspace_manager.get_workspace_by_index(1).activate(global.get_current_time())'); nap(0.5); g.ev('global.workspace_manager.get_workspace_by_index(0).activate(global.get_current_time())'); nap(0.5)
def e_new_window(): g.key('C-n'); nap(0.6); g.key('C-S-w'); nap(0.4); js('w.activate(global.get_current_time())'); nap(0.1)
def e_print():
    was = g.title(); g.key('C-p')
    for _ in range(50):
        nap(0.1)
        if g.title() != was: nap(0.3); g.key('C-w'); nap(0.4); return
def e_settings(): g.key('C-,'); nap(0.5); g.key('C-w'); nap(0.35)
def e_larger(): g.key('C-='); nap(0.3); g.key('C-0'); nap(0.3)
def e_esc(): g.key('esc'); nap(0.3)
def e_quit(): g.key('C-S-q'); nap(1.3); quits()
def quits():
    for _ in range(30):
        if not alive(): break
        nap(0.1)
    if alive(): browser.kill(); return
    begin('--again'); nap(0.6)

lift, after = [], []
def let_go():
    for x in lift: g.ev('desk.lift(0)') if x == 'touch' else button(1, 0)
    lift.clear()
def picture(name):
    w = window(); f = f'{OUT}/{name}.png'
    if not w: return None
    to(w[0] + w[2] + 40, w[1] + w[3] + 40); nap(0.12)
    return g.picture(w[0], w[1] + 90, w[2] - 16, w[3] - 96, f)
def unlike(a, b):
    """How many rows of two pictures differ, and where."""
    if not a or not b or a[:4] != b[:4]: return 'sizes'
    rows = [y for y in range(a[1]) if a[4][y * a[2]:y * a[2] + a[0] * a[3]] != b[4][y * b[2]:y * b[2] + b[0] * b[3]]]
    return f'{len(rows)} rows {rows[0]}-{rows[-1]}' if rows else ''
def compare(name, trouble):
    """Does the window look the same after a change of tab and back? Notices go, and the side slides away: only what differs again once all of that has come to rest counts."""
    nap(0.15); a = picture('a'); g.key('C-tab'); nap(0.2); g.key('C-S-tab'); nap(0.35); b = picture('b')
    if not unlike(a, b): return
    nap(6); where = '[scrollY, document.hidden, getSelection().toString().length]'; y1 = run(where); a = picture('a'); g.key('C-tab'); nap(0.3); g.key('C-S-tab'); nap(1.5); b = picture('c'); d = unlike(a, b)
    if not a or not b: trouble.append(f'NO WINDOW, code {browser.poll()} {said()[-900:]}'); return
    if d: shutil.copy(a[5], f'{OUT}/{name}-before.png'); shutil.copy(b[5], f'{OUT}/{name}-after.png'); trouble.append('LOOKS OTHERWISE after a change of tab: ' + d + f' (the page says {y1} and then {run(where)})')
KEYS = 'f5 f5 f5 C-S-r C-t C-t C-t C-w C-w C-w C-w C-tab C-tab C-tab C-S-tab C-S-t A-left A-left A-right C-S-b C-S-b C-S-s C-S-s 58 58 C-p C-f C-, C-j C-S-o C-h C-d C-l C-= C-- C-0 f11 f11 esc esc esc pgdn pgdn pgup end home space tab enter S-tab C-a C-n Super-left Super-right Super-up Super-down'.split()
ASKS = ["location.href = '/short'", "location.href = '/half?h'", "location.href = '/doc.pdf'", 'history.back()', 'history.forward()', 'location.reload()', 'scrollTo(0, 5000)', 'box.scrollTop = 3000', 'box.remove()', 'box.style.height = "500px"', 'f.remove()', 'rows.remove()',
    'document.body.innerHTML = ""', 'document.title = "x".repeat(300)', 'setTimeout(() => alert("question"), 1)', 'spin()', 'an.className = "go"', 'v.play(), 1', 'v.scrollIntoView()', 'document.body.style.zoom = 1.3', 'history.pushState(1, "", "/page?pushed")', 'side.scrollLeft = 900', 'document.body.style.background = "#ddd"', 'rows.style.columnCount = 3']
def hasty():
    """hasty=SEED,DEEDS: single strokes of a hasty hand, 0 to 500 ms apart, on pages whose server answers after 0 to 600 ms, twelve in a row. The same number gives the same strokes."""
    import random
    global slow
    seed, n = (int(x) for x in opt['hasty'].split(',')); r = random.Random(seed); bad = ended = 0; t0 = time.time(); print(f'{n} strokes, seed {seed}, {BUILD}', flush=True); row = []
    def there(): w = window() or [100, 100, 1200, 900, False]; return w[0] + r.randint(5, max(6, w[2] - 5)), w[1] + r.randint(90, max(91, w[3] - 5)), w
    def mouse(k):
        x, y, w = there()
        if k == 'wheel': to(x, y); wheel(r.choice((-9, -3, -1, 1, 2, 5, 12)))
        elif k == 'fingers': to(x, y); [g.ev(f'desk.finger({r.choice((-30, 25, 40))},0)') for _ in range(r.randint(2, 9))]; r.random() < 0.8 and g.ev('desk.finger(0,1)')
        elif k == 'click': to(x, y); button(1, 1); button(1, 0)
        elif k == 'menu': to(x, y); button(3, 1); button(3, 0)
        elif k == 'middle': to(x, y); button(2, 1); button(2, 0)
        elif k == 'drag': to(x, y); button(1, 1); glide(x, y, r.randint(-300, 300), r.randint(-300, 300), 5); lift.append('button'); r.random() < 0.6 and let_go()
        elif k == 'tab': to(w[0] + r.randint(10, 600), w[1] + 22); button(1, 1); button(1, 0)
        elif k == 'pull': x = w[0] + r.randint(10, 400); to(x, w[1] + 22); button(1, 1); glide(x, w[1] + 22, r.randint(-150, 500), r.choice((0, 0, 5, 200)), 6); button(1, 0)
        elif k == 'touch': g.ev(f'desk.touch(0,{x},{y})'); [g.ev(f'desk.t.notify_touch_motion(GLib.get_monotonic_time(),0,{x},{y - i * 25})') for i in range(6)]; lift.append('touch'); r.random() < 0.7 and let_go()
    def frame(k):
        if k == 'small': js('w.minimize()'); nap(r.choice(GAPS)); js('w.unminimize(); w.activate(global.get_current_time())')
        elif k == 'large': js('w.is_maximized && w.is_maximized() ? w.unmaximize(3) : w.maximize(3)')
        elif k == 'size': js(f'w.move_resize_frame(true, {r.randint(0, 900)}, {r.randint(0, 400)}, {r.randint(380, 1600)}, {r.randint(260, 1000)})')
        elif k == 'monitor': js(f'w.move_to_monitor({r.randint(0, 1)})')
        elif k == 'scale': g.scales([r.choice((1, 1.25, 1.5, 1.7, 2)), r.choice((1, 1.25, 1.5, 2))])
        elif k == 'space': g.ev('global.workspace_manager.get_workspace_by_index(1).activate(global.get_current_time())'); nap(r.choice(GAPS)); g.ev('global.workspace_manager.get_workspace_by_index(0).activate(global.get_current_time())')
        elif k == 'kill': pages = g.pages(browser.pid); pages and g.kill(r.choice(pages))
    for i in range(n):
        slow = r.choice((0, 0, 0.05, 0.15, 0.3, 0.6)); s = r.random(); gap = r.choice(GAPS); trouble = []
        if s < 0.5: kind, what = g.key, r.choice(KEYS)
        elif s < 0.72: kind, what = mouse, r.choice('wheel wheel wheel fingers fingers click click menu middle drag tab tab pull touch'.split())
        elif s < 0.87: kind, what = (lambda c: lines.get(run.page) and lines[run.page].put([0, c])), r.choice(ASKS)
        elif s < 0.91: kind, what = type_address, r.choice((f'{AT}/short', 'about:blank', f'{AT}/page?99', '127.0.0.1:9'))
        else: kind, what = frame, r.choice('small large large size size scale scale space kill kill'.split())
        row.append(f'{what} {gap * 1000:.0f}')
        try: kind(what)
        except Exception as x: trouble.append(f'the table itself: {type(x).__name__} {x}'[:160])
        nap(gap)
        while not hello.empty(): p = hello.get(); run.page = p if p in lines else run.page
        if alive() and i % 12 != 11 and not trouble: continue
        slow = 0; let_go(); words = said()
        if not alive():
            if browser.returncode or words: trouble.append(f'THE BROWSER IS GONE, code {browser.returncode}')
            else: ended += 1
            begin(f'http://{AT}/short'); g.key('C-t'); nap(0.3)
        if words: trouble.append('said: ' + words[-900:])
        g.ev(f'global.get_window_actors().map(a => a.meta_window).filter(w => w.get_pid() === {browser.pid} && !w.skip_taskbar).slice(1).forEach(w => w.delete(global.get_current_time())); 1')
        for _ in range(3): g.key('esc'); nap(0.05)
        g.scales([BASE, BASE]); js('w.is_fullscreen() && w.unmake_fullscreen(); w.unminimize(); w.unmaximize(3); w.move_resize_frame(true, 100, 100, 1200, 900); w.activate(global.get_current_time())'); nap(0.4); hangs = window()
        if not fresh():
            g.key('esc'); g.key('esc')
            if not fresh():
                try: picture(f'stuck-{seed}-{i}')
                except Exception: pass
                trouble.append('no page comes any more, in front: ' + g.who()); browser.kill(); browser.wait(); begin(f'http://{AT}/short'); g.key('C-t'); nap(0.3); fresh()
        elif run('quiet()', 0.8) is not None: compare(f'hasty-{seed}-{i}', trouble)
        else: trouble.append('a fresh page does not answer')
        if not alive(): begin(f'http://{AT}/short'); g.key('C-t'); nap(0.3); fresh()
        if trouble: bad += 1; print(f'!! {i} {" > ".join(row)}: ' + ' | '.join(trouble), flush=True)
        row = []
        if i % 240 == 239: print(f'{i + 1} done, {bad} with trouble, {ended} times all closed, {time.time() - t0:.0f} s', flush=True)
    print(f'DONE {n} strokes, seed {seed}, {bad} with trouble, {ended} times all closed, {time.time() - t0:.0f} s', flush=True)
GAPS = (0, 0, 0.01, 0.03, 0.06, 0.1, 0.2, 0.5)
STATES = {k[2:]: v for k, v in list(globals().items()) if k.startswith('s_')}; ENDS = {k[2:]: v for k, v in list(globals().items()) if k.startswith('e_')}
def wild(states, ends):
    """wild=SEED,DEEDS: deeds of both lists by chance, eight in a row on the same page. What went before a fault is in the line, and the same number gives the same walk."""
    import random
    seed, n = (int(x) for x in opt['wild'].split(',')); r = random.Random(seed); bad = 0; t0 = time.time(); row = []; print(f'{n} deeds, seed {seed}, {BUILD}', flush=True)
    for i in range(n):
        s = r.random() < 0.55; name = r.choice(states if s else ends); row.append(name); trouble = []
        try: (STATES if s else ENDS)[name](); r.random() < 0.7 and let_go()
        except Exception as x: trouble.append(f'the table itself: {type(x).__name__} {x}'[:160])
        if not alive(): let_go(); trouble.append(f'THE BROWSER IS GONE, code {browser.returncode}'); begin(f'http://{AT}/short'); g.key('C-t'); nap(0.3)
        words = said()
        if words: trouble.append('said: ' + words[-700:])
        if trouble or i % 8 == 7:
            let_go()
            for f in after:
                try: f()
                except Exception: pass
            after.clear()
            for _ in range(2): g.key('esc'); nap(0.05)
            if window() and window()[4]: g.key('f11'); nap(0.5)
            if not fresh():
                g.key('esc'); g.key('esc')
                if not fresh(): trouble.append('no page comes any more, in front: ' + g.who()); browser.kill(); browser.wait(); begin(f'http://{AT}/short'); g.key('C-t'); nap(0.3); fresh()
            if trouble: bad += 1; print(f'!! {i} {" > ".join(row)}: ' + ' | '.join(trouble), flush=True)
            row = []
        if i % 100 == 99: print(f'{i + 1} done, {bad} with trouble, {time.time() - t0:.0f} s', flush=True)
    print(f'DONE {n} deeds, {bad} with trouble, {time.time() - t0:.0f} s', flush=True)
def seen(s):
    w = window()
    if w and not os.path.exists(f'{OUT}/state-{s}.png'): g.picture(w[0], w[1], w[2], w[3], f'{OUT}/state-{s}.png')
def main():
    # One of an earlier table that was stopped would take the address and open it itself: they meet at the same socket.
    sp.run(['taskkill', '/F', '/IM', 'hemo.exe'], capture_output=True); nap(1)
    g.ev(g.READY); g.ev('Main.overview.hide()'); g.scales([BASE, BASE]); nap(0.8); states = opt['states'].split(',') if 'states' in opt else list(STATES); ends = opt['ends'].split(',') if 'ends' in opt else list(ENDS)
    begin(f'http://{AT}/short'); type_address(f'{AT}/short?second'); nap(0.3); g.key('C-t'); nap(0.3)
    if not fresh(): print('the first page never came', said(), window(), flush=True); return
    if 'wild' in opt: return wild(states, ends)
    if 'hasty' in opt: return hasty()
    pairs = [(s, e) for e in ends for s in states]; bad = 0; t0 = time.time(); print(len(pairs), 'pairs', BUILD, flush=True)
    for i, (s, e) in enumerate(pairs):
        if i < int(opt.get('from', 0)): continue
        what = f'{s} x {e}'; trouble = []
        try:
            STATES[s](); seen(s); ENDS[e](); let_go()
            if alive():
                g.key('esc'); nap(0.1)
                for f in after: f()
                after.clear()
                if s not in ('film_full', 'pdf', 'half') and e not in ('address', 'short', 'kill', 'quit') and run('quiet()', 0.8) is not None: compare(what.replace(' x ', '-'), trouble)
        except Exception as x: trouble.append(f'the table itself: {type(x).__name__} {x}'[:200])
        let_go(); after.clear()
        if not alive(): trouble.append(f'THE BROWSER IS GONE, code {browser.returncode}'); begin(f'http://{AT}/short'); g.key('C-t'); nap(0.3)
        words = said()
        if words: trouble.append('said: ' + words[-700:])
        if js('return w.is_fullscreen()'): g.key('f11'); nap(0.4); trouble.append('still over the full screen') if s != 'film_full' else None
        if not fresh():
            g.key('esc'); g.key('esc')
            if not fresh(): trouble.append('no page comes any more, in front: ' + g.who()); browser.kill(); browser.wait(); begin(f'http://{AT}/short'); g.key('C-t'); nap(0.3); fresh()
        if trouble: bad += 1; print(f'!! {i} {what}: ' + ' | '.join(trouble), flush=True)
        if i % 50 == 49: print(f'{i + 1} done, {bad} with trouble, {time.time() - t0:.0f} s', flush=True)
    print(f'DONE {len(pairs)} pairs, {bad} with trouble, {time.time() - t0:.0f} s', flush=True)
try: main()
finally:
    if BASE != 1: g.scales([1, 1])
    try: browser.kill()
    except Exception: pass
    shutil.rmtree(home, ignore_errors=True)
