import os, random, re, subprocess, sys, time
app, err, seed, minutes = sys.argv[1], sys.argv[2], int(sys.argv[3]), float(sys.argv[4]); r = random.Random(seed); U = 'http://127.0.0.1:8765/wild-'
PAGES = ['long', 'chat', 'boxes', 'film', 'moves', 'plain', 'form', 'frames', 'wide', 'pages']
run = lambda *a, t=60: subprocess.run(a, capture_output=True, text=True, timeout=t).stdout
events = lambda what: run('osascript', '-e', f'tell application "System Events" to {what}', t=12)
US = '(first process whose name is "hemo" and background only is false)'
key = lambda code, *held, wait=60: ['key', code, *held, 'wait', wait]
def go(page): return key(37, 'cmd', wait=120) + ['type', U + page + '.html', 'key', 36, 'wait', r.choice([30, 200, 900])]
def spot(): return [r.randint(30, 980), r.randint(130, 690)]
def wheel():
    out = ['move', *spot()]
    if r.random() < 0.4:
        for _ in range(r.randint(1, 3)): out += ['fingers', 0, r.choice([-60, -25, -8, 8, 25, 60]), r.randint(3, 25)] + (['off'] if r.random() < 0.7 else [])
        return out
    way = r.choice([-1, -1, 1])
    for _ in range(r.randint(3, 30)): out += ['wheel', r.choice([0, 0, 0, 3, -3]), way * r.randint(1, 14), 'wait', r.randint(5, 40)]
    return out
def drag():
    a, b = spot(), spot(); return ['down', *a, 'drag', *b, 'up', *b, 'wait', 40]
def find(): return key(3, 'cmd', wait=200) + ['type', r.choice(['tea', 'line 7', 'zz'])] + key(36) * r.randint(0, 4) + (key(53) if r.random() < 0.7 else [])
def full(): return key(3, 'cmd', 'ctrl', wait=r.choice([200, 1300])) + (wheel() if r.random() < 0.5 else []) + key(3, 'cmd', 'ctrl', wait=1300)
def tab(): return ['down', 120, 46, 'drag', r.randint(60, 900), r.choice([46, 46, 46, 300]), 'up', r.randint(60, 900), r.choice([46, 46, 300]), 'wait', 300]
def side(): return key(1, 'cmd', 'shift', wait=300) + (wheel() if r.random() < 0.6 else []) + (key(1, 'cmd', 'shift', wait=200) if r.random() < 0.6 else [])
DEEDS = {  # what, how often, how
    'wheel': (30, wheel), 'click': (10, lambda: ['click', *spot(), 'wait', 60]), 'go': (9, lambda: go(r.choice(PAGES))), 'reload': (8, lambda: key(15, 'cmd')), 'all anew': (2, lambda: key(15, 'cmd', 'shift')),
    'back': (6, lambda: key(33, 'cmd')), 'forward': (4, lambda: key(30, 'cmd')), 'new tab': (4, lambda: key(17, 'cmd', wait=150)), 'close tab': (4, lambda: key(13, 'cmd', wait=100)), 'reopen': (3, lambda: key(17, 'cmd', 'shift', wait=150)),
    'next tab': (5, lambda: key(48, 'ctrl')), 'tab before': (3, lambda: key(48, 'ctrl', 'shift')), 'settings': (2, lambda: key(43, 'cmd', wait=200)), 'history': (2, lambda: key(16, 'cmd', wait=200) + key(53)), 'bookmarks': (1, lambda: key(31, 'cmd', 'shift', wait=200) + key(53)),
    'downloads': (1, lambda: key(38, 'cmd', 'shift', wait=200) + key(53)), 'find': (3, find), 'larger': (2, lambda: key(24, 'cmd') * r.randint(1, 4)), 'smaller': (2, lambda: key(27, 'cmd') * r.randint(1, 4)), 'as it was': (2, lambda: key(29, 'cmd')),
    'space': (3, lambda: key(49) * r.randint(1, 5)), 'end': (3, lambda: key(119)), 'home': (3, lambda: key(115)), 'page down': (3, lambda: key(121) * r.randint(1, 6)), 'arrows': (2, lambda: key(r.choice([125, 126, 124, 123])) * r.randint(1, 9)), 'words': (2, lambda: ['type', r.choice(['tea ', 'x', 'a 1'])]),
    'tab key': (2, lambda: key(48) * r.randint(1, 5)), 'enter': (2, lambda: key(36)), 'escape': (3, lambda: key(53)), 'drag': (4, drag), 'right click': (2, lambda: ['right', *spot(), 'wait', 250] + key(53)), 'pinch': (2, lambda: ['move', *spot(), 'pinch', r.choice([0.06, -0.06]), r.randint(3, 14)]), 'two taps': (1, lambda: ['move', *spot(), 'taps', 'wait', 300]),
    'full screen': (1.5, full), 'new window': (1.5, lambda: key(45, 'cmd', wait=500)), 'private window': (0.7, lambda: key(45, 'cmd', 'shift', wait=500)), 'close window': (1.5, lambda: key(13, 'cmd', 'shift', wait=300)), 'pull a tab': (1.5, tab), 'tabs at the side': (1, side), 'bar': (1, lambda: key(11, 'cmd', 'shift', wait=150)), 'star': (0.7, lambda: key(2, 'cmd', wait=250) + key(36)), 'tools': (0.7, lambda: key(34, 'cmd', 'alt', wait=400) * 2),
}
names, often = list(DEEDS), [DEEDS[k][0] for k in DEEDS]
outside = {'another size': lambda: events(f'set size of window 1 of {US} to {{{r.randint(420, 1010)}, {r.randint(260, 690)}}}'), 'elsewhere': lambda: events(f'set position of window 1 of {US} to {{{r.randint(0, 200)}, {r.randint(25, 200)}}}'),
    'large again': lambda: events(f'set size of window 1 of {US} to {{1000, 660}}') + events(f'set position of window 1 of {US} to {{5, 30}}'), 'a page is killed': lambda: run('bash', '-c', "p=$(pgrep -f 'hemo --page' | tail -1); [ -n \"$p\" ] && kill -9 $p"),
    'hidden and back': lambda: run('osascript', '-l', 'JavaScript', '.github/mac-hands.js', 'key', '4', 'cmd', 'wait', '500') + run('open', '-a', app), 'minimized and back': lambda: run('osascript', '-l', 'JavaScript', '.github/mac-hands.js', 'key', '46', 'cmd', 'wait', '900') + run('open', '-a', app)}
