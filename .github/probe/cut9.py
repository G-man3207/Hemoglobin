import collections, fcntl, hashlib, http.server, os, socketserver, subprocess, sys, threading, time
APP, HOME, IMAGE, U = sys.argv[1], '/Volumes/Cut/home', '/tmp/cut.dmg', 'http://127.0.0.1:8765'
LARGE = bytes(range(256)) * 4096  # 1 MB, a hundred times
seen, last, cuts, lock, ended = collections.defaultdict(list), {}, [], threading.Lock(), False


class Here(http.server.ThreadingHTTPServer):
    daemon_threads = True
    def server_bind(self): socketserver.TCPServer.server_bind(self); self.server_name, self.server_port = '127.0.0.1', 8771
class Fast(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        self.send_response(200); self.send_header('content-type', 'application/octet-stream'); self.send_header('content-length', str(100 * len(LARGE))); self.end_headers()
        try:
            for _ in range(100): self.wfile.write(LARGE)
        except OSError: pass
    def log_message(self, *a): pass


def run(*a, **k): return subprocess.run(a, capture_output=True, text=True, **k).stdout.strip()
def hands(*a): return run('osascript', '-l', 'JavaScript', '.github/mac-hands.js', *map(str, a))
def go(url): hands('key', 37, 'cmd', 'wait', 300, 'type', url, 'key', 36, 'wait', 1800)
def sha(data): return hashlib.sha256(data).hexdigest()
def look():
    with lock:
        for d, _, fs in os.walk(HOME):
            if '/running' in d: continue
            for f in fs:
                p = os.path.join(d, f)
                try:
                    s = os.stat(p); key = (s.st_ino, s.st_size, s.st_mtime_ns)
                    if last.get(p) == key or f.endswith('.part') or 'blood-tmp' in f: continue
                    data = open(p, 'rb').read(); last[p] = key; seen[p[len(HOME) + 1:]].append((time.time(), sha(data), len(data)))
                except OSError: pass
def watch():
    while not ended: look(); time.sleep(0.05)
def control(name, whole=False):
    f = open(f'{HOME}/control-{name}', 'wb'); f.write(str(time.time()).encode() * 2000); f.flush()
    if whole: fcntl.fcntl(f, 51)
    f.close()
def cut(name):
    control('plain'); look(); t = time.time(); file = f'/tmp/cut-{len(cuts)}.dmg'; subprocess.run(['cp', '-c', IMAGE, file], check=True)
    cuts.append((name, t, file, {p: v[-1] for p, v in seen.items() if os.path.exists(f'{HOME}/{p}')}))
def after(name, waits):
    t = time.time()
    for w in waits: time.sleep(max(0, t + w - time.time())); cut(f'{name}, {w} s after it')


threading.Thread(target=Here(('127.0.0.1', 8771), Fast).serve_forever, daemon=True).start()
os.makedirs(HOME + '/Downloads'); os.makedirs(HOME + '/Library'); os.symlink(os.path.expanduser('~/Library/Keychains'), HOME + '/Library/Keychains'); threading.Thread(target=watch, daemon=True).start()
def seen_now(name): time.sleep(0.3); run('screencapture', '-x', f'out/{name}.png'); return run('osascript', '-e', f'tell application "System Events" to get name of window 1 of {us}')
us = '(first process whose name is "hemo" and background only is false)'
open('site/large.html', 'w').write('<!doctype html><title>Large</title><a href=http://127.0.0.1:8771/large.bin style="position: absolute; left: 40px; top: 60px; width: 200px; height: 40px; background: #cde">large</a>')
WAITS = [0.1, 1, 3, 8, 20, 40]
run('open', '--env', 'HOME=' + HOME, '-a', APP, U + '/second.html'); time.sleep(8)
run('osascript', '-e', f'tell application "System Events" to set position of window 1 of {us} to {{5, 30}}'); run('osascript', '-e', f'tell application "System Events" to set size of window 1 of {us} to {{900, 620}}')
after('the first start', [0.1]); go(U + '/index.html'); hands('key', 2, 'cmd', 'wait', 1000, 'key', 36); after('a bookmark', WAITS)
go(U + '/login.html'); hands('click', 105, 186, 'wait', 300, 'type', 'ada', 'key', 48, 'type', 'secret99', 'key', 36, 'wait', 2500); print('  the password:', run('/tmp/things', 'press', 'AXButton', 'Save').split('\n')[-1]); after('a saved password', WAITS)
go(U + '/large.html'); hands('click', 100, 190); print('  after the click:', seen_now('large')); large = HOME + '/Downloads/large.bin'
whole = lambda: os.path.exists(large) and os.path.getsize(large) == 100 * len(LARGE)
for _ in range(3000):
    if whole(): break
    time.sleep(0.01)
print('  the download is there:', whole()); after('a download of 100 MB has its name', WAITS)
go(U + '/second.html?the-last'); hands('key', 12, 'cmd'); t = time.time()
while subprocess.run(['pgrep', '-x', 'hemo'], capture_output=True).returncode == 0 and time.time() - t < 15: time.sleep(0.02)
after('Command+Q, and all of us gone', WAITS); control('full', True); cut('a file that was synced')

print('  files of ours:', ', '.join(sorted(p for p in seen if 'control' not in p and '/Caches/' not in p))[:900])
ended = True; time.sleep(0.5); subprocess.run(['pkill', '-x', 'hemo']); time.sleep(1); print('  the disk goes:', subprocess.run(['hdiutil', 'detach', '-quiet', '-force', '/Volumes/Cut']).returncode); sums = collections.Counter()
for name, t, file, live in cuts:
    os.makedirs('/tmp/after', exist_ok=True); bad = subprocess.run(['hdiutil', 'attach', '-nobrowse', '-mountpoint', '/tmp/after', file], capture_output=True, text=True)
    if bad.returncode: print(f'  {name}: THE COPY CAN\'T BE MOUNTED: {bad.stderr.strip()[:200]}'); continue
    root = '/tmp/after/home/'; rows, broken = collections.defaultdict(list), []
    for p, (when, want, size) in sorted(live.items()):
        try: data = open(root + p, 'rb').read()
        except OSError: data = None
        old = {v[1]: v[0] for v in seen[p] if v[0] <= t}
        what = 'missing' if data is None else 'newest' if sha(data) == want else 'older' if sha(data) in old else 'BROKEN'
        n = p.split('/')[-1] if p.startswith('control') else p.replace('Library/Application Support/hemo/default/', '').replace('Library/Application Support/hemo/', '../')
        kind = 'cache' if '/Caches/' in p else 'ours'
        zeros = 0 if data is None else len(data) - len(data.rstrip(b'\0'))
        rows[kind, what].append(n + {'missing': f' (it was {t - when:.1f} s old)', 'BROKEN': f' ({0 if data is None else len(data)} of {size} bytes, {zeros} zeros at its end, {t - when:.1f} s old)', 'older': f' (newest is {t - when:.1f} s old)', 'newest': ''}[what])
        if kind == 'ours' and 'control' not in p: sums[what] += 1
        if kind == 'cache' and what == 'BROKEN': broken.append(rows[kind, what][-1].replace('Library/Caches/hemo/', ''))
    k = cuts.index((name, t, file, live))
    if broken or k < 4 or k % 6 == 0:
        run('open', '--env', 'HOME=/tmp/after/home', '-a', APP, U + '/second.html?again'); time.sleep(6); title = run('osascript', '-e', f'tell application "System Events" to get name of window 1 of {us}')
        stars = open(root + 'Library/Application Support/hemo/default/bookmarks', errors='replace').read().count('Tasks') if os.path.exists(root + 'Library/Application Support/hemo/default/bookmarks') else 0
        subprocess.run(['pkill', '-x', 'hemo']); time.sleep(1); print(f"    started from this copy: {title.replace(' — Hemoglobin', '')[:60]}, bookmarks: {stars}{', broken caches: ' + ', '.join(broken) if broken else ''}")
    subprocess.run(['hdiutil', 'detach', '-quiet', '-force', '/tmp/after'])
    print(f'  {name}: ' + '; '.join(f"{what} {len(v)}" + ('' if what == 'newest' else ': ' + ', '.join(v)[:700]) for (kind, what), v in sorted(rows.items()) if kind == 'ours') + ' | caches: ' + ', '.join(f'{what} {len(v)}' for (kind, what), v in sorted(rows.items()) if kind == 'cache'))
print('  all cuts together:', dict(sums))
