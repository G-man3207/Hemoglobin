# asks.py HEMO SEED SECONDS [KILLS]: another program asks the running browser for a page (hemo URL), again and again, while somebody uses its window and page processes end, the spare one among them; a server
# notes which pages never come (up27 saw that at GNOME, 30 December: board #12576). At the first that isn't there after 15 s: who lives, what each thread waits for (cdb), the connections, a picture; then a second one,
# an address typed by hand, and whether the first comes then. After js' asks.py for Linux.
import ctypes as c, http.server, os, random, subprocess as sp, sys, tempfile, threading, time
sys.stdout.reconfigure(encoding='utf-8'); sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); import hands as g
HEMO, SEED, SECONDS, KILLS = sys.argv[1], int(sys.argv[2]), float(sys.argv[3]), float(sys.argv[4]) if len(sys.argv) > 4 else 0.2
r = random.Random(SEED); heard, t0, deeds, nap = {}, time.time(), [], time.sleep; os.makedirs('out', exist_ok=True)
class Site(http.server.BaseHTTPRequestHandler):
    protocol_version = 'HTTP/1.1'
    def log_message(self, *a): pass
    def do_GET(self):
        heard.setdefault(self.path, time.time()); nap(r.choice([0, 0, 0, .05, .3]))
        b = f'<title>{self.path}</title><p>{self.path}<img src="/i{self.path[1:]}"><script src="/j{self.path[1:]}"></script><div style="height:4000px">'.encode()
        try:
            self.send_response(200); self.send_header('Content-Type', 'text/html'); self.send_header('Content-Length', str(len(b)))
            if r.random() < .3: self.send_header('Connection', 'close'); self.close_connection = True
            self.end_headers(); self.wfile.write(b)
        except OSError: pass
class Server(http.server.ThreadingHTTPServer): daemon_threads = True; request_queue_size = 128; handle_error = lambda self, *a: None
s = Server(('127.0.0.1', 0), Site); PORT = s.server_address[1]; AT = f'http://127.0.0.1:{PORT}'; threading.Thread(target=s.serve_forever, daemon=True).start()
def came(path, seconds):
    end = time.time() + seconds
    while time.time() < end:
        if path in heard: return True
        nap(.01)
    return False
def tell(x): print(f'{time.time() - t0:.0f} s: {x}', flush=True)
def born(p):
    h = g.k32.OpenProcess(0x1000, False, p); t = (c.c_uint64 * 4)()
    if h: g.k32.GetProcessTimes(h, c.byref(t, 0), c.byref(t, 8), c.byref(t, 16), c.byref(t, 24)); g.k32.CloseHandle(h)
    return t[0]
def shell(what): return sp.run(['powershell', '-NoProfile', '-Command', what], capture_output=True, text=True, errors='replace').stdout.strip()
CDB = [p for p in (rf'C:\Program Files (x86)\Windows Kits\10\Debuggers\{k}\cdb.exe' for k in ('x64', 'arm64')) if os.path.exists(p)]
def evidence(b, name):
    print(shell(f"Get-CimInstance Win32_Process -Filter \"Name='hemo.exe'\" | ForEach-Object {{ \"  $($_.ProcessId) of $($_.ParentProcessId), $($_.ThreadCount) threads, $([math]::Round(($_.KernelModeTime + $_.UserModeTime) / 10000)) ms, since $($_.CreationDate.ToString('HH:mm:ss.fff')): $(($_.CommandLine -split '--')[-1])\" }}"), flush=True)
    print('  connections to the server:\n' + '\n'.join('  ' + l.strip() for l in sp.run(['netstat', '-ano', '-p', 'tcp'], capture_output=True, text=True).stdout.splitlines() if f':{PORT} ' in l)[:2500], flush=True)
    w = g.ours()
    if w: f = g.frame(w); print('  the window:', f, g.title(), '| in front:', g.who(), flush=True); W, H = g.SCREEN(); g.picture(0, 0, W, H, f'out/{name}.png')
    if CDB: open(f'out/{name}-stacks.txt', 'w').write(sp.run([CDB[0], '-pv', '-p', str(b.pid), '-c', '~*k 40; q'], capture_output=True, text=True, errors='replace', timeout=60).stdout); print('  stacks are in the files', flush=True)