def reads():
    try: run('/tmp/things', 'tree', '40', t=20)
    except subprocess.TimeoutExpired: print('  a screen reader waited over 20 s', flush=True)
outside['a reader'] = outside['a reader again'] = reads
DRAWN = {'side': f"{r.choice(['top', 'side', 'side', 'away'])} {r.choice([160, 240, 400])}{r.choice(['', ' bar'])}", 'look': r.choice(['auto', 'light', 'dark', 'dark pages']), 'default-zoom': r.choice(['100', '100', '80', '125', '150'])}
DRAWN |= {k: v for k, v in {'reopens': 'on', 'places': 'off', 'links': 'small', 'caret': 'on', 'home': 'on\nhttp://127.0.0.1:8765/wild-plain.html', 'quiet': 'off', 'guess': 'on', 'spaces': '0 sand shared Home\n1 sea apart Work'}.items() if r.random() < 0.35}
if r.random() < 0.6: DRAWN['bookmarks'] = '[Favourites]\n' + '\n'.join(f'{U}{n}.html{q} {n.title()}' for q in ('', '?2')[:r.randint(1, 2)] for n in PAGES[:r.randint(2, 8)])  # pins, above the page too since 0.11
print(f'  seed {seed} drew {DRAWN}', flush=True)
def begin(why=''):
    if why: print(f'  a fresh start: {why}', flush=True)
    subprocess.run(['pkill', '-x', 'hemo'])
    for i in range(40):
        if not run('pgrep', '-x', 'hemo'): break
        time.sleep(0.5)
        if i == 24: print('  it did not end within 12 s', flush=True); subprocess.run(['pkill', '-9', '-x', 'hemo'])
    subprocess.run(['rm', '-rf', os.path.expanduser('~/Library/Application Support/hemo')])
    own = os.path.expanduser('~/Library/Application Support/hemo/default'); os.makedirs(own)
    for f, t in DRAWN.items(): open(f'{own}/{f}', 'w').write(t + '\n')
    p = subprocess.Popen([app + '/Contents/MacOS/hemo', U + 'long.html'], stdin=subprocess.DEVNULL, stdout=subprocess.DEVNULL, stderr=open(err, 'a')); time.sleep(6); outside['large again'](); return p
