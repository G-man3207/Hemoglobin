#!/usr/bin/env python3
"""monkey.py BINARY SEED MINUTES: somebody without any sense at a window on Wayland, in a Sway of its own without a screen: a real wheel, mouse and keyboard, on pages with boxes that scroll, bars that
stay, films, frames and rows that come and go. Whatever is under way is left by chance in the middle: reload, links, Back, addresses, tabs that go and come, an empty tab, Settings, zoom, another scale of
the screen, sizes, full screen, a second window, a workspace that nobody sees, a page that is killed.
Says when the browser is gone, when anything of it traps, and when it no longer opens a page (it is asked every half minute), with the last steps before that and the seed. It doesn't look at pictures.
At GNOME it sees a window that stands still: each page has a small square whose colour says which second it is, and every time that it asks for a page it looks whether the window in front shows the second that it is.
Sway paints by GL, or no page scrolls on tiles of its own there: that takes a /dev/dri/renderD*, a real one or one of vkms or vgem. DESK=kwin: in Plasma's compositor (kwin_wayland, python3-gi, dbus; k.py beside this). DESK=gnome: the same in a GNOME of its own (gnome-shell, python3-gi and dbus have to be there), where tiles of a page wait behind others.
ASK=5: asks it every five seconds for a page; if one doesn't come it writes down what its server was asked, all threads, and four pictures into LOOKS=DIR (monkey-trap.sh beside it says more, as root). PAIR=1: nothing but an address typed and a page that another program asks for in the same moment. ACCT=FILE: the kernel's list of how processes ended (`acct(FILE)` as root before this, and readable), NIGHT=1: the browser ends now and then in the middle of all that, as in the evening, at a logout or by a crash, and the next one opens the last tabs: what was open and what was written has to be there again. WITHOUT WHICH IT DOESN'T SEE A PAGE CRASH: only the browser hears that. PLUGINS=DIR: with the plugins in there, a folder for each: some come with the browser, all can be added from an address, and there is one more deed that uses them. V=1 prints every step; ONLY=wheel,leave,address keeps to these; SHOTS=DIR has grim take a picture every tenth step. Ends with 1 if it found something. Several at once are fine, each has its own desktop. (tools/side/monkey.mjs does this on X11.)"""
import collections, ctypes, http.server, json, os, pathlib, random, re, shutil, signal, socket, struct, subprocess, sys, tempfile, threading, time, urllib.parse

HERE = pathlib.Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
binary, seed, minutes = os.path.abspath(sys.argv[1]), int(sys.argv[2]), float(sys.argv[3])
GNOME, KWIN = (os.environ.get('DESK') == x for x in ('gnome', 'kwin'))
GIVE = os.environ.get('PLUGINS') and pathlib.Path(os.environ['PLUGINS']).resolve()
NIGHT = bool(os.environ.get('NIGHT'))
# GNOME and Plasma hear what to do over a bus of their own.
if (GNOME or KWIN) and not os.environ.get('MONKEY_BUS'): os.environ['MONKEY_BUS'] = '1'; os.execvp('dbus-run-session', ['dbus-run-session', '--', sys.executable, *sys.argv])
r = random.Random(seed)
top = pathlib.Path(tempfile.mkdtemp(prefix='wl-monkey-'))
run = top / 'run'
run.mkdir(mode=0o700)

# --- The pages ----------------------------------------------------------------------------------
NAMES = ['long', 'box', 'boxes', 'plain', 'sticky', 'film', 'frames', 'change', 'wide', 'little', 'fields', 'moves']
WORDS = 'salt marsh tide heron reed creek mud crab sedge gull ebb flood silt eel spartina lagoon plover dune brine otter'.split()
def words(n, k): return ' '.join(WORDS[(k * 7 + i * (k % 5 + 1)) % len(WORDS)] for i in range(n))
def rows(n, tag='p'): return ''.join(f'<{tag} style="background:hsl({k * 37 % 360} 60% 92%)">{k} {words(8 + k % 30, k)}</{tag}>' for k in range(n))
def links(where): return ' '.join(f'<a href="/{n}.html?{where}">{n}</a>' for n in NAMES) + ' <a href="/slow.html">slow</a> <a href="/gone.html" target=_blank>new</a> <a href="/get.bin">get</a> <a href="http://127.0.0.1:9/">no</a> <a href="/doc.pdf">pdf</a>'
CSS = '<!doctype html><meta charset=utf-8><style>body{margin:0;font:16px sans-serif}nav{padding:4px;background:#ddd;line-height:1.7}nav a{padding:2px 6px}p{margin:0;padding:8px}</style>'
FILM = '<video src=/film.mp4 autoplay muted loop controls width=480 height=270 style="display:block"></video>'
# Which second it is, in the lower right corner of each page.
CLOCK = [(255, 0, 0), (0, 255, 0), (0, 0, 255), (255, 255, 0), (255, 0, 255), (0, 255, 255), (255, 128, 0), (128, 0, 255)]
TICK = '<i id=zz style="position:fixed;right:24px;bottom:24px;width:24px;height:24px;z-index:99"></i><script>{ const all = %s, go = () => { const t = Date.now(); zz.style.background = `rgb(${all[Math.floor(t / 1000) %% 8]})`; setTimeout(go, 1003 - t %% 1000) }; go() }</script>' % json.dumps(CLOCK)
# Scripts that shall be hard to read have their words in a table and a function for that. After a tab has rested such a one may get another word (seen on December 31): then the server hears of it.
TICK += '''<script>{ const words = 'salt marsh tide heron reed creek mud crab sedge gull ebb flood silt eel lagoon plover dune brine otter'.split(' '), at = x => words[x - 0x7], look = (k, by) => { const got = at(k) + at(k + 1); if (got !== words[k - 7] + words[k - 6]) fetch('/wrong?' + by + ':' + k + ':' + got) }
    const far = [k => look(k, 'one'), function (k) { look(k, 'two') }, k => { for (let i = 0; i < 3; i++) look(k + i, 'three') }]; window.words_at = at
    let n = 0; const later = () => { far[n % 3](7 + n % 14); setTimeout(later, 3000 + n++ * 7919 % 30000) }; later(); document.addEventListener('visibilitychange', () => far[++n % 3](8 + n % 13)) }</script><script>addEventListener('visibilitychange', () => { const a = words_at(0x9), b = words_at(0xa); if (a !== 'tide' || b !== 'heron') fetch('/wrong?four:' + a + b) })</script>'''
# What differs from an empty form is said as somebody writes, and a moment after each load. `left` is for a page that somebody left: nobody promised to keep its words.
WRITTEN = '''<script>{ const who = location.search.slice(1); let n = 0, sent = 0
    // Of lists, ticks and dates the browser keeps only what has a name.
    document.querySelectorAll('input, select').forEach((e, k) => e.name ||= 'n' + k)
    const all = () => [...document.querySelectorAll('input, select, body > textarea')].flatMap((e, k) => e.type == 'checkbox' ? e.checked ? [k + '=on'] : [] : e.tagName == 'SELECT' ? e.selectedIndex ? [k + '=' + e.selectedIndex] : [] : e.value !== e.defaultValue ? [k + '=' + e.value] : []).join('&')
    const say = what => fetch('/' + what + '?' + who + ':' + ++sent + ':' + encodeURIComponent(all()), { keepalive: true }); if (/^w/.test(who)) { addEventListener('input', e => { if (e.isTrusted) n++; say('typed') }); addEventListener('pagehide', () => say('left')); addEventListener('load', () => { document.querySelector('input').focus(); setTimeout(() => n || say('holds'), 1500) }) } }</script>'''
quiet = ending = False
typed, due, lost, same, form_log = {}, {}, [], 0, {}
def heard_of_form(what, who, words):
    global same
    if os.environ.get('V'): print(f'   {what} {who} {words[:90]!r}', flush=True)
    # They come over several connections and overtake each other, so each says the how manieth it is.
    n, _, words = words.partition(':')
    if what != 'typed': form_log.setdefault(who, []).append(f'{time.strftime("%H:%M:%S", time.gmtime())} {what} {words[:40]!r}')
    if what == 'typed':
        if who not in typed or typed[who][2] < int(n): typed[who] = words, time.time(), int(n)
    elif what == 'left':
        if not ending: typed.pop(who, None); due.pop(who, None)
    elif who in due:
        was, loads = due.pop(who)
        if was == words: same += 1
        elif loads < 2: lost.append(f'{who} held {was!r} and holds {words!r}; its history: {" | ".join(form_log[who][-24:])}')
def page(name):
    nav = f'<nav>{links("nav")}</nav>'
    body = {
        'long': nav + rows(400) + nav,
        # As a chat: nothing of the page itself scrolls.
        'box': f'<style>body{{display:flex;height:100vh;overflow:hidden}}#l{{width:220px;overflow:auto}}#m{{flex:1;display:flex;flex-direction:column}}#s{{flex:1;overflow:auto}}</style><div id=l>{nav}{rows(80)}</div><div id=m><header><nav>{links("head")}</nav></header><div id=s>{rows(500)}{nav}</div><textarea rows=2>say</textarea></div><script>s.scrollTop = 1e6</script>',
        'boxes': nav + f'<div style="height:70vh;overflow:auto;border:1px solid">{rows(60)}<div style="height:300px;overflow:auto;margin:20px">{rows(90)}</div>{rows(60)}</div>' + rows(200),
        'plain': '<p>Nothing to scroll. ' + links('plain'),
        'sticky': f'<div style="position:sticky;top:0;background:#fff;z-index:2">{nav}</div><div style="position:fixed;bottom:0;left:0;right:0;background:#fe9">below</div><div style="position:fixed;right:20px;bottom:60px;background:#9cf">?</div>{rows(300)}',
        'film': nav + rows(10) + FILM + rows(200) + FILM.replace('controls', '') + rows(40),
        'frames': nav + '<iframe src=/box.html?in width=700 height=400></iframe><iframe src=//localhost:%d/long.html?in width=500 height=300></iframe>' % PORT + rows(150) + '<iframe src=/boxes.html?in width=600 height=500></iframe>',
        # The box comes and goes, and so does what is in it.
        'change': f'''{nav}<div id=b style="height:60vh;overflow:auto">{rows(200)}</div><div id=e>{rows(5)}</div><script>let k = 0
            setInterval(() => {{ k++; const p = document.createElement('p'); p.textContent = 'new ' + k; b.append(p); if (k % 3) b.firstChild?.remove(); if (k % 17 == 0) b.style.overflow = k % 34 ? 'visible' : 'auto'; if (k % 29 == 0) b.hidden = !b.hidden; if (k % 41 == 0) e.append(b.cloneNode(true)); if (k % 97 == 0) {{ e.textContent = ''; b.scrollTop = 0 }} }}, 60)</script>''',
        'wide': nav + f'<div style="overflow:auto;height:50vh"><div style="width:4000px">{rows(120)}</div></div><div style="width:3000px">{rows(100)}</div>',
        'little': f'<div style="width:300px;height:180px;overflow:auto;margin:40px">{rows(40)}</div>{nav}',
        'fields': nav + '<form action=/plain.html>' + ''.join(f'<p><input name=a{k} value={k}> <select><option>one<option>two<option>three</select> <input type=date> <input type=checkbox> <button>go</button>' for k in range(30)) + f'</form><textarea style="width:90%;height:200px">{words(900, 3)}</textarea><div contenteditable style="height:150px;overflow:auto">{rows(30)}</div>',
        # It leaves by itself, sometimes while somebody scrolls.
        'moves': nav + rows(200) + f'''<div style="height:200px;overflow:auto">{rows(50)}</div><script>const all = {json.dumps(NAMES)}
            document.documentElement.style.scrollBehavior = 'smooth'; scrollTo(0, 3000); setTimeout(() => {{ const n = Math.random() * 8 | 0; n == 0 ? location.reload() : n == 1 ? history.back() : n == 2 ? location.replace('/' + all[Math.random() * all.length | 0] + '.html') : n == 3 ? (location.hash = 'x' + n) : n == 4 ? document.documentElement.requestFullscreen().catch(() => 0) : scrollTo(0, 0) }}, 400 + Math.random() * 2500)</script>''',
    }.get(name, '<p>page ' + links('else'))
    # While a night is looked at, no page leaves by itself.
    if name == 'moves' and quiet: body = body.split('<script>')[0]
    if name == 'fields' and NIGHT: body += WRITTEN
    return (CSS + f'<title>{name}</title>' + body + TICK).encode()

