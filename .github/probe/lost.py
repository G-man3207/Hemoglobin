# How many addresses that further starts of ours bring reach the browser that runs, with the processors at rest and busy. By fresh.
import http.server, os, re, subprocess, sys, threading, time
came = set()
class H(http.server.BaseHTTPRequestHandler):
    def do_GET(s):
        m = re.match(r'/n(\d+)$', s.path)
        if m: came.add(int(m[1]))
        b = b'<title>one</title><script>setTimeout(() => window.close(), 50)</script>'; s.send_response(200); s.send_header('content-type', 'text/html'); s.send_header('content-length', str(len(b))); s.end_headers(); s.wfile.write(b)
    def log_message(s, *a): pass
threading.Thread(target=http.server.ThreadingHTTPServer(('127.0.0.1', 8766), H).serve_forever, daemon=True).start()
hemo = os.path.abspath('hemo.exe'); subprocess.Popen([hemo, 'about:blank']); time.sleep(6); n = 0
for name, burners in (('at rest', 0), ('busy, one for each core', os.cpu_count()), ('busy, four for each core', 4 * os.cpu_count())):
    all = [subprocess.Popen([sys.executable, '-c', 'while True: pass']) for _ in range(burners)]; time.sleep(2); first = n; took = []
    for _ in range(80):
        n += 1; t = time.time(); subprocess.run([hemo, f'http://127.0.0.1:8766/n{n}']); took.append(time.time() - t)
    time.sleep(12 if burners else 6); lost = [i for i in range(first + 1, n + 1) if i not in came]
    for p in all: p.kill()
    time.sleep(4); late = [i for i in lost if i in came]; print(f'{name}: {len(lost) - len(late)} of {n - first} lost, {len(late)} late; a start took {sorted(took)[len(took) // 2] * 1000:.0f} ms, at most {max(took) * 1000:.0f}', flush=True)
