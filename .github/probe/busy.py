# How many addresses that further starts of ours bring reach the browser that runs, with the processors at rest and busy, and which starts stay. By fresh.
import http.server, os, re, subprocess, sys, threading, time
came = set()
class H(http.server.BaseHTTPRequestHandler):
    def do_GET(s):
        m = re.match(r'/n(\d+)$', s.path)
        if m: came.add(int(m[1]))
        b = b'<title>one</title><script>setTimeout(() => window.close(), 50)</script>'; s.send_response(200); s.send_header('content-type', 'text/html'); s.send_header('content-length', str(len(b))); s.end_headers(); s.wfile.write(b)
    def log_message(s, *a): pass
threading.Thread(target=http.server.ThreadingHTTPServer(('127.0.0.1', 8766), H).serve_forever, daemon=True).start()
import ctypes
class E(ctypes.Structure): _fields_ = [('size', ctypes.c_uint32), ('use', ctypes.c_uint32), ('pid', ctypes.c_uint32), ('heap', ctypes.c_void_p), ('mod', ctypes.c_uint32), ('threads', ctypes.c_uint32), ('up', ctypes.c_uint32), ('pri', ctypes.c_int32), ('flags', ctypes.c_uint32), ('name', ctypes.c_wchar * 260)]
def ours():
    k = ctypes.WinDLL('kernel32'); k.CreateToolhelp32Snapshot.restype = ctypes.c_void_p; h = ctypes.c_void_p(k.CreateToolhelp32Snapshot(2, 0)); e = E(); e.size = ctypes.sizeof(E); all = {}
    ok = k.Process32FirstW(h, ctypes.byref(e))
    while ok:
        if e.name.lower() == 'hemo.exe': all[e.pid] = (e.up, e.threads)
        ok = k.Process32NextW(h, ctypes.byref(e))
    k.CloseHandle(h); kids = {}
    for p, (up, _) in all.items(): kids[up] = kids.get(up, 0) + 1
    return '   first ones: ' + ', '.join(f'{p} with {kids.get(p, 0)} processes and {t} threads' for p, (up, t) in all.items() if up not in all)
hemo = os.path.abspath('hemo.exe'); state = ['start']; t0 = time.time()
def beat():
    while True: time.sleep(5); print(f'   [{time.time() - t0:.0f} s] {state[0]}, came {len(came)}', flush=True)
threading.Thread(target=beat, daemon=True).start()
browser = subprocess.Popen([hemo, 'about:blank']); time.sleep(8); n = 0
for name, burners, count in (('at rest', 0, 40), ('all cores but one busy', os.cpu_count() - 1, 40), ('all cores busy', os.cpu_count(), 40)):
    state[0] = name + ': burners'; all = [subprocess.Popen([sys.executable, '-c', 'import time\nt = time.time() + 200\nwhile time.time() < t: pass']) for _ in range(burners)]; time.sleep(2); first = n; took = []; stay = []; end = time.time() + 180
    for _ in range(count):
        if time.time() > end or len(stay) > 2: break
        n += 1; state[0] = f'{name}: starting {n}'; t = time.time(); p = subprocess.Popen([hemo, f'http://127.0.0.1:8766/n{n}']); state[0] = f'{name}: waiting for {n}'
        try: p.wait(20); took.append(time.time() - t)
        except subprocess.TimeoutExpired:
            stay.append(n); print(f'  start {n} ({p.pid}) still runs after 20 s, its page {"came" if n in came else "did not come"}, the first browser {browser.pid} {"runs" if browser.poll() is None else f"ended with {browser.returncode}"}', flush=True); print(ours(), flush=True)
    state[0] = name + ': waiting for pages'; time.sleep(8); lost = [i for i in range(first + 1, n + 1) if i not in came]
    for p in all: p.kill()
    time.sleep(4); late = [i for i in lost if i in came]; print(f'{name}: {len(lost) - len(late)} of {n - first} lost {[i for i in lost if i not in came]}, {len(late)} late, {len(stay)} stay; a start took {sorted(took)[len(took) // 2] * 1000 if took else 0:.0f} ms, at most {max(took) * 1000 if took else 0:.0f}; the first browser {"runs" if browser.poll() is None else f"ended with {browser.returncode}"}', flush=True)
