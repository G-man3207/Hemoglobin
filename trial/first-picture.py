#!/usr/bin/python3
"""first-picture.py BINARY SEED MINUTES: how long from the start of the program until the desktop has the first picture of its window, for BINARY and for the public versions in VERS='0.8.0 0.8.1 0.9.0' (fetched), in
turns. At a desktop of its own without a screen: DESK=gnome (gnome-shell), kwin (kwin_wayland) or sway. What counts is the first commit with a buffer on the surface of the window, as the desktop itself writes it down
(WAYLAND_DEBUG=server), and not what our program says. With a profile that is there and its tabs on top (`again`), at the `side` and put `away`, and as somebody who never had it (`new`). Since 0.8.1 each start at GNOME took a second, and two rounds went by
without a word, as starts were only measured on Xvfb and Sway (1 January 2027). In 0.10.0 one with the tabs away took five
where the desktop draws the frame, and nobody had measured that either (2 January)."""
import os, pathlib, re, shutil, signal, statistics as st, subprocess, sys, tempfile, threading, time
HERE = pathlib.Path(__file__).resolve().parent; sys.path.insert(0, str(HERE))
DESK = os.environ.get('DESK', 'gnome')
if not os.environ.get('MONKEY_BUS'): os.environ['MONKEY_BUS'] = '1'; os.execvp('dbus-run-session', ['dbus-run-session', '--', sys.executable, *sys.argv])
binary, minutes = os.path.abspath(sys.argv[1]), float(sys.argv[3])
top = pathlib.Path(tempfile.mkdtemp(prefix='first-')); run = top / 'run'; run.mkdir(mode=0o700)
env = {k: v for k, v in os.environ.items() if not k.startswith(('HEMO_', 'XDG_')) and k not in ('DISPLAY', 'WAYLAND_DISPLAY')} | {'HOME': str(top), 'XDG_RUNTIME_DIR': str(run), 'XDG_CURRENT_DESKTOP': {'gnome': 'GNOME', 'kwin': 'KDE', 'sway': 'sway'}[DESK]}
builds = {}
for v in os.environ.get('VERS', '0.8.0 0.8.1 0.9.0').split():
    at = top / v; at.mkdir(); arch = os.uname().machine
    subprocess.run(f'curl -fsSL https://github.com/G-man3207/Hemoglobin/releases/download/v{v}/hemoglobin-linux-{arch}.tar.gz | tar -xz -C {at}', shell=True, check=True); builds[v] = str(at / 'bin/hemo')
