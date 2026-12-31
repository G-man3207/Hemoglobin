# hunt.py OUT SEED MINUTES BUILD SITE...: a page that ends by itself, and rarely. A hasty hand in a real window: an address, then eleven strokes 0 to 500 ms apart (F5, Back, tabs, sizes, the wheel, a page killed), on real websites, as fresh's
# walk does it on GNOME. Nothing is clicked, sent or typed there. A thread looks at every process of a page: as soon as one ends with something else than 0 or by us, the hand rests, and pictures of the window and its tabs say why.
import hands as g, collections, ctypes as c, os, random, subprocess as sp, sys, tempfile, threading, time
OUT, SEED, MINUTES, BUILD, SITES = sys.argv[1], int(sys.argv[2]), float(sys.argv[3]), sys.argv[4], sys.argv[5:]; nap = time.sleep; r = random.Random(SEED); k = g.k32
k.GetExitCodeProcess.argtypes = [c.c_void_p, c.c_void_p]; ends, found, held, ours = collections.Counter(), [], {}, set(); stop = threading.Event()
def begin():
    global b
    b = sp.Popen([BUILD, 'about:blank'], env={**os.environ, 'LOCALAPPDATA': tempfile.mkdtemp(prefix='hunt-')}, stdout=sp.DEVNULL, stderr=sp.DEVNULL)
    for _ in range(60):
        nap(0.25)
        if g.ours(): break
    nap(1)
def watch():
    while True:
        try: now = g.pages(b.pid)
        except Exception: now = []
        for p in now:
            if p not in held:
                h = k.OpenProcess(0x1000, False, p)
                if h: held[p] = (h, time.time())
        for p, (h, t) in list(held.items()):
            code = g.wt.DWORD(); k.GetExitCodeProcess(h, c.byref(code)); v = c.c_int32(code.value).value
            if v == 259: continue
            k.CloseHandle(h); del held[p]; ends[v] += 1
            # 9 is ours, 1 and -1 are the browser's when it ends a page that is of no use any more.
            if v not in (0, 1, 9, -1): found.append((v, time.time() - t)); stop.set()
        nap(0.015)
begin(); threading.Thread(target=watch, daemon=True).start(); t0 = time.time(); n = rows = gone = 0; W, H = g.SCREEN()
KEYS = 'f5 f5 f5 f5 C-S-r C-t C-w C-tab C-tab C-S-tab C-S-t A-left A-left A-left A-right A-right C-S-b C-S-s 58 C-f C-j C-= C-- C-0 f11 esc esc pgdn pgdn end home space'.split(); GAPS = (0, 0, 0.01, 0.03, 0.06, 0.1, 0.2, 0.5)
def address(a): g.key('C-l'); nap(0.08); [g.key('S-;' if x == ':' else 'S-/' if x == '?' else x) for x in a]; g.key('enter')
def stroke():
    s = r.random(); w = g.ours(); f = g.frame(w) if w else [100, 100, 900, 700]
    if s < 0.6: what = r.choice(KEYS); g.key(what)
    elif s < 0.75:
        what = 'wheel'; g.u.SetCursorPos(f[0] + r.randint(30, max(31, f[2] - 40)), f[1] + r.randint(100, max(101, f[3] - 30))); g.u.mouse_event(1, 0, 0, 0, 0)
        for _ in range(r.randint(1, 9)): g.u.mouse_event(0x800, 0, 0, r.choice((-120, -120, 120, -30)), 0); nap(0.01)
    elif s < 0.87: what = 'size'; w and g.u.SetWindowPos(w, None, r.randint(0, 200), r.randint(0, 100), r.randint(420, W - 220), r.randint(320, H - 150), 0x14)
    elif s < 0.94: what = 'small'; w and (g.u.ShowWindow(w, 6), nap(r.choice(GAPS)), g.u.ShowWindow(w, 9))
    else:
        what = 'kill'; all = g.pages(b.pid); all and g.kill(r.choice(all))
    return what
while time.time() - t0 < MINUTES * 60:
    site = SITES[(SEED * 7 + rows) % len(SITES)]; row = [site]; address(site); nap(r.choice((0.3, 0.5, 1.5, 3)))
    for i in range(11):
        if stop.is_set(): break
        what = stroke(); gap = r.choice(GAPS); row.append(f'{what} {gap * 1000:.0f}'); n += 1; stop.wait(gap)
    rows += 1
    if stop.is_set():
        nap(0.8); print(f'!! {time.strftime("%H:%M:%S", time.gmtime())} a page ended with {found[-1][0]}, {found[-1][1]:.2f} s old, seed {SEED}, stroke {n}: {" > ".join(row)}', flush=True)
        for j in range(5): g.picture(0, 0, W, H, f'{OUT}/ended-{len(found)}-{j}.png'); g.key('C-tab'); nap(0.4)
        stop.clear()
    if b.poll() is not None or not g.ours():
        gone += 1
        if b.poll() not in (None, 0): print(f'!! THE BROWSER ENDED with {b.poll()}: {" > ".join(row)}', flush=True); g.picture(0, 0, W, H, f'{OUT}/browser-{gone}.png')
        if b.poll() is None: b.kill()
        begin()
    g.key('esc')
    # Many tabs are of no use here.
    for _ in range(2): g.key('C-w')
    if b.poll() is not None or not g.ours(): begin()
    if rows % 25 == 0: print(f'{n} strokes, {rows} addresses, {time.time() - t0:.0f} s, pages ended: {dict(ends)}', flush=True)
print(f'DONE seed {SEED}: {n} strokes, {rows} addresses, {time.time() - t0:.0f} s, pages ended: {dict(ends)}, by themselves: {found or "none"}', flush=True); b.kill()
