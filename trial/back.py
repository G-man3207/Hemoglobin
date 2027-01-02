#!/usr/bin/python3
"""back.py OUT NAME=BINARY...: three windows of three shapes (made smaller, all the room, full screen) end with Ctrl+Q and come back by "Reopen the last tabs": is each as large as it was? At GNOME without a screen, after fresh's
fr-sizes.sh. Each build TIMES (2) times. Says every window after every step (title, place, size, L for all the room, F for full screen), with pictures in OUT. Ends with 1 if one of the last build came back in another shape."""
import http.server, os, pathlib, shutil, subprocess, sys, tempfile, threading, time
HERE = pathlib.Path(__file__).resolve().parent; sys.path[:0] = [str(HERE), str(HERE.parent / 'desks')]; W, H = 1600, 1000
if not os.environ.get('MONKEY_BUS'): os.environ['MONKEY_BUS'] = '1'; os.execvp('dbus-run-session', ['dbus-run-session', '--', sys.executable, *sys.argv])
out = pathlib.Path(sys.argv[1]).resolve(); out.mkdir(parents=True, exist_ok=True); builds = [a.split('=', 1) for a in sys.argv[2:]]
class Site(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        b = f'<!doctype html><title>{self.path[1:].title()}</title><h1>{self.path[1:].title()}</h1>'.encode()
        self.send_response(200); self.send_header('Content-Type', 'text/html'); self.send_header('Content-Length', str(len(b))); self.end_headers(); self.wfile.write(b)
    def log_message(self, *a): pass
server = http.server.ThreadingHTTPServer(('127.0.0.1', 0), Site); threading.Thread(target=server.serve_forever, daemon=True).start(); BASE = f'http://127.0.0.1:{server.server_address[1]}/'
top = pathlib.Path(tempfile.mkdtemp(prefix='back-')); run = top / 'run'; run.mkdir(mode=0o700)
env = {k: v for k, v in os.environ.items() if not k.startswith(('HEMO_', 'XDG_')) and k not in ('DISPLAY', 'WAYLAND_DISPLAY')} | {'HOME': str(top), 'XDG_RUNTIME_DIR': str(run), 'XDG_CURRENT_DESKTOP': 'GNOME'}
desk = subprocess.Popen(['gnome-shell', '--headless', '--unsafe-mode', '--wayland-display', 'wl-back', '--virtual-monitor', f'{W}x{H}'], cwd=run, env=env, stdout=open(out / 'desk.log', 'w'), stderr=subprocess.STDOUT)
env['WAYLAND_DISPLAY'] = 'wl-back'; os.environ |= {'HOME': str(top), 'XDG_RUNTIME_DIR': str(run)}; import g
def until(what, seconds=20):
    end = time.time() + seconds
    while time.time() < end:
        try:
            if v := what(): return v
        except (Exception, SystemExit): pass
        time.sleep(.2)
    return None
if not until(lambda: g.ev('(() => { if (Main.layoutManager._startingUp) return 0; if (Main.overview.visible || Main.overview.animationInProgress) { Main.overview.hide(); return 0 } return 1 })()'), 60): sys.exit('no desktop: ' + (out / 'desk.log').read_text()[-2000:])
g.ev(g.READY); time.sleep(1)
ALL = "global.get_window_actors().map(a => a.meta_window).filter(w => /hemo/i.test(w.get_wm_class() ?? ''))"
def windows(): return sorted(map(tuple, g.ev(f"{ALL}.map(w => {{ const r = w.get_frame_rect(); return [(w.get_title() ?? '').split(' ')[0], r.x, r.y, r.width, r.height, (w.get_maximized?.() === 3 || w.is_maximized?.()) ? 'L' : '', w.is_fullscreen() ? 'F' : ''] }})")))
def steps(*a): sys.argv = ['g.py', *map(str, a)]; g.main()
def say(what): w = windows(); print(f'### {what:28}', ' | '.join(f'{t} {x},{y} {a}x{b} {m}{f}'.strip() for t, x, y, a, b, m, f in w), flush=True); return w
def shape(w): return {t: (m, f, *(() if m or f else (a, b))) for t, _, _, a, b, m, f in w}
def begins(binary, home, *more): return subprocess.Popen([str(pathlib.Path(binary).resolve()), *more], env=env | {'HOME': str(home)}, cwd=home, stdout=open(home / 'log', 'a'), stderr=subprocess.STDOUT)
wrong = 0
for k in range(int(os.environ.get('TIMES', 2))):
    for name, binary in builds:
        home = top / f'{name}-{k}'; home.mkdir(); b = begins(binary, home, BASE + 'cabin')
        if not until(lambda: [w for w in windows() if w[0] == 'Cabin']): print(f'### {name} {k}: NO WINDOW', (home / 'log').read_text()[-500:]); wrong += 1; b.kill(); continue
        time.sleep(1); g.ev(f"{ALL}[0].move_resize_frame(true, 140, 110, 900, 600); 1"); time.sleep(1)
        for n, page, then in ((2, 'hike', 'Super-up'), (3, 'ferry', '57')):
            steps('key', 'C-n'); until(lambda: len(windows()) == n); steps('wait', 900, 'type', BASE + page, 'key', 'enter'); until(lambda: [w for w in windows() if w[0] == page.title()]); steps('wait', 600, 'key', then, 'wait', 1200)
        before = say(f'{name} {k}: before'); steps('key', 'C-q')
        try: code = b.wait(20)
        except subprocess.TimeoutExpired: print(f'### {name} {k}: DOES NOT END'); b.kill(); wrong += 1; continue
        b = begins(binary, home); until(windows); time.sleep(2); say(f'{name} {k}: the next day, ended {code}')
        steps('shot', out / f'{name}-{k}-offer.png', 'key', 'down', 'wait', 300, 'key', 'enter'); until(lambda: len(windows()) == 3); time.sleep(2.5); after = say(f'{name} {k}: after the offer'); steps('shot', out / f'{name}-{k}-back.png')
        right = shape(before) == shape(after); print(f'### {name} {k}: {"each as it was" if right else "NOT AS IT WAS"}', flush=True); wrong += not right and name == builds[-1][0]
        # F11 ends, and the window has a size of its own again.
        steps('key', '57', 'wait', 1200); say(f'{name} {k}: F11 again'); steps('key', 'C-q')
        try: b.wait(20)
        except subprocess.TimeoutExpired: print(f'### {name} {k}: DOES NOT END AGAIN'); b.kill(); wrong += 1
print('### GNOME itself stands' if desk.poll() is None else f'### GNOME IS GONE: {desk.poll()}'); desk.terminate(); shutil.rmtree(top, ignore_errors=True); sys.exit(wrong > 0)
