# truth.py OUT SEED ROUNDS SCALE BROWSER URL...: vertical's tools/wl-hunt/truth.py for Windows. Somebody scrolls through websites by wheel, a touchpad's small steps and keys, also while a script takes all of the time, and rests.
# What the screen shows then has to be what the page paints afresh once the window was lower for a moment, but for what moves by itself. A line for each website; both pictures stay in OUT where they differ by more than a trifle.
import hands as g, os, random, subprocess as sp, sys, tempfile, time
OUT, SEED, ROUNDS, SCALE, BUILD, URLS = sys.argv[1], int(sys.argv[2]), int(sys.argv[3]), float(sys.argv[4]), sys.argv[5], sys.argv[6:]; nap = time.sleep; dice = random.Random(SEED)
if SCALE > 1: g.scales([SCALE]); nap(2)
home = tempfile.mkdtemp(prefix='truth-'); env = {**os.environ, 'LOCALAPPDATA': home}; NAME = f'truth{os.getpid()}'
b = sp.Popen([BUILD, '--session', NAME, 'about:blank'], env=env, stdout=sp.DEVNULL, stderr=sp.DEVNULL)
def hemo(*words, wait=40):
    try: return sp.run([BUILD, '--session', NAME, *words], env=env, stdout=sp.PIPE, stderr=sp.STDOUT, timeout=wait).stdout.decode(errors='replace')
    except sp.TimeoutExpired: return 'TIMEOUT'
for _ in range(60):
    nap(0.25)
    if g.ours(): break
nap(1); W = g.ours(); SW, SH = g.SCREEN(); X, Y, WIDTH, HEIGHT = 40, 30, SW - 200, SH - 110
def lay(high):
    o = g.wt.RECT(); g.u.GetWindowRect(W, g.c.byref(o)); r = g.frame(W); g.u.SetWindowPos(W, None, X - r[0] + o.left, Y - r[1] + o.top, WIDTH + o.right - o.left - r[2], high + o.bottom - o.top - r[3], 0x14)