def deed(b):
    """What somebody does between two asks. Answers what it was."""
    global tabs
    if r.random() < KILLS:
        all = sorted(g.pages(b.pid), key=born)
        if not all: return 'nobody to kill'
        k = r.random()
        if k < .5: g.kill(all[-1]); return f'kills the newest of {len(all)}'
        if k < .9: i = r.randrange(len(all)); g.kill(all[i]); return f'kills number {i + 1} of {len(all)}'
        [g.kill(p) for p in all]; return f'kills all {len(all)}'
    k = r.choice(['C-w'] * 7 + ['', '', '', 'C-t', 'f5', 'f5', 'A-left', 'C-tab', 'esc', 'pgdn', 'wheel', 'small', 'C-n'])
    if k == 'C-w':
        if tabs < 3: return ''
        tabs -= 1
    if k in ('C-t', 'C-n'): tabs += 1
    if k == 'small': g.js('w.minimize()', b.pid); nap(r.choice((0, .1, .4))); g.js('w.unminimize(); w.activate(global.get_current_time())', b.pid)
    elif k == 'wheel': w = g.ours(); f = g.frame(w) if w else [0, 0, 900, 700]; g.ev(f'desk.to({f[0] + 400},{f[1] + 400})'); [g.ev('desk.click(1)') for _ in range(5)]
    elif k: g.key(k)
    return k
print(f'seed {SEED}, a deed of {KILLS * 100:.0f} in 100 kills; cdb: {CDB[:1]}; {os.cpu_count()} processors', flush=True); n = lost = home = 0; late = []; killed = 0
while time.time() - t0 < SECONDS:
    home += 1; tabs = 1; env = {**os.environ, 'LOCALAPPDATA': tempfile.mkdtemp(prefix='asks-')}; said = open(f'out/said-{home}.txt', 'ab')
    b = sp.Popen([HEMO, f'{AT}/s{home}'], env=env, stdout=said, stderr=said)
    if not came(f'/s{home}', 40): tell(f'browser {home} never asked for its first page'); evidence(b, f'first-{home}'); b.kill(); b.wait(); continue
    nap(1)
    for _ in range(120):
        if time.time() - t0 > SECONDS: break
        for _ in range(r.choice((0, 1, 1, 2, 3))):
            d = deed(b); killed += d.startswith('kills'); deeds.append(d); nap(r.choice((0, 0, .02, .1, .4, 1)))
        if b.poll() is not None: break
        n += 1; path = f'/a{n}'; t = time.time(); deeds.append(path); a = sp.Popen([HEMO, AT + path], env=env, stdout=sp.PIPE, stderr=sp.STDOUT)
        if came(path, 15): late.append(heard[path] - t); tabs += 1; nap(r.choice((0, 0, .02, .1, .4, 1.2)))
        elif b.poll() is not None: break
        else:
            lost += 1; tell(f'LOST: ask {n} (browser {home}, pid {b.pid}) did not come in 15 s; the asker ended with {a.poll()}; before it: {" > ".join(x for x in deeds[-14:] if x)}'); evidence(b, f'lost-{n}')
            sp.run([HEMO, f'{AT}/b{n}'], env=env, capture_output=True, timeout=30); two = came(f'/b{n}', 15); one = came(path, 3); g.key('C-l'); [g.key('S-;' if k == ':' else '/' if k == '/' else k) for k in f'127.0.0.1:{PORT}/c{n}']; g.key('enter'); three = came(f'/c{n}', 10)
            tell(f'a second ask came: {two}, the first one then: {one}, one typed by hand: {three}, and the first at the end: {came(path, 1)}'); evidence(b, f'lost-{n}-then')
            if not two: break
        try: a.wait(20)
        except sp.TimeoutExpired: tell(f'the asker of {path} did not end in 20 s'); a.kill()
    if b.poll() is not None: tell(f'browser {home} ended with {b.returncode} after {" > ".join(x for x in deeds[-6:] if x)}')
    sp.run(['taskkill', '/T', '/F', '/PID', str(b.pid)], capture_output=True); b.wait(); said.close(); w = open(f'out/said-{home}.txt', errors='replace').read().strip()
    if w: tell(f'browser {home} said: {w[-700:]}')
late.sort(); print(f'OVER: {n} asks, {lost} lost, {killed} deeds killed something, {home} browsers; until the server heard of it: half of them {late[len(late) // 2] * 1000:.0f} ms, nine of ten {late[len(late) * 9 // 10] * 1000:.0f} ms, the longest {late[-1] * 1000:.0f} ms' if late else 'OVER, none came', flush=True)