# BUILDS='a=/path b=/path': any others, before BINARY.
for x in os.environ.get('BUILDS', '').split(): builds[x.split('=')[0]] = x.split('=')[1]
builds['this'] = binary
# --- The desktop, and what it writes down: [thousandths of a second] object.message(...), by the clock of the day in 32 bits of microseconds
COMMAND = {'gnome': ['gnome-shell', '--headless', '--unsafe-mode', '--wayland-display', 'wl-first', '--virtual-monitor', '1600x1000'], 'kwin': ['kwin_wayland', '--virtual', '--width', '1600', '--height', '1000', '--socket', 'wl-first', '--no-lockscreen'], 'sway': ['sway', '-c', str(run / 'config')]}[DESK]
(run / 'config').write_text('output HEADLESS-1 resolution 1600x1000\nxwayland disable\n')
more = {'WAYLAND_DEBUG': 'server', 'WLR_BACKENDS': 'headless', 'WLR_LIBINPUT_NO_DEVICES': '1', 'WLR_RENDERER': 'pixman', 'KWIN_COMPOSE': 'Q', 'QT_QPA_PLATFORM': 'offscreen' if DESK == 'kwin' else ''}
desk = subprocess.Popen(COMMAND, cwd=run, env=env | {k: v for k, v in more.items() if v}, stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
said, lines = [], []
def listen():
    for raw in desk.stdout:
        l = raw.decode(errors='replace'); m = re.match(r'\[ *(?:(\d\d):(\d\d):(\d\d)|(\d+))\.(\d+)\]\s*(?:\{[^}]*\} *)?(.*)', l)
        if m: lines.append((when(*m.groups()[:5]), m[6]))
        else: said.append(l)
def when(h, m, s, ms, us):
    # The libwayland of Fedora 45 and Arch writes the time of the day, older ones thousandths of a second by a clock of 32 bits.
    if ms: return int(ms) * 1000 + int(us)
    d = time.localtime(); return int(time.mktime((d.tm_year, d.tm_mon, d.tm_mday, int(h), int(m), int(s), 0, 0, -1)) * 1e6 + int(us)) & 0xFFFFFFFF
threading.Thread(target=listen, daemon=True).start()
for _ in range(400):
    found = [p for p in run.glob('wl-first' if DESK != 'sway' else 'wayland-?') if p.is_socket()]
    if found: break
    time.sleep(.1)
else: sys.exit('no desktop: ' + ''.join(said)[-2000:])
env['WAYLAND_DISPLAY'] = found[0].name; time.sleep(6)
if DESK == 'gnome':
    os.environ |= {'HOME': str(top), 'XDG_RUNTIME_DIR': str(run)}; import g
    for _ in range(50):
        try: g.ev('Main.overview.hide(); 1'); break
        except (Exception, SystemExit): time.sleep(.3)
    time.sleep(1.5)
def first(b, home):
    """Milliseconds until: it has said hello to the desktop, its window asked to be shown, and its first picture was there."""
    lines.clear(); t0 = time.time(); p = subprocess.Popen([b, 'data:text/html,<title>first</title>Hello'], cwd=home, env=env | {'HOME': str(home)}, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, start_new_session=True)
    start, out, end = int(t0 * 1e6) & 0xFFFFFFFF, {}, time.time() + 8
    while time.time() < end and 'picture' not in out:
        time.sleep(.02); window, holds = None, False
        for at, what in list(lines):
            ms = ((at - start) & 0xFFFFFFFF) / 1000
            if ms > 60000: continue
            if 'get_registry(' in what: out.setdefault('hello', ms)
            elif m := re.search(r'get_xdg_surface\(new id xdg_surface[@#]\d+, (wl_surface[@#]\d+)\)', what): window = window or m[1]; out.setdefault('window', ms)
            elif window and what.startswith(window + '.attach('): holds = 'nil' not in what
            elif window and holds and what.startswith(window + '.commit('): out['picture'] = ms; break
    time.sleep(.25)
    try: os.killpg(p.pid, signal.SIGKILL)
    except ProcessLookupError: pass
    p.wait(); time.sleep(.15); return out
WAYS = {'again': 'top 240\n', 'side': 'side 240\n', 'away': 'away 240\n'}; got = {w: {k: [] for k in builds} for w in (*WAYS, 'new')}; homes = {}
for k, b in builds.items():
    homes[k] = top / f'home-{k}'; homes[k].mkdir(); first(b, homes[k]); time.sleep(.5)
until, n = time.time() + 60 * minutes, 0
while time.time() < until and n < int(os.environ.get('TIMES', 12)):
    order = list(builds)[n % len(builds):] + list(builds)[:n % len(builds)]
    for k in order:
        for w, side in WAYS.items(): (homes[k] / '.local/share/hemo/default/side').write_text(side); got[w][k].append(first(builds[k], homes[k]))
        h = top / f'new-{n}-{k}'; h.mkdir(); got['new'][k].append(first(builds[k], h)); shutil.rmtree(h, ignore_errors=True)
    n += 1
print(f'### {DESK}: {(subprocess.run([COMMAND[0], "--version"], capture_output=True, text=True).stdout or "").strip()}, {n} starts of each in turns, ms from the start of the program')
if not any('picture' in x for v in got.values() for l in v.values() for x in l): print('### NOTHING UNDERSTOOD of what the desktop writes down. Such lines:\n' + ''.join(f'###   {l[:200]!r}\n' for l in [x for x in said if 'surface' in x or 'registry' in x][:14] + said[:6] + [w for _, w in lines[:10]]))
bad = 0
for w, all_ in got.items():
    for k, v in all_.items():
        pics = [x['picture'] for x in v if 'picture' in x]; none = len(v) - len(pics)
        say = lambda key: f'{st.median([x[key] for x in v if key in x]):.0f}' if any(key in x for x in v) else '-'
        print(f'### {DESK} {w:5} {k:6} says hello {say("hello"):>4}, window {say("window"):>4}, FIRST PICTURE {say("picture"):>5} ({min(pics):.0f} to {max(pics):.0f})' if pics else f'### {DESK} {w:5} {k:6} NO PICTURE', f', {none} without one' if none else '', flush=True)
    mine, before = [[x['picture'] for x in all_[k] if 'picture' in x] for k in ('this', list(builds)[-2])]
    if not mine or before and st.median(mine) > st.median(before) * 1.25 + 15: bad += 1; print(f'### {DESK} {w}: LATER THAN {list(builds)[-2]}')
    if mine and st.median(mine) > 400: bad += 1; print(f'### {DESK} {w}: SLOW')
desk.terminate(); shutil.rmtree(top, ignore_errors=True); print(f'### seed {sys.argv[2]}, scale 1 at first: {n} steps, {bad} found'); sys.exit(1 if bad else 0)