reports = lambda: {f for f in os.listdir(os.path.expanduser('~/Library/Logs/DiagnosticReports')) if 'hemo' in f.lower()} if os.path.isdir(os.path.expanduser('~/Library/Logs/DiagnosticReports')) else set()
def trouble():
    try: lines = [x.strip() for x in run('/tmp/things', 'tree', '60', t=60).split('\n') if '“' in x]
    except subprocess.TimeoutExpired: print('  a screen reader waited over 60 s', flush=True); return ''
    k = next((i for i, x in enumerate(lines) if 'This page crashed' in x or "This page doesn't answer" in x), None)
    return '' if k is None else ' | '.join(re.sub(r'.*“(.*)”.*', r'\1', x) for x in lines[k:k + 4])[:600]
def tabs(): return [x for x in (trouble() if i == 0 else (run('osascript', '-l', 'JavaScript', '.github/mac-hands.js', *map(str, key(48, 'ctrl', wait=350))), trouble())[1] for i in range(5)) if x]
p, known, seen, done, finds, since, trace = begin(), reports(), 0, 0, 0, time.time(), []
for x in run('pgrep', '-f', 'hemo --page').split(): run('kill', '-SEGV', x)
time.sleep(3); events(f'set frontmost of {US} to true'); print(f'  the alarm: {trouble() or "DEAF, IT NOTICES NO PAGE THAT CRASHED"}', flush=True)
p = begin('after the alarm'); known = reports(); seen = len(open(err, errors='replace').read()); since = time.time()
log = open(f'out/deeds-{seed}.txt', 'w')
while time.time() - since < minutes * 60:
    steps, dozen = [], r.choices(names, often, k=12)
    for d in dozen: steps += DEEDS[d][1]()
    trace = (trace + dozen)[-36:]; done += 12; events(f'set frontmost of {US} to true')
    try: run('osascript', '-l', 'JavaScript', '.github/mac-hands.js', *map(str, steps), t=90)
    except subprocess.TimeoutExpired: print('  the hands took over 90 s', dozen, flush=True)
    if r.random() < 0.5: d = r.choice(list(outside)); trace.append(d); dozen.append(d); outside[d]()
    log.write(f'{time.time() - since:.0f} s: {", ".join(dozen)}\n'); log.flush()
    text = open(err, errors='replace').read(); new = text[seen:]; seen = len(text); bad = []
    if p.poll() is not None: bad.append(f'THE BROWSER ENDED: {p.returncode}')
    if re.search(r'trap|panic|abort|overflow|out of bounds', new, re.I): bad.append('ON STDERR: ' + ' / '.join(x for x in new.split('\n') if x.strip())[-1500:])
    if reports() - known: bad.append(f'CRASH REPORTS: {reports() - known}'); known = reports()
    t = time.time(); there = events(f'count windows of {US}').strip(); took = time.time() - t
    if p.poll() is None and there != '0':
        found = trouble() if done % 36 else '; '.join(dict.fromkeys(tabs()))
        if 'without a word' in found and 'a page is killed' in trace: print(f'    at {time.time() - since:.0f} s: the page that these hands killed', flush=True); p = begin('after that'); seen = len(open(err, errors='replace').read()); trace = []; continue
        if 'crashed' in found: bad.append('A PAGE CRASHED: ' + found)
        elif found: print(f'    at {time.time() - since:.0f} s: {found[:200]}', flush=True)
    if p.poll() is None and (took > 6 or not there.isdigit()): bad.append(f'NO ANSWER for {took:.1f} s: [{there[:80]}]')
    if bad:
        finds += 1; print(f'  FIND {finds} at {time.time() - since:.0f} s, seed {seed}, deed {done}: ' + '; '.join(bad) + f'\n    before it: {", ".join(trace)}', flush=True); subprocess.run(['screencapture', '-x', f'out/find-{seed}-{finds}.png']); p = begin('after a find'); seen = len(open(err, errors='replace').read()); trace = []
    elif there == '0': events(f'set frontmost of {US} to true'); run('osascript', '-l', 'JavaScript', '.github/mac-hands.js', *map(str, key(45, 'cmd', wait=700) + go('long')))
    elif int(there) > 6 or run('pgrep', '-f', 'hemo --page').count('\n') > 30: p = begin(f'{there} windows, {run("pgrep", "-f", "hemo --page").count(chr(10))} pages')
    elif done % 60 == 0: run('osascript', '-l', 'JavaScript', '.github/mac-hands.js', *map(str, key(53) + go(r.choice(PAGES))))
print(f'  seed {seed}: {done} deeds in {time.time() - since:.0f} s, {finds} finds, {run("pgrep", "-x", "hemo").count(chr(10))} processes now; stderr has {len(open(err, errors="replace").read())} bytes', flush=True)