heard, asked_for, searches, wrongs = set(), [], [], []
class Site(http.server.BaseHTTPRequestHandler):
    protocol_version = 'HTTP/1.1'
    def log_message(self, *a): pass
    def do_GET(self):
        path, _, query = self.path.partition('?')
        name = path.strip('/').removesuffix('.html')
        if query.startswith('ping'): heard.add(query)
        if query.startswith('q='): searches.append(query)
        if name == 'wrong': wrongs.append(query)
        if name in ('typed', 'holds', 'left'): who, _, all_ = query.partition(':'); heard_of_form(name, who, urllib.parse.unquote(all_))
        if name == 'fields' and query in due: due[query][1] += 1
        if name == 'fields': form_log.setdefault(query, []).append(f'{time.strftime("%H:%M:%S", time.gmtime())} asked')
        asked_for.append((time.time(), self.path, self.client_address[1])); del asked_for[:-60]
        kind, more, body = 'text/html', {}, b''
        if name == 'slow': time.sleep(1.2)
        elif name in NAMES and r2.random() < .5: time.sleep(r2.choice([.05, .3, .6, 1, 1.6]))
        if name == 'film.mp4': kind, body = 'video/mp4', FILM_BYTES
        elif name == 'doc.pdf': kind, body = 'application/pdf', PDF_BYTES
        elif name == 'get.bin': kind, body, more = 'application/octet-stream', b'x' * 300_000, {'Content-Disposition': 'attachment'}
        elif name == 'favicon.ico': return self.send_error(404)
        # A plugin, whose author changes a line every two minutes.
        elif GIVE and name.startswith('give/'):
            at = (GIVE / name[5:]).resolve()
            if not at.is_relative_to(GIVE) or not at.is_file(): return self.send_error(404)
            kind, body = 'text/plain', at.read_bytes() + (b'// %d\n' % (time.time() // 120) if at.suffix == '.js' else b'')
        else: body = page(name)
        status = 200
        if self.headers.get('Range') and kind == 'video/mp4':
            a, _, b = self.headers['Range'].removeprefix('bytes=').partition('-')
            a, b = int(a or 0), min(int(b or len(body) - 1), len(body) - 1)
            status, more, body = 206, {'Content-Range': f'bytes {a}-{b}/{len(body)}'}, body[a:b + 1]
        try:
            self.send_response(status); self.send_header('Content-Type', kind); self.send_header('Content-Length', str(len(body))); self.send_header('Accept-Ranges', 'bytes')
            if r2.random() < .5: self.send_header('Cache-Control', 'no-store')
            for k, v in more.items(): self.send_header(k, v)
            self.end_headers(); self.wfile.write(body)
        except OSError: pass
class Server(http.server.ThreadingHTTPServer):
    daemon_threads = True
    def handle_error(self, *a): pass
r2 = random.Random(seed + 1)
def beside(name): return next((p.read_bytes() for p in [HERE / name, HERE.parent.parent / 'site' / name] if p.exists()), b'')
FILM_BYTES, PDF_BYTES = beside('heard-film.mp4'), beside('night-doc.pdf')
# FROM=DIR: a profile that an earlier walk left (`slow-...`), with the server where its tabs had it.
FROM = os.environ.get('FROM')
server = Server(('127.0.0.1', int(re.search(rb'//127\.0\.0\.1:(\d+)/', (pathlib.Path(FROM) / 'tabs').read_bytes())[1]) if FROM else 0), Site)
PORT = server.server_address[1]
threading.Thread(target=server.serve_forever, daemon=True).start()
HOME = f'http://127.0.0.1:{PORT}/'

# --- The desktop --------------------------------------------------------------------------------
SCALES = ['1', '1.25', '1.5', '2']
scale = SCALES[seed % 4]
env = {k: v for k, v in os.environ.items() if not k.startswith(('HEMO_', 'XDG_')) and k not in ('DISPLAY', 'WAYLAND_DISPLAY')}
env |= {'HOME': str(top), 'XDG_RUNTIME_DIR': str(run), 'XDG_CURRENT_DESKTOP': 'GNOME' if GNOME else 'KDE' if KWIN else 'sway'}
KEYS = {c: n for n, c in [*enumerate('1234567890-=', 2), *enumerate('qwertyuiop[]', 16), *enumerate("asdfghjkl;'`", 30), *enumerate('\\zxcvbnm,./', 43)]} | {'space': 57, 'enter': 28, 'back': 14, 'esc': 1, 'tab': 15, 'left': 105, 'right': 106, 'up': 103, 'down': 108, 'home': 102, 'end': 107, 'pgup': 104, 'pgdn': 109, 'del': 111, 'f3': 61, 'f4': 62, 'f5': 63, 'f6': 64, 'f11': 87}
SHIFTED = dict(zip('!@#$%^&*()_+{}:"~|<>?', "1234567890-=[];'`\\,./"))
MODS = {'S': (42, 1), 'C': (29, 4), 'A': (56, 8), 'W': (125, 64)}
def parts(name):
    *held, c = name.split('+')
    return ([*held, 'S'], SHIFTED[c]) if c in SHIFTED else (held, c)
def tell_wire():
    """Who asked what of the desktop before it fell over: whole in LOOKS/page-ended-wire-SEED, and here whatever fingers, grabs and windows had to do with it."""
    if not ring: return
    try: ring.wait(6)
    except subprocess.TimeoutExpired: ring.terminate(); ring.wait()
    all_ = (top / 'wire').read_text(errors='replace').splitlines(); (pathlib.Path(os.environ.get('LOOKS', '/tmp')) / f'page-ended-wire-{seed}').write_text('\n'.join(all_))
    print('### the last of the wire:', *[l[:200] for l in all_ if re.search('wl_touch|resize|move\\(|grab|menu|drag|set_app_id|rab op', l)][-16:], *[l[:200] for l in all_[-4:]], sep='\n### ', flush=True)
def desk_begins(command, more, there):
    global desk, ring
    # A compositor that falls over takes all windows of its user along: CORES=1 has the kernel write down where.
    # WIRE=1: keeps the last 60,000 lines of what it and its programs say to each other, so that it says who ended it: `wire` in `tell_wire`.
    if os.environ.get('WIRE'):
        open(top / 'desk.log', 'w').close(); ring = subprocess.Popen([sys.executable, str(HERE / 'ring.py'), str(top / 'desk.log'), str(top / 'wire')], stdin=subprocess.PIPE); to, more = ring.stdin, more | {'WAYLAND_DEBUG': 'server'}
    else: ring, to = None, open(top / 'desk.log', 'w')
    desk = subprocess.Popen([*(['prlimit', '--core=unlimited'] if os.environ.get('CORES') else []), *command], cwd=run, env=env | more, stdout=to, stderr=subprocess.STDOUT); to.close()
    for _ in range(300):
        if desk.poll() is not None: break
        if there(): return
        time.sleep(.1)
    sys.exit('no desktop: ' + (top / 'desk.log').read_text()[-2500:])

if GNOME:
    env['WAYLAND_DISPLAY'] = 'wl-monkey'
    os.environ |= {'HOME': str(top), 'XDG_RUNTIME_DIR': str(run)}
    subprocess.run(['gsettings', 'set', 'org.gnome.mutter', 'experimental-features', '["scale-monitor-framebuffer"]'], env=env, capture_output=True)
    subprocess.run(['gsettings', 'set', 'org.gnome.desktop.interface', 'enable-animations', 'true' if seed % 2 else 'false'], env=env, capture_output=True)
    import g, gi; gi.require_version('GdkPixbuf', '2.0'); from gi.repository import GdkPixbuf
    def is_up():
        try: return g.ev('1 + 1') == 2
        except (Exception, SystemExit): return False
    # SCREENS=2: a second one beside it with a scale of its own, which somebody pulls out in the middle of anything and puts in again, and windows that go over to the other: `screens`.
    SCREENS = int(os.environ.get('SCREENS') or 1)
    desk_begins(['gnome-shell', '--headless', '--unsafe-mode', '--wayland-display', 'wl-monkey', '--virtual-monitor', '1600x1000', *['--virtual-monitor', '1280x800'] * (SCREENS - 1)], {}, is_up)
    g.ev(g.READY); g.ev('globalThis.away = 0; 1')
    # A window that doesn't answer it for five seconds (ALIVE=1500: for so many ms) gets a dialog, in which Enter ends the program. What it said of that: `hung`.
    if os.environ.get('ALIVE'): subprocess.run(['gsettings', 'set', 'org.gnome.mutter', 'check-alive-timeout', f'uint32 {os.environ["ALIVE"]}'], env=env, capture_output=True)
    g.ev('''(async () => { globalThis.hung = []; const P = (await import('resource:///org/gnome/shell/ui/closeDialog.js')).CloseDialog.prototype, show = P._initDialog, end = P._onClose;
        P._initDialog = function () { globalThis.hung.push('it asked whether to wait'); return show.call(this) }; P._onClose = function () { globalThis.hung.push('AND WAS TOLD TO END IT'); return end.call(this) }; return 1 })()''')
    # It writes down each question whether a window is there, and each answer, with the time, and how long it stood still itself: `pings`.
    g.ev('(async () => { const M = (await import("gi://Meta")).default; (M.add_verbose_topic ?? M.add_debug_topic)(M.DebugTopic.PING); return 1 })()')
    g.ev('globalThis.gaps = []; { let last = Date.now(); GLib.timeout_add(0, 100, () => { const t = Date.now(); if (t - last > 600) { globalThis.gaps.push([new Date(t).toISOString().slice(11, 23), t - last]); globalThis.gaps.splice(0, globalThis.gaps.length - 999) } last = t; return true }) } 1')
    def pings():
        """From the log of the desktop: when it asked which window, and after how many seconds the answer came, or None."""
        sent, out = {}, []
        for l in (top / 'desk.log').read_text(errors='replace').splitlines():
            m = re.search(r'(\d\d):(\d\d):(\d\d\.\d+): PING: (Sending ping with serial (\d+) to window (.*)|Received a pong with serial (\d+))', l)
            if not m: continue
            t = int(m[1]) * 3600 + int(m[2]) * 60 + float(m[3])
            if m[5]: sent[m[5]] = len(out); out.append([f'{m[1]}:{m[2]}:{m[3]}', m[6][:40], None, t])
            elif m[7] in sent: k = sent.pop(m[7]); out[k][2] = t - out[k][3]
        return out
    def rest(t): time.sleep(t)
    def ev(js):
        try: return g.ev(js)
        except SystemExit as e: log(f'the desktop says {e}')
        except g.GLib.GError as e:
            try: ended = desk.wait(60)
            except subprocess.TimeoutExpired: ended = 'it is still there'
            tell(f'the desktop itself went away ({e.message[:120]}), how it ended: {ended}'); print('### its last words:\n' + (top / 'desk.log').read_text(errors='replace')[-3000:], flush=True); tell_wire(); raise SystemExit(1)
    def rescale(to):
        if SCREENS == 1: return g.scales([float(to)])
        alone = r.random() < .35
        try: g.scales([float(to)] if alone else [float(to), float(r.choice(SCALES))], int(not alone and r.random() < .3))
        except g.GLib.GError as e: log(f'no such screens: {e.message[:100]}')
    rescale(scale)
    # Over the screen where the window in front is, and now and then over both.
    over_both = False
    def to(x, y):
        one = '' if SCREENS == 1 or over_both else 'const f = global.display.focus_window, n = f ? f.get_monitor() : -1; if (n >= 0 && n < global.display.get_n_monitors()) { const s = global.display.get_monitor_geometry(n); return desk.to(s.x + %.4f * s.width, s.y + %.4f * s.height) }' % (x, y)
        ev(f'(() => {{ {one} const [w, h] = global.stage.get_size(); desk.to({x:.4f} * w, {y:.4f} * h) }})(); 1')
    def screens():
        global over_both
        what = r.choice(['hop', 'hop', 'hop', 'screens', 'screens']); over_both = r.random() < .25; log(what)
        if what == 'screens': rescale(r.choice(SCALES))
        else: ev('(() => {' + ONE % r.randint(0, 9) + ' if (w) w.move_to_monitor((w.get_monitor() + 1) % global.display.get_n_monitors()) })(); 1')
    def button(n, on): ev(f'desk.button({n},{int(on)}); 1')
    def wheel(n, across=0): [ev(f'desk.click({(3 if across else 1) if n > 0 else (2 if across else 0)}); 1') for _ in range(abs(n))]
    def finger(d): ev(f'desk.finger({d:.1f},0); 1')
    def lift(): ev('desk.finger(0,1); 1')
    def key(name):
        held, c = parts(name); codes = [*(MODS[h][0] for h in held), KEYS[c]]
        ev(''.join(f'desk.key({n},1);' for n in codes) + ''.join(f'desk.key({n},0);' for n in reversed(codes)) + '1')
    ONE = 'const all = global.get_window_actors().map(a => a.meta_window).filter(w => !w.is_override_redirect?.()), w = all[%d %% all.length];'
    def shape():
        # Tiles, sizes, an overview over the windows, another place to be, and a window that isn't there for a while.
        what = r.choice(['size', 'size', 'max', 'max', 'max', 'unmax', 'min', 'full', 'focus', 'W+left', 'W+right', 'W+up', 'W+down', 'W+tab', 'overview', 'other', 'scale'])
        log(what); n = r.randint(0, 9)
        if what[1] == '+': return key(what)
        if what == 'scale': return rescale(r.choice(SCALES))
        ev('(() => {' + ONE % n + ' if (!w) return; const t = global.get_current_time(), both = w.maximize.length ? 3 : undefined; ' + {
            'size': f'w.unmaximize(both); w.move_resize_frame(true, {r.randint(0, 300)}, {r.randint(0, 200)}, {r.randint(300, 1300)}, {r.randint(200, 900)})',
            'max': 'w.maximize(both)', 'unmax': 'w.unmaximize(both)', 'full': 'w.is_fullscreen() ? w.unmake_fullscreen() : w.make_fullscreen()', 'focus': 'w.activate(t)',
            'min': f'globalThis.away = Date.now() + 1500; w.minimize(); GLib.timeout_add(0, {r.randint(50, 1500)}, () => {{ w.unminimize(); w.activate(global.get_current_time()); return false }})',
            'overview': f'globalThis.away = Date.now() + 1500; Main.overview.show(); GLib.timeout_add(0, {r.randint(50, 1500)}, () => {{ Main.overview.hide(); return false }})',
            'other': f'globalThis.away = Date.now() + 1500; const m = global.workspace_manager; (m.get_workspace_by_index(1) ?? m.get_workspace_by_index(0)).activate(t); GLib.timeout_add(0, {r.randint(50, 1500)}, () => {{ w.get_workspace().activate_with_focus(w, global.get_current_time()); return false }})',
        }[what] + ' })(); 1')
    def is_there(): return bool(ev('global.get_window_actors().length'))
    # Only windows of the browser stay: a click on the desktop itself opens GNOME's own Settings now and then.
    def back_to_it(): ev('''(() => { const now = Date.now(); if (now < globalThis.away) return 0; if (Main.overview.visible) Main.overview.hide(); global.workspace_manager.get_workspace_by_index(0).activate(global.get_current_time());
        const shown = global.get_window_actors().map(a => a.meta_window).filter(w => w.get_wm_class()), all = shown.filter(w => /hemo/i.test(w.get_wm_class())); shown.forEach(w => { if (!all.includes(w)) w.delete(global.get_current_time()) });
        all.forEach(w => { if (w.minimized) w.unminimize(); w.change_workspace_by_index(0, false) })
        if (all.length && !all.includes(global.display.focus_window)) all[all.length - 1].activate(global.get_current_time()); return all.length })()''')
    def shoot(file): g.call('org.gnome.Shell.Screenshot', '/org/gnome/Shell/Screenshot', 'org.gnome.Shell.Screenshot', 'Screenshot', g.GLib.Variant('(bbs)', (True, False, file)))
    def front(): return ev("(() => { const w = global.display.focus_window; if (!w || w.minimized || Main.overview.visible || Date.now() < globalThis.away) return null; const r = w.get_frame_rect(); return [r.x, r.y, r.width, r.height, w.get_pid(), w.get_title()] })()")
    def points(x, y, side):
        """Every third point of this square of the screen."""
        file = str(top / 'corner.png')
        # GNOME 51.2 falls over when somebody wants a picture of a place outside of all screens.
        if SCREENS > 1 and not ev('(() => { for (let i = 0; i < global.display.get_n_monitors(); i++) { const m = global.display.get_monitor_geometry(i); if (%d >= m.x && %d >= m.y && %d <= m.x + m.width && %d <= m.y + m.height) return 1 } return 0 })()' % (x, y, x + side, y + side)): return []
        try: g.call('org.gnome.Shell.Screenshot', '/org/gnome/Shell/Screenshot', 'org.gnome.Shell.Screenshot', 'ScreenshotArea', g.GLib.Variant('(iiiibs)', (x, y, side, side, False, file))); p = GdkPixbuf.Pixbuf.new_from_file(file)
        except g.GLib.GError as e: why.add(f'{e.message[:300]} ({os.path.getsize(file) if os.path.exists(file) else "no"} bytes)'); return []
        d, line, n = p.get_pixels(), p.get_rowstride(), p.get_n_channels()
        return [tuple(d[u:u + 3]) for v in range(0, p.get_height(), 3) for u in range(v * line, v * line + p.get_width() * n, 3 * n)]
elif KWIN:
    # Without the shell of Plasma. Mouse, wheel and keys go over KWin's own protocol for that, windows by scripts in it, and its bus says how the screen looks.
    env['WAYLAND_DISPLAY'] = 'wl-monkey'
    desk_begins(['kwin_wayland', '--virtual', '--width', '1600', '--height', '1000', '--scale', scale, '--socket', 'wl-monkey', '--no-lockscreen', '--no-global-shortcuts'], {'KWIN_WAYLAND_NO_PERMISSION_CHECKS': '1', 'KWIN_SCREENSHOT_NO_PERMISSION_CHECKS': '1', 
        # It gives pictures away only if it paints by OpenGL: then that is the processor.
        'LIBGL_ALWAYS_SOFTWARE': '1'}, lambda: (run / 'wl-monkey').exists())
    os.environ |= {'HOME': str(top), 'XDG_RUNTIME_DIR': str(run), 'WAYLAND_DISPLAY': 'wl-monkey'}; time.sleep(2)
    import k as plasma
    try: w = plasma.Wayland()
    except OSError: sys.exit(f'no desktop: it was there and went away ({desk.poll()}): ' + (top / 'desk.log').read_text(errors='replace')[-2500:])
    fake = w.bind('org_kde_kwin_fake_input', 6); w.say(fake, 0, w.string('monkey') + w.string('tests')); w.sync()
    def ev(js):
        """What a script in KWin gives to say()."""
        try: out_ = plasma.script(js); return json.loads(out_[0]) if out_ else None
        except plasma.GLib.GError as e:
            try: ended = desk.wait(20)
            except subprocess.TimeoutExpired: ended = 'it is still there'
            tell(f'the desktop itself went away ({e.message[:120]}), how it ended: {ended}'); print('### its last words:\n' + (top / 'desk.log').read_text(errors='replace')[-3000:], flush=True); raise SystemExit(1)
    wide, high = ev('say([workspace.virtualScreenSize.width, workspace.virtualScreenSize.height])')
    # The libdrm of Debian 13 does not know the kind of card that vgem is since Linux 6.15, so its KWin paints without OpenGL and gives no pictures. Ubuntu 26.04 has both.
    try: plasma.call('org.kde.KWin', '/org/kde/KWin/ScreenShot2', 'org.freedesktop.DBus.Introspectable', 'Introspect'); SEES = True
    except plasma.GLib.GError: SEES = False; print('### this KWin gives no pictures, so nobody sees here whether a window stands still', flush=True)
    OURS = 'const all = workspace.windowList().filter(w => w.normalWindow && /hemo/i.test(`${w.resourceClass} ${w.resourceName} ${w.desktopFileName}`));'
    def rest(t): w.rest(t)
    def to(x, y): w.say(fake, 9, w.fixed(x * wide) + w.fixed(y * high)); w.sync()
    def button(n, on): w.say(fake, 2, struct.pack('II', {1: 0x110, 2: 0x112, 3: 0x111}[n], int(on))); w.sync()
    def wheel(n, across=0): [w.say(fake, 3, struct.pack('I', int(bool(across))) + w.fixed(15 if n > 0 else -15)) for _ in range(abs(n))]; w.sync()
    def finger(d): w.say(fake, 3, struct.pack('I', 0) + w.fixed(d)); w.sync()
    def lift(): pass
    def key(name):
        held, c = parts(name); codes = [*(MODS[h][0] for h in held), KEYS[c]]
        for n in codes: w.say(fake, 10, struct.pack('II', n, 1))
        for n in reversed(codes): w.say(fake, 10, struct.pack('II', n, 0))
        w.sync()
    def shape():
        what = r.choice(['size', 'size', 'max', 'max', 'max', 'unmax', 'tall', 'min', 'full', 'focus', 'tile Left', 'tile Right', 'tile Top', 'tile TopLeft', 'tile BottomRight'])
        log(what); one = OURS + f' const w = all[{r.randint(0, 9)} % all.length];'
        if what[:4] == 'tile': return ev(f'workspace.slotWindowQuickTile{what[5:]}(); say(1)')
        ev(one + ' if (w) { ' + {'size': f'w.setMaximize(false, false); w.frameGeometry = {{ x: {r.randint(0, 300)}, y: {r.randint(0, 200)}, width: {r.randint(300, 1300)}, height: {r.randint(200, 900)} }}', 'max': 'w.setMaximize(true, true)', 'unmax': 'w.setMaximize(false, false)',
            'tall': 'w.setMaximize(true, false)', 'full': 'w.fullScreen = !w.fullScreen', 'focus': 'workspace.activeWindow = w', 'min': 'w.minimized = true'}[what] + ' } say(1)')
        if what == 'min': rest(r.uniform(.05, 1.5)); back_to_it()
    def is_there(): return bool(ev(OURS + ' say(all.length)'))
    def back_to_it(): ev(OURS + ' all.forEach(w => { if (w.minimized) w.minimized = false }); if (all.length && !all.includes(workspace.activeWindow)) workspace.activeWindow = all[all.length - 1]; say(all.length)')
    def shoot(file): plasma.shot(file)
    def front(): return ev('const w = workspace.activeWindow, r = w?.frameGeometry; say(!w || w.minimized || !w.normalWindow ? null : [r.x, r.y, r.width, r.height, w.pid, w.caption])')
    def points(x, y, side):
        rd, wr = os.pipe(); got = []; t = threading.Thread(target=lambda: [got.append(b) for b in iter(lambda: os.read(rd, 1 << 20), b'')]); t.start()
        fds = plasma.Gio.UnixFDList.new(); i = fds.append(wr); os.close(wr)
        try: m = plasma.bus.call_with_unix_fd_list_sync('org.kde.KWin', '/org/kde/KWin/ScreenShot2', 'org.kde.KWin.ScreenShot2', 'CaptureArea', plasma.GLib.Variant('(iiuua{sv}h)', (round(x), round(y), round(side), round(side), {}, i)), None, 0, 20000, fds, None)[0].unpack()[0]
        except plasma.GLib.GError as e: why.add(e.message[:300]); return []
        finally: del fds; t.join(5); os.close(rd)
        d, line = b''.join(got), m['stride']; turn = 1 if m.get('format') in (16, 17, 18) else -1
        return [tuple(d[u:u + 3][::turn]) for v in range(0, m['height'], 3) for u in range(v * line, v * line + m['width'] * 4, 12)]
else:
    env['DBUS_SESSION_BUS_ADDRESS'] = 'unix:path=/none'
    (run / 'config').write_text(f'output HEADLESS-1 resolution 1600x1000 scale {scale} position 0 0\noutput * bg #336699 solid_color\nseat seat0 fallback true\ndefault_border none\nxwayland disable\nfocus_on_window_activation focus\n')
    def ends(what): return [p for p in run.glob(what) if p.is_socket()]
    desk_begins(['sway', '-c', str(run / 'config')], {'WLR_BACKENDS': 'headless', 'WLR_LIBINPUT_NO_DEVICES': '1', 'WLR_RENDERER': os.environ.get('WLR_RENDERER', 'gles2'), 'WLR_RENDERER_ALLOW_SOFTWARE': '1', 'WLR_HEADLESS_OUTPUTS': '1',
        # Since Linux 6.15 or so the cards that are none lie on a bus that an older libdrm doesn't know, and sway finds none by itself.
        **{'WLR_RENDER_DRM_DEVICE': str(f) for f in sorted(pathlib.Path('/dev/dri').glob('renderD*'))[:1]}}, lambda: ends('wayland-?') and ends('sway-ipc.*'))
    env |= {'WAYLAND_DISPLAY': ends('wayland-?')[0].name, 'SWAYSOCK': str(ends('sway-ipc.*')[0])}
    os.environ |= {'WAYLAND_DISPLAY': env['WAYLAND_DISPLAY'], 'XDG_RUNTIME_DIR': str(run)}
    def sway(*words):
        try: return subprocess.run(['swaymsg', *words], env=env, capture_output=True, text=True, timeout=10).stdout
        except subprocess.TimeoutExpired: return ''
    from wl import Wayland, ms
    w = Wayland()
    seat, mice, keyboards = w.bind('wl_seat'), w.bind('zwlr_virtual_pointer_manager_v1', 2), w.bind('zwp_virtual_keyboard_manager_v1')
    mouse = w.new(); w.say(mice, 0, struct.pack('II', seat, mouse))
    keyboard = w.new(); w.say(keyboards, 0, struct.pack('II', seat, keyboard))
    class Names(ctypes.Structure): _fields_ = [(n, ctypes.c_char_p) for n in ('rules', 'model', 'layout', 'variant', 'options')]
    xkb = ctypes.CDLL('libxkbcommon.so.0')
    xkb.xkb_context_new.restype = xkb.xkb_keymap_new_from_names.restype = xkb.xkb_keymap_get_as_string.restype = ctypes.c_void_p
    xkb.xkb_keymap_new_from_names.argtypes, xkb.xkb_keymap_get_as_string.argtypes = [ctypes.c_void_p, ctypes.POINTER(Names), ctypes.c_int], [ctypes.c_void_p, ctypes.c_int]
    keymap = ctypes.string_at(xkb.xkb_keymap_get_as_string(xkb.xkb_keymap_new_from_names(xkb.xkb_context_new(0), ctypes.byref(Names(b'evdev', b'pc105', b'us', b'', b'')), 0), 1)) + b'\0'
    fd = os.memfd_create('keys'); os.write(fd, keymap)
    w.say(keyboard, 0, struct.pack('II', 1, len(keymap)), [fd]); w.sync()
    def rest(t): w.rest(t)
    def frame(): w.say(mouse, 4); w.sync()
    def to(x, y): w.say(mouse, 1, struct.pack('IIIII', ms(), round(x * 10000), round(y * 10000), 10000, 10000)); frame()
    def button(n, on): w.say(mouse, 2, struct.pack('III', ms(), {1: 0x110, 2: 0x112, 3: 0x111}[n], on)); frame()
    def wheel(n, across=0): w.say(mouse, 5, struct.pack('I', 0)); w.say(mouse, 7, struct.pack('II', ms(), across) + w.fixed(15 * n) + struct.pack('i', n)); frame()
    def finger(d): w.say(mouse, 5, struct.pack('I', 1)); w.say(mouse, 3, struct.pack('II', ms(), 0) + w.fixed(d)); frame()
    def lift(): w.say(mouse, 5, struct.pack('I', 1)); w.say(mouse, 6, struct.pack('II', ms(), 0)); frame()
    def key(name):
        held, c = parts(name); m = 0
        for h in held: w.say(keyboard, 1, struct.pack('III', ms(), MODS[h][0], 1)); m |= MODS[h][1]
        if m: w.say(keyboard, 2, struct.pack('IIII', m, 0, 0, 0))
        for on in (1, 0): w.say(keyboard, 1, struct.pack('III', ms(), KEYS[c], on))
        for h in held: w.say(keyboard, 1, struct.pack('III', ms(), MODS[h][0], 0))
        if m: w.say(keyboard, 2, struct.pack('IIII', 0, 0, 0, 0))
        w.sync()
    def shape():
        what = r.choice(['floating toggle', 'floating toggle', f'resize set {r.randint(300, 1300)} {r.randint(200, 900)}', 'fullscreen toggle', 'fullscreen toggle', 'split toggle', 'layout toggle tabbed split', 'focus next', 'move scratchpad', 'scratchpad show', 'workspace 2', 'workspace 1', 'move workspace 2', 'scale'])
        if what == 'scale': what = f'output HEADLESS-1 scale {r.choice(SCALES)}'
        log(what); sway(*what.split())
        if what in ('workspace 2', 'move scratchpad') and r.random() < .7: rest(r.random()); back = {'workspace 2': 'workspace 1', 'move scratchpad': 'scratchpad show'}[what]; log(back); sway(*back.split())
    def is_there(): return '"app_id": "' in sway('-t', 'get_tree')
    def back_to_it(): sway('[app_id=".*"] move container to workspace 1'); sway('workspace 1'); sway('[app_id=".*"] focus')
    def shoot(file): subprocess.run(['grim', file], env=env)
def write(text):
    for c in text: key('space' if c == ' ' else c); rest(.002)

# --- The browser --------------------------------------------------------------------------------
kept = top / '.local/share/hemo/default'
kept.mkdir(parents=True, mode=0o700)
# What isn't an address is searched for here and at nobody else's.
(kept / 'search').write_text(HOME + 'plain.html?q=%s\n'); (kept / 'quiet').write_text('off\n')
# Each walk has the switches of Settings as somebody may have them: `Profile.open` and `last_side` say what the files are called. The eye needs pages with their own colours, so none is made dark.
# In 0.10.0 a window with the tabs away took five seconds to show, and no hands ever had them there from the start.
pick = random.Random(seed + 2)
HAS = {'side': pick.choice(['top 240', 'top 240', 'top 240 bar', 'side 240', 'side 180', 'away 240', 'away 300']), 'look': pick.choice(['', '', 'dark', 'light', 'dark pages']), 'default-zoom': pick.choice(['', '', '80', '125', '150']), 'home': pick.choice(['', '', f'on\n{HOME}plain.html'])} | {n: pick.choice(['', '', v]) for n, v in (('links', 'small'), ('places', 'off'), ('reopens', 'on'), ('caret', 'on'), ('ask-save', 'on'), ('offer-logins', 'off'))}
for name, text in HAS.items(): text and (kept / name).write_text(text + '\n')
print(f'### seed {seed} has', ', '.join(f'{n}: {t.split(chr(10))[0]}' for n, t in HAS.items() if t), flush=True)
# PINS=1: with 3, 8 or 25 favourites, which since 0.11 stand before the tabs above the page, too, some of the same address as a tab that is open.
if os.environ.get('PINS'): (kept / 'bookmarks').write_text('[Favourites]\n' + ''.join(f'{HOME}{NAMES[k % len(NAMES)]}.html{f"?{k}" if k >= len(NAMES) else ""} {NAMES[k % len(NAMES)].title()} {k}\n' for k in range([3, 8, 25][seed % 3])))
if FROM: shutil.copytree(FROM, kept, symlinks=True, dirs_exist_ok=True)
if NIGHT: (kept / 'reopens').write_text('on\n')
out = open(top / 'said', 'wb')
WITH = [p for p in sorted(GIVE.iterdir()) if r.random() < .6] if GIVE else []
def begin(*pages): return subprocess.Popen([binary, *(x for p in WITH for x in ('--plugin', str(p))), *(HOME + p for p in pages)], cwd=top, env=env, stdout=out, stderr=subprocess.STDOUT, start_new_session=True)
def said(): return (top / 'said').read_bytes().decode(errors='replace')
def children(pid): return [int(p) for p in subprocess.run(['pgrep', '-P', str(pid)], capture_output=True, text=True).stdout.split()]

# A page says its last words to the browser and not to us. So this reads the kernel's own list of how each process ended (`man 5 acct`), if whoever started this has it write one: ACCT=FILE.
ACCT, acct_at, how_ended = os.environ.get('ACCT'), 0, {}
def ended():
    """How processes that the browser had started ended since the last time, but for those that somebody ended (signal 9) and those that were through (0)."""
    global acct_at
    out = []
    if not ACCT: return out
    with open(ACCT, 'rb') as f: f.seek(acct_at); new = f.read()
    for at in range(0, len(new) - 63, 64):
        flag, version, _, code, uid, gid, pid, parent = struct.unpack_from('<BBHIIIII', new, at); acct_at += 64
        if version & 15 != 3 or parent != browser.pid: continue
        how = f'signal {code & 127}' if code & 127 else f'status {code >> 8 & 255}'; how_ended[how] = how_ended.get(how, 0) + 1
        if how not in ('signal 9', 'status 0'): out.append((pid, how))
    return out
steps, found, starts, killed = [], 0, 1, 0
def log(s):
    steps.append(s)
    if os.environ.get('V'): print(time.strftime('%H:%M:%S', time.gmtime()), s, flush=True)
def tell(what):
    global found
    found += 1
    print(f'### FOUND, seed {seed} at step {len(steps)}: {what}\n{said()[-2500:]}\n### LAST: {" | ".join(steps[-18:])}', flush=True)
    out.seek(0); out.truncate()

def spot(): return r.random() * .97 + .01, .12 + r.random() * .86
def go(text): key('C+l'); rest(.03 + r.random() * .1); write(text); key('enter')
def address():
    n = r.choice([*NAMES, *NAMES, 'box', 'box', 'boxes', 'slow', 'get.bin', 'doc.pdf']); log('address ' + n)
    if r.random() < .3: key('C+t'); rest(.05)
    go(f'127.0.0.1:{PORT}/{n if "." in n else n + ".html"}'); wait_for_it()
def scroll():
    x, y = spot(); to(x, y); n, d = r.randint(1, 9), r.choice([1, 1, 1, -1]) * r.choice([1, 1, 3]); log(f'wheel {x:.2f},{y:.2f} {n}x{d}')
    for _ in range(n): wheel(d, r.random() < .06); rest(r.choice([.004, .016, .03]))
def touchpad():
    x, y = spot(); to(x, y); n, d = r.randint(3, 25), r.choice([1, 1, -1]) * r.uniform(2, 30); log(f'finger {x:.2f},{y:.2f} {n}x{d:.0f}')
    for _ in range(n): finger(d); rest(.008)
    lift()
def click():
    # Half of them where the links are.
    x, y = spot() if r.random() < .5 else (r.random(), r.uniform(.1, .22)); n = r.choice([1] * 9 + [2, 2, 3]); log(f'click{n} {x:.2f},{y:.2f}'); to(x, y); button(n, 1); button(n, 0)
    if n == 3: rest(.1); [key('down') for _ in range(r.randint(1, 9))]; key(r.choice(['enter', 'esc', 'esc']))
def drag():
    (x, y), (a, b), n = spot(), spot(), r.randint(2, 12)
    if r.random() < .5: x = a = .993
    log(f'drag {x:.2f},{y:.2f} to {a:.2f},{b:.2f}'); to(x, y); button(1, 1)
    for i in range(1, n + 1): to(x + (a - x) * i / n, y + (b - y) * i / n); rest(.008)
    if r.random() < .3: press(r.choice(LEAVES))
    button(1, 0)
def bar():
    """The bars of the window: a click, the right button, twice, or a tab or whatever else lies there pulled somewhere, also out of the window, and now and then something else in the middle of that."""
    # On top and at the side, and the buttons beside the menu more often, since plugins have theirs there. The very corner closes the window.
    x, y = r.choice([(r.random() * .95, r.uniform(.004, .075)), (r.random() * .15, r.uniform(.004, .99)), (r.uniform(.86, .99), .058), (r.uniform(.03, .14), .015)])
    what = r.choice(['click', 'click', 'click', 'menu', 'twice', 'pull', 'pull', 'pull', 'pull']); log(f'bar {what} {x:.2f},{y:.2f}'); to(x, y); rest(.01)
    if what == 'menu': button(3, 1); button(3, 0); rest(r.choice([.02, .15])); [key('down') for _ in range(r.randint(0, 7))]; return key(r.choice(['enter', 'esc', 'esc']))
    button(1, 1)
    for _ in range(r.randint(1, 3) if what == 'pull' else 0):
        (a, b), n = r.choice([(min(max(x + r.uniform(-.3, .3), 0), .99), y), (x, min(max(y + r.uniform(-.3, .3), 0), .99)), spot()]), r.randint(2, 20)
        for i in range(1, n + 1): to(x + (a - x) * i / n, y + (b - y) * i / n); rest(.008)
        x, y = a, b
        if r.random() < .3: press(r.choice(['esc', *LEAVES]))
    button(1, 0)
    if what == 'twice': button(1, 1); button(1, 0)
    # A panel, a sheet or a menu may be open now.
    if r.random() < .4: rest(.1); write(r.choice(WORDS)); key(r.choice(['enter', 'tab', 'esc', 'down']))
LEAVES = ['C+r', 'f5', 'C+S+r', 'A+left', 'A+right', 'C+w', 'C+t', 'C+S+t', 'C+tab', 'C+S+tab', 'C+1', 'C+2', 'C+9']
def press(k): log(k); key(k)
def any_key(): press(r.choice(['pgdn', 'pgup', 'space', 'S+space', 'home', 'end', 'down', 'up', 'tab', 'S+tab', 'enter', 'esc', 'f6', 'C+a', 'C+c', 'C+v', 'C+z', 'back', 'left', 'right']))
def wait_for_it(): rest(r.choice([0, 0, .2, .8, 1.4, 2]))
def leave(): press(r.choice(LEAVES)); wait_for_it()
def inside(): press(r.choice(['C+,', 'C+h', 'C+j', 'C+S+o', 'C+S+b', 'C+S+s', 'C+d', 'esc', 'esc', 'f11', 'C+n', 'C+S+n', 'C+p', 'C+u']))
def zoom(): press(r.choice(['C+=', 'C+=', 'C+-', 'C+-', 'C+0']))
def find():
    log('find'); key('C+f'); rest(.05); write(r.choice(WORDS)); [key(r.choice(['enter', 'enter', 'S+enter', 'f3'])) for _ in range(r.randint(0, 5))]
    if r.random() < .6: key('esc')
def kill():
    global killed
    def is_page(p):
        try: return b'--page' in pathlib.Path(f'/proc/{p}/cmdline').read_bytes()
        # It has just gone by itself.
        except OSError: return False
    all_pages = [p for p in children(browser.pid) if is_page(p)] if browser.poll() is None else []
    if all_pages: log('kill a page'); killed += 1; os.kill(r.choice(all_pages), signal.SIGKILL)
def touch():
    # One finger that pushes the page, or two that pull it larger or smaller.
    if not GNOME: return scroll()
    (x, y), n, two = spot(), r.randint(4, 24), r.random() < .3
    a, b = r.uniform(-.1, .1), r.choice([-1, -1, 1]) * r.uniform(.05, .5); log(f'{"fingers" if two else "finger pushes"} {x:.2f},{y:.2f} {a:.2f},{b:.2f}')
    at = lambda i, dx, dy: f'[{i}, {min(max(x + dx, .01), .99):.3f} * w, {min(max(y + dy, .06), .98):.3f} * h]'
    from_, to_ = ([at(0, 0, 0)], [at(0, a, b)]) if not two else ([at(0, -.05, 0), at(1, .05, 0)], [at(0, -.05 - b / 4, a), at(1, .05 + b / 4, a)])
    ev(f'(() => {{ if (Object.keys(desk.at).length) return 0; const [w, h] = global.stage.get_size(); [{", ".join(from_)}].forEach(p => desk.touch(...p)); desk.fly({n}, 8, [{", ".join(to_)}], true); return 1 }})()'); rest(n * .009 + .05)
def edge():
    """One to three fingers on the edge of the window in front, at once or one after the other, pulled a little: GNOME 50.2 to 50.7, 51.0 and 51.1 fall over, with all windows, if somebody names a finger that they have taken away already.
    Never at a window of somebody else: GNOME's own Settings (GTK 4) names the last of two fingers twice, and GNOME 50 ends with that, whatever the browser does (53076841618)."""
    if not GNOME: return
    n, side, far, apart = r.choice([1, 2, 2, 2, 3]), r.choice(['below', 'below', 'right', 'left', 'above']), r.uniform(1, 14), r.random() < .3; still = .25
    # EDGE='3 below 4': always so many fingers there, so far from it, at once, and only when the window stands still.
    if os.environ.get('EDGE'): n, side, far = os.environ['EDGE'].split(); n, far, apart, still = int(n), float(far), False, .7
    log(f'edge {n} {side} {far:.0f}{" apart" if apart else ""}')
    ev(f"""(() => {{ const w = global.display.focus_window; if (!/hemo/i.test(w?.get_wm_class() ?? '') || Object.keys(desk.at).length) return 0; if (w.is_fullscreen()) w.unmake_fullscreen(); w.unmaximize(w.maximize.length ? 3 : undefined);
        w.move_resize_frame(true, 200, 120, 900, 560); return 1 }})()"""); rest(still)
    ev(f"""(() => {{ const w = global.display.focus_window; if (!/hemo/i.test(w?.get_wm_class() ?? '') || Object.keys(desk.at).length) return 0; const f = w.get_frame_rect(), side = '{side}', far = {far:.1f};
        const at = k => {{ const s = .3 + k * .15; return side === 'below' ? [f.x + f.width * s, f.y + f.height + far] : side === 'above' ? [f.x + f.width * s, f.y - far] : side === 'right' ? [f.x + f.width + far, f.y + f.height * s] : [f.x - far, f.y + f.height * s] }};
        const all = Array.from({{ length: {n} }}, (_, k) => k), go = () => desk.fly({r.randint(2, 12)}, 8, all.map(k => [k, at(k)[0] + {r.randint(-40, 40)}, at(k)[1] + {r.randint(-40, 40)}]), true);
        all.forEach(k => {int(apart)} ? GLib.timeout_add(0, k * {r.randint(1, 60)}, () => {{ desk.touch(k, ...at(k)); return false }}) : desk.touch(k, ...at(k))); if ({int(apart)}) GLib.timeout_add(0, 220, () => {{ go(); return false }}); else go(); return 1 }})()"""); rest(.3)
def three():
    """A swipe with three fingers that begins on the bar of a window, while the browser is slow: it runs for 1.5 ms and stands for 12. That is a gesture of GNOME itself, which takes the fingers away once the last that came down has gone
    16 pixels. A browser that has heard of the move and not yet of that asks to be moved by one of them, and GNOME 50.2 to 50.7 falls over. By chance that came once in 9,000 touches (seed 5123 of 090b). Mostly only one of them lies on our
    bar and the others above the window, so that the browser knows nothing of these (seed 6204 of 091c), and now and then they come one after the other, moving at once."""
    if not GNOME or browser.poll() is not None: return
    dx, dy = r.choice([(-180, 0), (180, 0), (0, 160), (0, -90)]); high, one, late, n = r.uniform(6, 30), r.choice([-1, 0, 1, 2]), r.choice([0, 0, r.randint(5, 40)]), r.choice([4, 8, 16])
    log(f'three {dx},{dy} at {high:.0f} in {n}' + (f', only number {one + 1}' if one >= 0 else '') + (f', {late} ms apart' if late else ''))
    if not ev(f"""(() => {{ const w = global.get_window_actors().map(a => a.meta_window).find(w => w.get_pid() == {browser.pid} && /hemo/i.test(w.get_wm_class() ?? '')); if (!w || Object.keys(desk.at).length) return 0; if (w.is_fullscreen()) w.unmake_fullscreen();
        w.unmaximize(w.maximize.length ? 3 : undefined); const [W, H] = global.stage.get_size(); w.move_resize_frame(true, W * .12, H * .2, W * .7, H * .6); w.activate(global.get_current_time()); return 1 }})()"""): return
    # All three on the screen: what is beyond it counts for GNOME's gesture, and no window hears of it.
    spot = f"const f = global.display.focus_window?.get_frame_rect(); if (!f) return 0; const at = k => [f.x + f.width * [.5, .62, .74][k], f.y + ({one} < 0 || k === {one} ? {high:.1f} : -60)];"
    rest(.8); slow = True
    if not late: ev(f'(() => {{ {spot} [0, 1, 2].forEach(k => desk.touch(k, ...at(k))); return 1 }})()'); rest(r.choice([.02, .1, .2]))
    def drag_on():
        while slow:
            for how, t in ((signal.SIGSTOP, .012), (signal.SIGCONT, .0015)):
                try: os.kill(browser.pid, how)
                except ProcessLookupError: return
                time.sleep(t)
    t = threading.Thread(target=drag_on); t.start()
    try:
        rest(.01)
        # After the swipe they go on for a quarter of a second, slowly: a window that asks late asks then.
        on = f'desk.fly({n}, 8, all.map(([k, x, y]) => [k, x + {dx}, y + {dy}]), false).then(() => desk.fly(30, 8, all.map(([k, x, y]) => [k, x + {dx} + 30, y + {dy} + 24]), false))'
        if late: ev(f'(() => {{ {spot} [0, 1, 2].forEach(k => GLib.timeout_add(0, k * {late}, () => {{ const all = [[k, ...at(k)]]; desk.touch(...all[0]); {on}; return false }})); return 1 }})()'); rest(.1)
        else: ev(f'(() => {{ const all = Object.entries(desk.at).map(([k, [x, y]]) => [+k, x, y]); {on}; return 1 }})()')
        rest(.6)
    finally: slow = False; t.join()
    rest(.2); ev('Object.keys(desk.at).forEach(id => desk.lift(+id)); 1'); rest(.2)
def pause(): t = r.choice([.3, .6, 1.2, 2.5]); log(f'wait {t}'); rest(t)
def pair():
    global tabs
    # An address typed, and a moment later the same page from another program: PAIR=1 does nothing but that, and closes what came.
    n = 'plain' if r.random() < .7 else r.choice(NAMES); log('pair ' + n)
    # With the tabs at the side Ctrl+T only asks where to.
    if r.random() < .3 and not aside: key('C+t'); tabs += 1; rest(.05)
    go(f'127.0.0.1:{PORT}/{n}.html'); wait_for_it(); rest(r.choice([0, 0, .02, .05, .15, .4]))
def seconds():
    """The seconds, 0 to 7, that the lower right corner of the window in front shows, and which window that is. Nothing where no page of this server is."""
    if not (GNOME or KWIN and SEES): return None
    at = front()
    if not at: return None
    x, y, wide_, high_, *who = at; side, seen = min(260, wide_, high_), [0] * 8
    for c in points(x + wide_ - side, y + high_ - side, side):
        for n, q in enumerate(CLOCK):
            if abs(c[0] - q[0]) < 9 and abs(c[1] - q[1]) < 9 and abs(c[2] - q[2]) < 9: seen[n] += 1
    all_ = {n for n in range(8) if seen[n] >= 6}
    return (all_, who) if all_ else None
looks = still = 0; why = set()
def cmdline(p):
    try: return pathlib.Path(f'/proc/{p}/cmdline').read_bytes()
    except OSError: return b''
def desk_stood():
    """Whether GNOME itself did nothing for four seconds and more until a moment ago"""
    now = time.time() % 86400; return any(ms_ > 4000 and (now - int(t[:2]) * 3600 - int(t[3:5]) * 60 - float(t[6:])) % 86400 < 8 for t, ms_ in ev('globalThis.gaps') or [])
def watch():
    """Whether the window in front goes on showing an old second."""
    global looks, still
    def is_now(all_): t = int(time.time()); return any((t - back) % 8 in all_ for back in (0, 1, 2))
    a = seconds()
    if not a: return
    looks += 1
    if is_now(a[0]): return
    for _ in range(4):
        rest(1.2); b = seconds()
        if not b or b != a or is_now(b[0]): return
    still += 1; file = f'{os.environ.get("LOOKS", "/tmp")}/still-{seed}-{len(steps)}'; shoot(file + '.png')
    if KWIN: ev('const w = workspace.activeWindow; w.fullScreen = false; w.setMaximize(false, false); w.frameGeometry = { x: 120, y: 120, width: 1100, height: 700 }; say(1)')
    else: ev('(() => { const w = global.display.focus_window; w.is_fullscreen() && w.unmake_fullscreen(); w.unmaximize(w.maximize.length ? 3 : undefined); w.move_resize_frame(true, 120, 120, 1100, 700) })(); 1'); rest(2); c = seconds(); shoot(file + '-after.png')
    # A page that this walk killed has no process: it gets one when it loads again, and none goes. One that hangs had one, which goes then.
    def pages(): return {p for p in children(a[1][0]) if b'--page' in cmdline(p)}
    was = pages(); key('C+r'); rest(8); now = pages()
    if killed and now - was and not was - now: still -= 1; return log('a page stood in front that I had killed')
    tell(f'THE WINDOW STANDS STILL: "{a[1][1]}" of {"the browser" if a[1][0] == browser.pid else "a private window"} shows second {sorted(a[0])} for five seconds; another size {"mends it" if c and is_now(c[0]) else "does not mend it"}: {c and sorted(c[0])} at {int(time.time()) % 8}, load {os.getloadavg()[0]:.0f}')
DEEDS = {'wheel': (scroll, 26), 'finger': (touchpad, 8), 'click': (click, 12), 'drag': (drag, 6), 'bar': (bar, 9), 'key': (any_key, 9), 'leave': (leave, 14), 'address': (address, 9), 'inside': (inside, 4), 'zoom': (zoom, 2), 'find': (find, 2), 'shape': (shape, 5), 'kill': (kill, .4), 'pause': (pause, 4), 'touch': (touch, 5), 'edge': (edge, 3), 'three': (three, 1)}
added = 0
def plug():
    global added
    what = r.choice(['letters', 'letters', 'letters', 'film', 'film', 'command', 'command', 'add', 'add', 'settings']); log('plugin ' + what)
    if what == 'letters': key('f'); rest(r.choice([0, .05, .2, .6])); [key(r.choice('sadfjklewcmpgh')) for _ in range(r.randint(0, 3))]
    elif what == 'film': [key(r.choice('][\\')) for _ in range(r.randint(1, 4))]
    elif what == 'command': key('C+l'); rest(.1); write(r.choice(['others', 'louder', 'shout'])); rest(r.choice([.1, .4])); [key('down') for _ in range(r.randint(0, 3))]; key('enter')
    elif what == 'settings': key('C+,'); rest(.5); write('plug'); rest(.3); [key('tab') for _ in range(r.randint(1, 12))]; key('enter'); rest(.3); [key('tab') for _ in range(r.randint(0, 3))]; key(r.choice(['enter', 'esc']))
    else:
        # The question stands on "No", and "Add" is one further.
        n = r.choice(sorted(p.name for p in GIVE.iterdir())); log(n); subprocess.Popen([binary, 'plugin', 'add', f'http://localhost:{PORT}/give/{n}/plugin.json'], env=env, cwd=top, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        rest(r.choice([.3, .8, 1.5])); key(r.choice(['tab', 'tab', 'tab', 'esc'])); key('enter'); added += 1
if GIVE: DEEDS['plug'] = (plug, 14)
if GNOME and SCREENS > 1: DEEDS['screens'] = (screens, 9)
forms, nights, mornings = 0, {}, []
def writes():
    """A form that somebody begins and leaves there."""
    global forms
    forms += 1; log(f'writes w{forms}'); key('C+t'); rest(.1); go(f'127.0.0.1:{PORT}/fields.html?w{forms}'); rest(2.2)
    for k in range(r.randint(1, 6)):
        write(' '.join(r.choice(WORDS) for _ in range(r.randint(1, 3)))); key('tab')
        if r.random() < .5: key('down')
        key('tab'); [key('tab') for _ in range(3)]
        if r.random() < .5: key('space')
        key('tab'); key('tab')
    # Most stay in a tab of their own.
    if r.random() < .8: key('C+t'); rest(.1); go(f'127.0.0.1:{PORT}/plain.html')
    if r.random() < .2: night()
def kept_tabs():
    """How often each address is in the file of the tabs, which has those that were closed as well"""
    try: return collections.Counter(a.decode() for a in re.findall(rb'http://127\.0\.0\.1:\d+(/[a-z.]+(?:\?[a-z0-9]*)?)', (kept / 'tabs').read_bytes()))
    except OSError: return collections.Counter()
def open_tabs():
    """The addresses of the tabs that were open at the end, as the file `tabs` has them (profile/past.blood, formats 5 and 6): with those that were closed since, `kept_tabs` has more."""
    try: b, i = (kept / 'tabs').read_bytes(), 0
    except OSError: return collections.Counter()
    def number():
        nonlocal i
        v = k = 0
        while True:
            c = b[i]; i += 1; v |= (c & 127) << k; k += 7
            if c < 128: return v
    def text():
        nonlocal i
        n = number(); i += n; return b[i - n:i].decode()
    out = collections.Counter(); what = number()
    if what not in (5, 6): raise ValueError(f'the file of the tabs has format {what}: read profile/past.blood')
    for _ in range(number()):
        visits = []
        for _ in range(number()): visits.append(text()); text(); i += 4
        at, was_open = number(), number(); number(); text(); number()
        for _ in range(number()): text(), number(), text(), text(), text(), [text() for _ in range(number())], text(), number()
        number(), number(), text(), text()
        if was_open and visits: out['/' + visits[at].split('/', 3)[-1]] += 1
    return out
def own_windows():
    if GNOME: return ev(f'global.get_window_actors().map(a => a.meta_window).filter(w => w.get_pid() == {browser.pid} && !w.is_override_redirect?.()).length') or 0
    if KWIN: return ev(f'say(workspace.windowList().filter(w => w.normalWindow && w.pid == {browser.pid}).length)') or 0
    return sway('-t', 'get_tree').count(f'"pid": {browser.pid},')
def below(pid): return [q for p in children(pid) for q in [p, *below(p)]]
def program(p):
    try: return pathlib.Path(f'/proc/{p}/cmdline').read_bytes().replace(b'\0', b' ').decode(errors='replace')
    except OSError: return ''
def evening(how):
    """The browser ends. Answers how often each address is in the file then."""
    global ending
    had = own_windows(); began, all_ = time.time(), below(browser.pid); ending = True; nights[how] = nights.get(how, 0) + 1
    if how == 'keys': key('C+q')
    elif how == 'crash': browser.kill()
    else:
        browser.terminate()
        # At a logout everybody hears it, the pages too.
        for p in all_ if how == 'logout' else []:
            try: os.kill(p, signal.SIGTERM)
            except OSError: pass
    try: code = browser.wait(5 if how == 'keys' else 20)
    except subprocess.TimeoutExpired:
        # It asks first, or a private window in front heard the key.
        if how == 'keys': log('told'); told_to_end()
        else: tell(f'it does not end ({how})'); browser.kill(); browser.wait()
    else:
        if code not in (0, -signal.SIGTERM, -signal.SIGKILL) or 'trap' in said(): tell(f'the browser ended with {code} ({how})')
    for pid, why_ in ended(): tell(f'A PAGE ENDED BY ITSELF while the browser ended ({how}): process {pid}, {why_}')
    # Before 0.11 nobody kept that, and there was no key for it.
    now = time.time(); (kept / 'tabs.key').exists() and due.update({who: [words, 0] for who, (words, at, _) in typed.items() if words and (how not in ('crash', 'logout') or now - at > 30)}); typed.clear()
    # Nobody promised the words of a tab that was closed, for the day after: one that still slept tells nobody that it goes.
    there, all_ever = open_tabs(), kept_tabs()
    for who in [*due]:
        n = there[f'/fields.html?{who}']; form_log.setdefault(who, []).append(f'{time.strftime("%H:%M:%S", time.gmtime())} evening ({how}), open {n} times, {all_ever[f"/fields.html?{who}"]} times in the file')
        if n != 1: log(f'no longer asked for: {who}, open {n} times'); del due[who]
    # A private window is a browser of its own and stays. Everything else has to go.
    took = time.time() - began; rest(3); stay = [p for p in all_ if program(p)]; log(f'evening: {how}, {had} windows, gone after {took:.1f} s, {len(all_)} processes, {len(stay)} stay')
    for p in stay:
        if '--private' not in program(p) and not any('--private' in program(q) for q in stay): tell(f'STILL THERE 3 s after the browser ended ({how}): {program(p)[-200:]}')
        try: os.kill(p, signal.SIGTERM)
        except OSError: pass
    return kept_tabs()
def morning(before):
    global browser, starts, ending
    was = top / 'evening'; shutil.rmtree(was, ignore_errors=True); shutil.copytree(kept, was, symlinks=True, ignore=lambda d, all_: [n for n in all_ if (pathlib.Path(d) / n).is_socket()])
    t = time.time(); browser = begin(); starts += 1; ending = False
    while not own_windows() and browser.poll() is None and time.time() < t + 20: rest(.05)
    # How the profile was before a start that took long, to look at it by hand.
    if time.time() - t > 2: shutil.copytree(was, f'{os.environ.get("LOOKS", "/tmp")}/slow-{seed}-{len(steps)}', symlinks=True, dirs_exist_ok=True)
    if not own_windows(): tell(f'NO WINDOW {time.time() - t:.0f} s after the start, with {sum(before.values())} addresses in the file, and the browser says {browser.poll()}')
    mornings.append((round(time.time() - t, 2), sum(before.values()))); log(f'morning: a window after {mornings[-1][0]} s, {mornings[-1][1]} addresses')
def night():
    global quiet
    how = r.choice(['told', 'keys', 'logout', 'crash']); quiet = r.random() < .5; before = evening(how); morning(before)
    # Somebody who starts it and ends it again has the same tabs as before.
    if quiet:
        rest(r.choice([.3, 2.5, 4])); had = own_windows(); after = evening('at once')
        if after != before: tell(f'THE TABS CHANGED over a start and an end ({how}): gone {dict(before - after)}, new {dict(after - before)}, of {sum(before.values())}')
        morning(after); rest(2.5); have = own_windows(); quiet = False
        if have < had: tell(f'{had} WINDOWS came in the morning, and {have} after an end at once')
    # They look at what they had, the last of it first: a page is there again only once somebody goes to its tab.
    if r.random() < .7: key('C+9'); rest(2); [(key('C+S+tab'), rest(2)) for _ in range(r.choice([2, 5, 9]))]
if NIGHT: DEEDS |= {'night': (night, float(os.environ['NIGHT'])), 'writes': (writes, 2)}
if os.environ.get('ONLY'): DEEDS = {k: v for k, v in DEEDS.items() if k in os.environ['ONLY'].split(',')}

closed = 0
def fewer(most=12):
    """A click in Settings may have links from other programs open in a small window each (`links` in the profile), and each question here is such a link. Nobody closed those: 270 windows held 1.7 GB on 31 December,
    which looked like a leak. So the oldest go, as with a person, all but the first."""
    global closed
    if GNOME: n = ev(f'(() => {{ const all = global.get_window_actors().map(a => a.meta_window).filter(w => w.get_pid() == {browser.pid} && !w.is_override_redirect?.()).sort((a, b) => a.get_stable_sequence() - b.get_stable_sequence()); const old = all.slice(1, Math.max(1, all.length - {most})); old.forEach(w => w.delete(global.get_current_time())); return old.length }})()') or 0
    elif KWIN: n = ev(f'const all = workspace.windowList().filter(w => w.normalWindow && w.pid == {browser.pid}), old = all.slice(1, Math.max(1, all.length - {most})); old.forEach(w => w.closeWindow()); say(old.length)') or 0
    else:
        def ours(n): return ([n['id']] if n.get('pid') == browser.pid else []) + [i for c in n.get('nodes', []) + n.get('floating_nodes', []) for i in ours(c)]
        try: all_ = sorted(ours(json.loads(sway('-t', 'get_tree') or '{}')))
        except ValueError: return
        old = all_[1:max(1, len(all_) - most)]; n = len(old)
        for i in old: sway(f'[con_id={i}] kill')
    if n: closed += n; log(f'closes {n} windows')
def answers():
    """Whether it still opens a page that somebody asks for from outside: that takes the browser's own process, a page and the network."""
    word = f'ping{len(steps)}'
    ask = subprocess.Popen([binary, f'{HOME}plain.html?{word}'], env=env, cwd=top, stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
    end = time.time() + 40
    while time.time() < end and browser.poll() is None:
        if word in heard: return True
        rest(.05)
    if browser.poll() is not None: return True
    look(ask)
    # Late is something else than never.
    end = time.time() + 40
    while time.time() < end:
        if word in heard: print(f'### it came after all, after {time.time() - end + 80:.0f} s', flush=True); return True
        rest(.2)
    return False
def look(ask):
    """What it does meanwhile: a picture, whether whoever asked is through, and where each thread of the browser stands, twice."""
    print(f'### NO ANSWER, seed {seed} at step {len(steps)}, load {os.getloadavg()[0]:.0f}: whoever asked: {ask and ask.poll()}, {len(heard)} heard, LAST: {" | ".join(steps[-60:])}', flush=True)
    print('asked of the server, seconds ago:', ' '.join(f'{time.time() - t:.1f}:{p}@{c}' for t, p, c in asked_for), flush=True)
    for name, k in [('now', ''), ('asked-again', None), ('side', 'C+S+s'), ('address', 'C+l'), ('next', 'C+tab')]:
        try:
            if name == 'asked-again':
                # A private window is a browser of its own and may lie in front of the one that was asked.
                if GNOME: ev(f'global.get_window_actors().map(a => a.meta_window).filter(w => w.get_pid() == {browser.pid}).forEach(w => {{ if (w.minimized) w.unminimize(); w.activate(global.get_current_time()) }}); 1'); rest(1)
                elif KWIN: back_to_it(); rest(1)
                subprocess.Popen([binary, HOME + 'plain.html?again'], env=env, cwd=top, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL); rest(1.5)
            if k: key(k); rest(1.5)
            shoot(f'{os.environ.get("LOOKS", "/tmp")}/no-answer-{seed}-{len(steps)}-{name}.png')
        except Exception as e: print('no picture', e)
    def read(path):
        try: return pathlib.Path(path).read_text().strip()
        except OSError as e: return str(e)
    for _ in range(2):
        for p in [browser.pid, *children(browser.pid)]:
            for t in sorted(pathlib.Path(f'/proc/{p}/task').glob('*')): stat = read(t / 'stat').rsplit(')', 1)[-1].split(); print(p, read(f'/proc/{p}/cmdline').replace(chr(0), ' ')[-60:], '|', t.name, read(t / 'comm'), stat[:1], 'ticks', stat[11:13], read(t / 'wchan'), read(t / 'syscall')[:40])
        time.sleep(2)

def end_others():
    """While the first browser is gone, a page that another program asks for begins one, and that is the browser from then on: all later ones only tell it what they were to open, and end."""
    def lives(p):
        try: return b'bin/hemo' in pathlib.Path(f'/proc/{p}/cmdline').read_bytes()
        except OSError: return False
    all_ = [p for p in children(os.getpid()) if p != browser.pid and lives(p)]
    for how in (signal.SIGTERM, signal.SIGKILL):
        for p in filter(lives, all_): os.kill(p, how)
        end = time.time() + 10
        while time.time() < end and any(map(lives, all_)): time.sleep(.1)
def told_to_end():
    browser.terminate()
    try: code = browser.wait(20)
    except subprocess.TimeoutExpired: tell('it does not end when it is told to'); browser.kill(); browser.wait()
    else:
        if code not in (0, -signal.SIGTERM) or 'trap' in said(): tell(f'the browser ended with {code} when it was told to')
browser = begin(*([] if FROM else ['box.html', 'long.html', 'sticky.html'])); rest(3); back_to_it(); GNOME and ev('(() => { ' + ONE % 0 + ' w?.maximize(w.maximize.length ? 3 : undefined) })(); 1'); KWIN and ev(OURS + ' all[0]?.setMaximize(true, true); say(1)'); rest(.5)
if not is_there(): print('no window at the start:', said()[-1500:]); found += 1
# SCRIPT=FILE: that, with everything this file has, instead of any deed.
if os.environ.get('SCRIPT'):
    try: exec(pathlib.Path(os.environ['SCRIPT']).read_text())
    finally:
        for p in [browser, desk]:
            p.terminate()
            try: p.wait(8)
            except subprocess.TimeoutExpired: p.kill()
        shutil.rmtree(top, ignore_errors=True)
    sys.exit()
if ACCT and browser.poll() is None:
    # Whether that is seen at all: one page ends on purpose.
    ended(); one = [p for p in children(browser.pid) if b'--page' in pathlib.Path(f'/proc/{p}/cmdline').read_bytes()][-1]; os.kill(one, signal.SIGABRT); seen = []
    for _ in range(50):
        seen += ended()
        if one in dict(seen): break
        rest(.2)
    # The process around a page tells of the one in it with a status: 134 for signal 6.
    print(f'### a page that I ended on purpose was seen: {seen}' if one in dict(seen) else f'### BLIND: I ended page {one}, and the list says {seen}', flush=True); found += one not in dict(seen)
until, asked, tabs, aside, heard_before = time.time() + 60 * minutes, time.time(), 3, HAS['side'][0] != 't', 0
try:
    while time.time() < until and found < 3:
        if (code := browser.poll()) is not None:
            if not NIGHT: heard_before = len(heard)
            if code not in (0, -signal.SIGTERM) or 'trap' in said(): tell(f'the browser ended with {code}')
            end_others(); log('START'); starts += 1; tabs = 3; browser = begin(*r.sample(['box.html', 'boxes.html', 'long.html', 'film.html', 'frames.html', 'change.html'], 3 if os.environ.get('PAIR') else r.randint(1, 4))); rest(1.5)
        elif 'trap' in said(): tell('something of it trapped')
        if os.environ.get('PAIR') and browser.poll() is None:
            if not steps and seed % 2 or r.random() < .02: press('C+S+s'); aside = True; rest(.3)
            pair()
            if not answers(): tell('it opens no page any more'); browser.kill(); browser.wait(); continue
            tabs += 1; rest(r.choice([0, .1, .4]))
            # Never the last one: the browser ends with that.
            while tabs > r.randint(3, 9): key('C+w'); tabs -= 1; rest(.05)
            if len(heard) % 50 == 0: print(f'{len(heard)} came, {starts} starts, {time.time() - until + 60 * minutes:.0f} s', flush=True)
            if r.random() < .1: r.choice([scroll, any_key, zoom, pause])()
            continue
        for h in (ev('globalThis.hung.splice(0)') or [] if GNOME else []):
            # It asks five seconds after its question by its own clock, also if it stood still that long itself and has not read the answer yet: on ARM without a card it did so for 7.7 s.
            if h[:2] == 'it' and desk_stood(): log('the desktop itself stood still'); continue
            tell(f'THE WINDOW DID NOT ANSWER THE DESKTOP: {time.strftime("%H:%M:%S", time.gmtime())} {h}'); print('### the last pings (when, whom, seconds to the answer):', *[f'{a} {w} {d if d is None else round(d, 2)}' for a, w, d, _ in pings()[-12:]], '### the desktop itself stood for more than 0.6 s:', ev('globalThis.gaps.slice(-40)'), sep='\n### ', flush=True); browser.poll() is None and look(None)
        while lost:
            # With the profile as it was before the last start: nothing of a person in it.
            tell(f'WHAT SOMEBODY WROTE IS GONE over a night: {lost.pop()}'); (top / 'evening').exists() and shutil.copytree(top / 'evening', f'{os.environ.get("LOOKS", "/tmp")}/lost-{seed}-{len(steps)}', symlinks=True, dirs_exist_ok=True)
        while wrongs: tell(f'A SCRIPT GOT ANOTHER WORD: {wrongs.pop()}')
        for pid, how in ended():
            tell(f'A PAGE ENDED BY ITSELF: process {pid}, {how}')
            try: shoot(f'{os.environ.get("LOOKS", "/tmp")}/page-ended-{seed}-{len(steps)}.png')
            except Exception as e: print('no picture', e)
        if time.time() - asked > float(os.environ.get('ASK', 30)):
            asked = time.time()
            watch()
            if not answers(): tell('it opens no page any more'); browser.kill(); browser.wait()
            else: fewer()
        # The browser takes 500 tabs and no more (MAX_TABS in browser/browser.blood), and no page comes then. Each question here opens one, and one that sleeps has no process to be counted by.
        # With plugins there are more, which these open: 640 pages at two desks filled 16 GB.
        if len(heard) - heard_before >= (130 if GIVE else 250): log('ends with its many tabs'); told_to_end(); heard_before = len(heard); (kept / 'tabs').unlink(missing_ok=True); continue
        if GNOME or len(steps) % (4 if KWIN else 12) == 0: back_to_it()
        r.choices([d for d, _ in DEEDS.values()], [n for _, n in DEEDS.values()])[0]()
        rest(r.choice([0, 0, .02, .05, .15, .4]))
        if os.environ.get('SHOTS') and len(steps) % 10 == 0: shoot(f'{os.environ["SHOTS"]}/{seed}-{len(steps):04}.png')
    if browser.poll() is None and not answers(): tell('it opens no page at the end')
    if browser.poll() is None: told_to_end()
    if GNOME:
        all_ = pings(); late = sorted(p[2] for p in all_ if p[2] is not None); never = [f'{a} {w}' for a, w, d, t in all_ if d is None]
        print(f'### PINGS: {len(all_)}, answered after {late[len(late) // 2] * 1000:.0f} ms in the middle, 99 % {late[int(len(late) * .99)] * 1000:.0f}, at most {late[-1] * 1000:.0f}; {len(never)} never: {" | ".join(never[-6:])}; the desktop itself stood:' if late else '### PINGS: none in the log', ev('globalThis.gaps'), flush=True)
    if (GNOME or KWIN and SEES) and minutes >= 3 and not looks and not os.environ.get('PAIR'): found += 1; print('### BLIND: the eye never saw the square with the second.', ' | '.join(sorted(why)[:4]) or 'No picture failed.', '\n### The desktop said:', *[l[:300] for l in (top / 'desk.log').read_text(errors='replace').splitlines() if KWIN or re.search('(?i)screenshot|glycin|bwrap|png|pixbuf|JS ERROR', l)][:30], sep='\n### ', flush=True)
finally:
    # A build of fresh's (`fresh-patience`) says on stderr what the window waited for, and whether that came or its time RAN OUT, as the 5 s of 0.10.0 did.
    waits = [l for l in said().splitlines() if re.match('(RAN OUT|waited|BUSY) ', l)]
    if waits: print(f'### WAITS, seed {seed}: {len(waits)};', ' | '.join(f'{n} times {w}' for w, n in collections.Counter(re.sub(r'\d+', '#', l) for l in waits).most_common(14)), '; the longest:', ' | '.join(sorted(waits, key=lambda l: -int(re.search(r'\d+', l)[0]))[:6]), '; busy the longest:', ' | '.join(sorted([l for l in waits if l[0] == 'B'], key=lambda l: -int(re.search(r'\d+', l)[0]))[:8]), flush=True)
    if NIGHT: print(f'### NIGHTS, seed {seed}: {nights}; the window was there after {sorted(l for l, _ in mornings)[len(mornings) // 2] if mornings else 0} s in the middle and {max(mornings, default=0)} (addresses in the file) at most; {forms} forms begun, {same} looked at after a night and the same, {len(due)} nobody looked at', flush=True)
    if GIVE: print(f'### seed {seed}, plugins: {", ".join(p.name for p in WITH) or "none"} came with it, {added} questions for one more; what lies in the profile now:', *sorted(str(p.relative_to(kept)) for p in kept.rglob('*') if 'plugin' in str(p.relative_to(kept)))[:12], flush=True)
    print(f'### seed {seed}, scale {SCALES[seed % 4]} at first: {len(steps)} steps, {starts} starts, {killed} pages killed, {found} found, {len(heard)} times asked, {len(searches)} searches, {looks} looks at the time in a window, {still} stood still, {closed} windows closed as there were many{', links open in small ones' if (kept / 'links').exists() and 'small' in (kept / 'links').read_text() else ''}, how its processes ended: {how_ended or "nobody wrote that down"}', flush=True)
    if not GNOME:
        # Sway falls over by itself now and then: what it was told last, its last words, and its core for gdb (CORES=1).
        try: ended_as = desk.wait(3)
        except subprocess.TimeoutExpired: ended_as = None
        if ended_as is not None:
            print(f'### THE DESKTOP ENDED BY ITSELF with {ended_as}, LAST: {" | ".join(steps[-40:])}\n### its last words:\n' + (top / 'desk.log').read_text(errors='replace')[-1500:], flush=True)
            for f in run.glob('core*'): shutil.move(str(f), f'{os.environ.get("LOOKS", "/tmp")}/sway-core-{seed}')
    for p in [browser, desk]:
        try: p.terminate(); p.wait(8)
        except subprocess.TimeoutExpired: p.kill()
    if GNOME and ring:
        try: ring.wait(10)
        except subprocess.TimeoutExpired: ring.terminate(); ring.wait()
        print((top / 'desk.log').read_text(errors='replace').splitlines()[-1], flush=True)
    shutil.rmtree(top, ignore_errors=True)
sys.exit(1 if found else 0)
