# hold.py HEMO: whether two browsers ever have the same profile, and whether an address is ever lost: many starts at once, one browser that hangs, one that ends, one that crashed. Windows and Linux. By fresh.
import http.server, os, re, signal, subprocess, sys, threading, time
WIN = os.name == 'nt'; came = {}
class H(http.server.BaseHTTPRequestHandler):
    def do_GET(s):
        m = re.match(r'/n(\d+)$', s.path)
        if m: came.setdefault(int(m[1]), time.time())
        b = b'<title>one</title>here'; s.send_response(200); s.send_header('content-type', 'text/html'); s.send_header('content-length', str(len(b))); s.end_headers(); s.wfile.write(b)
    def log_message(s, *a): pass
srv = http.server.ThreadingHTTPServer(('127.0.0.1', 0), H); threading.Thread(target=srv.serve_forever, daemon=True).start(); port = srv.server_port
hemo = os.path.abspath(sys.argv[1]) if WIN or '/' in sys.argv[1] else sys.argv[1]; n = 0; bad = 0
def start(*more):
    global n; n += 1; p = subprocess.Popen([hemo, *more, f'http://127.0.0.1:{port}/n{n}'], stdout=subprocess.PIPE, stderr=subprocess.STDOUT); p.n = n; p.t = time.time(); return p
def say(what, ok, more=''):
    global bad; bad += not ok; print(('ok   ' if ok else 'BAD  ') + what + (' ' + more if more else ''), flush=True)
def stays(all, secs):
    end = time.time() + secs
    while time.time() < end and sum(p.poll() is None for p in all) > 1: time.sleep(0.05)
    return [p for p in all if p.poll() is None]
def arrive(all, secs=20):
    end = time.time() + secs
    while time.time() < end and any(p.n not in came for p in all): time.sleep(0.05)
    return [p.n for p in all if p.n not in came]
def end(p):
    if WIN: subprocess.run(['taskkill', '/PID', str(p.pid)], capture_output=True)
    else: p.send_signal(signal.SIGTERM)
def kill_all():
    if WIN: subprocess.run(['taskkill', '/F', '/IM', 'hemo.exe'], capture_output=True)
    else: subprocess.run(['pkill', '-KILL', '-x', '-u', str(os.getuid()), 'hemo'])
    time.sleep(1.5)
def hang(p, on):
    if WIN:
        import ctypes
        k, nt = ctypes.WinDLL('kernel32'), ctypes.WinDLL('ntdll'); k.OpenProcess.restype = ctypes.c_void_p; h = ctypes.c_void_p(k.OpenProcess(0x1FFFFF, 0, p.pid)); (nt.NtSuspendProcess if on else nt.NtResumeProcess)(h); k.CloseHandle(h)
    else: p.send_signal(signal.SIGSTOP if on else signal.SIGCONT)
kill_all()
for turn in range(4):
    all = [start() for _ in range(6)]; left = stays(all, 25); lost = arrive(all); say(f'six starts at once, nobody there ({turn + 1})', len(left) == 1 and not lost, f'browsers {len(left)}, lost {lost}, others took {max((0, *[round(came.get(p.n, p.t) - p.t, 1) for p in all]))} s at most'); kill_all()
one = start(); time.sleep(4); say('one starts alone', one.poll() is None and one.n in came)
all = [start() for _ in range(8)]; [p.wait(30) for p in all]; lost = arrive(all); say('eight more at once', not lost and one.poll() is None, f'lost {lost}, codes {[p.returncode for p in all]}')
hang(one, True); p = start(); t = time.time()
try: p.wait(40); said = p.stdout.read().decode(errors='replace').strip()
except subprocess.TimeoutExpired: said = 'STAYS'
say('the browser hangs', said != 'STAYS', f'after {time.time() - t:.1f} s: exit {p.returncode}, says {said!r}'); hang(one, False); late = arrive([p], 8); print(f'     once it goes on, the address {"came" if not late else "never came"}', flush=True)
for wait in (0, 0.02, 0.05, 0.1, 0.2, 0.4):
    end(one); time.sleep(wait); p = start(); lost = arrive([p], 20); time.sleep(0.5); say(f'a start {wait} s after the browser was told to end', not lost and (p.poll() is None or one.poll() is None), f'lost {lost}, old one {"runs" if one.poll() is None else "ended"}, new one {"runs" if p.poll() is None else "ended"}')
    if p.poll() is None and one.poll() is not None: one = p
    elif one.poll() is not None: one = start(); time.sleep(4)
kill_all(); p = start(); lost = arrive([p], 15); say('a start after a crash', not lost and p.poll() is None, f'took {came.get(p.n, 0) - p.t:.1f} s'); q = start('--session', 'other'); lost = arrive([q], 15); time.sleep(1); say('a window with a name of its own beside it', not lost and q.poll() is None and p.poll() is None, f'lost {lost}'); kill_all()
print('all as it should be' if not bad else f'{bad} BAD', flush=True)
