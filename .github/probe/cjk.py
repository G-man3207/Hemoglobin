# cjk.py: the pages in Chinese, Japanese and Korean beside this file, in the builds old.exe and new.exe through `hemo driver`: pictures at four scales, pixel by pixel beside each other,
# when the first text was there (five new browsers each), and what the browser takes with such a page. They are mac5's pages of December 28.
import base64, functools, http.server, json, os, statistics, subprocess, sys, threading, time, urllib.request
import numpy, PIL.Image
HERE = os.path.dirname(os.path.abspath(__file__)); PAGES = sorted(x for x in os.listdir(HERE) if x.endswith('.html'))
class Quiet(http.server.SimpleHTTPRequestHandler):
    def log_message(s, *a): pass
threading.Thread(target=http.server.ThreadingHTTPServer(('127.0.0.1', 8123), functools.partial(Quiet, directory=HERE)).serve_forever, daemon=True).start()
def call(port, method, path, body=None):
    r = urllib.request.Request(f'http://127.0.0.1:{port}{path}', None if body is None else json.dumps(body).encode(), {'Content-Type': 'application/json'}, method=method)
    return json.load(urllib.request.urlopen(r, timeout=60))['value']
def session(port, scale=1):
    return '/session/' + call(port, 'POST', '/session', {'capabilities': {'alwaysMatch': {'browserName': 'hemo', 'hemo:options': {'width': 1000, 'height': 1300, 'scale': scale}}}})['sessionId']
def taken():
    out = subprocess.run(['powershell', '-NoProfile', '-Command', "Get-Process old, new -ErrorAction SilentlyContinue | ForEach-Object { \"$($_.PrivateMemorySize64) $($_.WorkingSet64)\" }"], capture_output=True, text=True).stdout.split('\n')
    rows = [list(map(int, x.split())) for x in out if x.strip()]; return f'{len(rows)} processes, private {sum(r[0] for r in rows) / 1e6:.0f} MB, working {sum(r[1] for r in rows) / 1e6:.0f} MB'
for k, build in enumerate(('old', 'new')):
    port = 4450 + k; home = os.path.abspath('home-' + build); os.makedirs(home, exist_ok=True)
    # Of one version each would take the list of fonts that the other one wrote.
    p = subprocess.Popen([build + '.exe', 'driver', str(port)], stdout=subprocess.DEVNULL, env=dict(os.environ, LOCALAPPDATA=home, APPDATA=home, USERPROFILE=home)); time.sleep(2)
    for page in ('zh-CN.html', 'ja.html', 'ko.html', 'en.html'):
        first, last = [], []
        for i in range(5):
            s = session(port); call(port, 'POST', s + '/url', {'url': f'http://127.0.0.1:8123/{page}'}); time.sleep(0.6)
            got = call(port, 'POST', s + '/execute/sync', {'script': "return performance.getEntriesByType('paint').map(x => [x.name, x.startTime])", 'args': []}); first.append(dict(got).get('first-contentful-paint', -1))
            if i == 4: time.sleep(2); last = taken()
            call(port, 'DELETE', s)
        print(f'{build} {page}: the first text after {statistics.median(first):.0f} ms ({", ".join(f"{x:.0f}" for x in first)}); {last}', flush=True)
    for scale in (1, 1.25, 1.5, 2):
        s = session(port, scale)
        for page in PAGES:
            call(port, 'POST', s + '/url', {'url': f'http://127.0.0.1:8123/{page}'}); time.sleep(1.3)
            open(f'out/{page[:-5]}-{scale}-{build}.png', 'wb').write(base64.b64decode(call(port, 'GET', s + '/screenshot')))
        call(port, 'DELETE', s)
    p.kill(); subprocess.run(['taskkill', '/F', '/IM', build + '.exe'], capture_output=True)
for page in PAGES:
    said = []
    for scale in (1, 1.25, 1.5, 2):
        a, b = (numpy.asarray(PIL.Image.open(f'out/{page[:-5]}-{scale}-{x}.png').convert('RGB')).astype(int) for x in ('old', 'new'))
        if a.shape != b.shape: said.append(f'{scale}: {a.shape} and {b.shape}'); continue
        d = abs(a - b).max(axis=2); n = int((d > 0).sum()); ink = int((a.min(axis=2) < 128).sum())
        said.append(f'{scale}: {"the same" if n == 0 else f"{n} pixels differ, by {d.max()} at most, first at {tuple(int(v[0]) for v in numpy.nonzero(d))}"} ({ink} dark)')
        if n: PIL.Image.fromarray((255 - numpy.minimum(d * 8, 255)).astype('uint8')).save(f'out/{page[:-5]}-{scale}-apart.png')
    print(f'{page}: {"; ".join(said)}', flush=True)