def shot(file=None): return g.picture(X, Y, WIDTH, HEIGHT, file or OUT + '/look.png')
def row(p, y, x0, x1): return p[4][y * p[2] + x0 * 4:y * p[2] + x1 * 4]
def anew(): lay(HEIGHT - 40); nap(0.5); lay(HEIGHT); nap(1)
g.u.ShowWindow(W, 9); lay(HEIGHT); g.bring(W); nap(1); hemo('open', "data:text/html,<body style='background:%23f00;margin:0'>"); nap(1); red = shot(); mid = WIDTH // 2
g.u.SetCursorPos(X + WIDTH // 2, Y + HEIGHT // 2); g.u.mouse_event(1, 0, 0, 0, 0); g.u.mouse_event(2, 0, 0, 0, 0); g.u.mouse_event(4, 0, 0, 0, 0); nap(0.3)
rows = [y for y in range(HEIGHT) if row(red, y, mid, mid + 1) == b'\xff\0\0\xff']; TOP, END = rows[0], rows[-1] + 1; BAR = EDGE = round(18 * SCALE)
print(f'at {SCALE}: a window of {WIDTH}x{HEIGHT}, its page from {TOP} to {END}, Windows {sys.getwindowsversion().build}', flush=True); total = [0, 0, 0]
def differ():
    """The rows that stand still, and look otherwise once they are painted anew. And those two looks."""
    a = shot(OUT + '/a.png'); nap(0.25); c0 = shot(); anew(); c = shot(OUT + '/c.png'); nap(0.25); d = shot(); found = []
    for y in range(TOP + 2, END - EDGE):
        s, t = row(a, y, EDGE, WIDTH - BAR), row(c, y, EDGE, WIDTH - BAR)
        if s != t and s == row(c0, y, EDGE, WIDTH - BAR) and t == row(d, y, EDGE, WIDTH - BAR):
            lo = next(i for i in range(len(s)) if s[i] != t[i]) // 4; hi = next(i for i in range(len(s) - 1, -1, -1) if s[i] != t[i]) // 4; found.append((y - TOP, lo + EDGE, hi + EDGE + 1, max(abs(p - q) for p, q in zip(s[lo * 4:hi * 4 + 4], t[lo * 4:hi * 4 + 4]))))
    return found
def wheel(by): g.u.mouse_event(0x800, 0, 0, by, 0)
def go():
    """One way that somebody goes."""
    said = []; g.u.SetCursorPos(int(X + dice.uniform(0.15, 0.85) * WIDTH), int(Y + TOP + dice.uniform(0.15, 0.9) * (END - TOP))); g.u.mouse_event(1, 0, 0, 0, 0); nap(dice.choice([0.05, 0.4, 1.2]))
    # On a page of our own a script takes all of the time exactly while the wheel turns, each time.
    fixed = [('hang', 0), ('wheel', 0), ('wheel', 0)] if url.startswith('file:') else []
    for step in fixed or range(dice.randint(1, 4)):
        what = step[0] if fixed else dice.choice(['wheel', 'wheel', 'wheel', 'pad', 'key', 'hang']); down = dice.random() < 0.7
        if what == 'wheel':
            n, every = dice.randint(1, 14), dice.choice([15, 30, 60, 110]); said.append(f'{n if down else -n}x{every}')
            for _ in range(n): wheel(-120 if down else 120); nap(every / 1000)
        elif what == 'pad':
            n = dice.randint(10, 60); by = dice.randint(3, 40) * (-1 if down else 1); said.append(f'pad{n}x{by}')
            for _ in range(n): wheel(by); nap(0.008)
        elif what == 'key': k = dice.choice(['pgdn', 'pgdn', 'pgup', 'end', 'home', 'down', 'space']); said.append(k); g.key(k)
        else:
            ms, late = dice.choice([200, 500, 900]), dice.randint(1, 400)
            if fixed: ms, late = 900, 60
            said.append(f'hang{ms}'); hemo('eval', f'void setTimeout(() => {{ const t = Date.now(); while (Date.now() - t < {ms}); }}, {late})')
        nap(0.03 if fixed else dice.choice([0, 0.05, 0.3]))
    return ' '.join(said)
# What the page says it has in its view, so that a website that takes something away when its window changes isn't taken for a row that stayed, and the bars that stand still while it scrolls.
THERE = "JSON.stringify([...document.querySelectorAll('iframe,img,video,canvas,aside')].map(e => { const r = e.getBoundingClientRect(), c = getComputedStyle(e); return r.width > 40 && r.height > 40 && r.bottom > 0 && r.top < innerHeight && r.right > 0 && r.left < innerWidth && c.visibility === 'visible' ? `${e.tagName}${e.id ? '#' + e.id.slice(0, 40) : ''} at ${Math.round(r.left)},${Math.round(r.top)} ${Math.round(r.width)}x${Math.round(r.height)}` : 0 }).filter(Boolean).concat([...document.querySelectorAll('body *')].filter(e => /fixed|sticky/.test(getComputedStyle(e).position)).map(e => { const r = e.getBoundingClientRect(), c = getComputedStyle(e); return r.width > 40 && r.height > 20 && c.display !== 'none' ? `bar ${e.tagName} ${String(e.className).slice(0, 50)} at ${Math.round(r.left)};${Math.round(r.top)} ${Math.round(r.width)}x${Math.round(r.height)} ${c.visibility} ${c.opacity}` : 0 }).filter(Boolean), 'scrolled ' + scrollY.toFixed(2) + ' of ' + innerHeight))"
def there():
    # The answer is JSON in JSON, behind the address line of the session.
    said = hemo('eval', THERE); at = said.find('[')
    return set(x.strip('\\" ') for x in said[at + 1:said.rfind(']')].split(',\\"')) if at >= 0 else {said[:80]}
until = time.time() + float(os.environ.get('MINUTES', '20')) * 60
for url in URLS:
    # One without a scheme is a page that lies beside this script.
    if '//' not in url: url = 'file:///' + os.path.join(os.path.dirname(os.path.abspath(__file__)), url).replace('\\', '/')
    if time.time() > until: print('no time is left for ' + url, flush=True); continue
    hemo('open', url); nap(3); g.u.SetCursorPos(X + WIDTH // 2, Y + TOP + 200); wrong = seen = 0; notes = []
    # The keyboard is in the page from a click beside its text on; a link would lead elsewhere.
    hemo('eval', 'document.activeElement?.blur()')
    for r in range(ROUNDS):
        if b.poll() is not None: print('THE BROWSER ENDED', b.returncode, flush=True); sys.exit(1)
        said = go(); g.u.SetCursorPos(X + WIDTH // 2, Y + 10); g.u.mouse_event(1, 0, 0, 0, 0); nap(1.5); said_back = hemo('eval', 'new Promise(r => setTimeout(r, 300))'); nap(0.4); name = f"{url.split('//')[1].strip('/').replace(':', '').replace('/', '_')[-40:]}-{SEED}-{r}"
        # j crashed at imdb.com, and all looks after that were "right": the same message each time.
        if 'crash' in said_back.lower() or 'gone' in said_back.lower(): wrong += 1; total[2] += 1; notes.append(f'[{said}] THE PAGE CRASHED: {said_back.strip()[:200]}'); break
        had = there(); seen += 1; total[0] += 1; bad = differ()
        if not bad: continue
        for x in 'ac': os.replace(f'{OUT}/{x}.png', f'{OUT}/{x}0.png')
        # A page that looks otherwise each time that its window changes has done that by itself.
        if differ(): notes.append(f'[{said}] changes by itself'); continue
        much = max(x[3] for x in bad); wrong += 1; total[1] += 1; total[2] += much > 24; notes.append(f'[{said}] rows {bad[0][0]}..{bad[-1][0]} ({len(bad)}), columns {min(x[1] for x in bad)}..{max(x[2] for x in bad)}, by {much}')
        if much > 24: has = there(); notes.append(f'    the page itself: gone since then {sorted(had - has)[:8]}, new {sorted(has - had)[:8]}')
        if much > 24: os.replace(OUT + '/a0.png', f'{OUT}/{name}-shown.png'); os.replace(OUT + '/c0.png', f'{OUT}/{name}-anew.png')
    print(f"{url}: {seen} looks, {wrong} other than painted afresh{''.join(chr(10) + '    ' + n for n in notes)}", flush=True)
hemo('quit', wait=10); b.kill(); print(f'at {SCALE}, seed {SEED}: {total[0]} looks, {total[1]} differ, {total[2]} of them by more than a trifle', flush=True)
for x in ('a', 'c', 'a0', 'c0', 'look', 'x'):
    try: os.remove(f'{OUT}/{x}.png')
    except OSError: pass
