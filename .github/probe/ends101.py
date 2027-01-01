# ends101.py OUT SECONDS NAME=EXE...: the two pages that end 0.7.5 for certain, in a real window, by each build in turn: vertical's belt135.html (the mouse over its list, the wheel down and up again) and fresh's sheetgo.html
# (its heading picked in F12, while a stylesheet comes and goes). Does the process of the page live? Pictures of both.
import hands as g, collections, ctypes as c, functools, http.server, os, subprocess as sp, sys, tempfile, threading, time
OUT, SECONDS, builds = sys.argv[1], float(sys.argv[2]), [a.split('=', 1) for a in sys.argv[3:]]; HERE = os.path.dirname(os.path.abspath(__file__)); nap = time.sleep; k = g.k32; k.GetExitCodeProcess.argtypes = [c.c_void_p, c.c_void_p]
class Quiet(http.server.SimpleHTTPRequestHandler):
    def log_message(self, *a): pass
web = http.server.ThreadingHTTPServer(('127.0.0.1', 0), functools.partial(Quiet, directory=HERE)); threading.Thread(target=web.serve_forever, daemon=True).start(); at = f'http://127.0.0.1:{web.server_port}'
def shot(name): w = g.ours(); r = g.frame(w) if w else (0, 0, *g.SCREEN()); g.picture(*r, f'{OUT}/{name}.png')
def tap(x, y): g.u.SetCursorPos(x, y); nap(0.1); g.u.mouse_event(2, 0, 0, 0, 0); nap(0.03); g.u.mouse_event(4, 0, 0, 0, 0)
for name, exe in builds:
    for kind, page in (('belt', 'belt135.html'), ('sheets', 'sheetgo.html')):
        b = sp.Popen([exe, f'{at}/{page}'], env={**os.environ, 'LOCALAPPDATA': tempfile.mkdtemp(prefix='ends-')}, stdout=sp.DEVNULL, stderr=sp.DEVNULL); held, ends = {}, []
        def watch():
            while b.poll() is None:
                for p in g.pages(b.pid):
                    if p not in held: h = k.OpenProcess(0x1000, False, p); held[p] = h
                for p, h in list(held.items()):
                    code = c.c_ulong(); h and k.GetExitCodeProcess(h, c.byref(code)); v = c.c_int32(code.value).value
                    if h and v != 259: ends.append((v, time.time())); k.CloseHandle(h); held[p] = None
                nap(0.02)
        for _ in range(60):
            nap(0.25)
            if g.ours(): break
        threading.Thread(target=watch, daemon=True).start(); nap(2); w = g.ours(); g.js('w.move_resize_frame(true, 60, 40, 1200, 900)'); g.bring(w); nap(1.5); r = g.frame(w); t0 = time.time(); titles = []
        if kind == 'belt': g.u.SetCursorPos(r[0] + 300, r[1] + 330); g.u.mouse_event(1, 0, 1, 0, 0)
        # The tools are below the page in a window of this size, and that is the line of the heading.
        else: g.key('58'); nap(2.5); shot(f'{name}-{kind}-open'); tap(r[0] + 200, r[1] + 705); nap(1)
        shot(f'{name}-{kind}-1'); t0 = time.time()
        while time.time() - t0 < SECONDS and not [e for e in ends if e[0] not in (0, 1, -1, 9)]:
            if kind == 'belt':
                for way in (-360, 360): g.u.mouse_event(0x800, 0, 0, way, 0); nap(0.2)
            else: nap(0.4)
            t = g.title(); t in titles[-1:] or titles.append(t)
        nap(0.8); shot(f'{name}-{kind}-end'); bad = [e for e in ends if e[0] not in (0, 1, -1, 9)]
        print(f'{name} {kind}: ' + (f'A PAGE ENDED WITH {bad[0][0]} after {bad[0][1] - t0:.1f} s' if bad else f'lives after {SECONDS:.0f} s') + f'; titles: {" | ".join(titles[:2])} ... {" | ".join(titles[-2:])}; all ends: {dict(collections.Counter(e[0] for e in ends))}', flush=True)
        b.kill(); b.wait(); sp.run(['taskkill', '/F', '/IM', 'hemo.exe'], capture_output=True); nap(1)
