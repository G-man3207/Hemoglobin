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
def ours(): return subprocess.run(['powershell', '-NoProfile', '-c', "Get-CimInstance Win32_Process -Filter \"name='hemo.exe'\" | ForEach-Object { \"$($_.ProcessId) of $($_.ParentProcessId): $($_.CommandLine)\" }"], capture_output=True, text=True).stdout.strip()
hemo = os.path.abspath('hemo.exe'); browser = subprocess.Popen([hemo, 'about:blank']); time.sleep(8); n = 0; end = time.time() + 660
for name, burners, count in (('at rest', 0, 120), ('busy, one for each core', os.cpu_count(), 60), ('busy, two for each core', 2 * os.cpu_count(), 40)):
    all = [subprocess.Popen([sys.executable, '-c', 'while True: pass']) for _ in range(burners)]; time.sleep(2); first = n; took = []; stay = []
    for _ in range(count):
        if time.time() > end or len(stay) > 2: break
        n += 1; t = time.time(); p = subprocess.Popen([hemo, f'http://127.0.0.1:8766/n{n}'])
        try: p.wait(20); took.append(time.time() - t)
        except subprocess.TimeoutExpired: stay.append(n); print(f'  start {n} ({p.pid}) still runs after 20 s, its page {"came" if n in came else "did not come"}, the first browser {browser.pid} {"runs" if browser.poll() is None else f"ended with {browser.returncode}"}\n' + ours(), flush=True)
    time.sleep(12 if burners else 6); lost = [i for i in range(first + 1, n + 1) if i not in came]
    for p in all: p.kill()
    time.sleep(4); late = [i for i in lost if i in came]; print(f'{name}: {len(lost) - len(late)} of {n - first} lost {[i for i in lost if i not in came]}, {len(late)} late, {len(stay)} stay; a start took {sorted(took)[len(took) // 2] * 1000 if took else 0:.0f} ms, at most {max(took) * 1000 if took else 0:.0f}; the first browser {"runs" if browser.poll() is None else f"ended with {browser.returncode}"}', flush=True)
