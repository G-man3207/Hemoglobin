# uiafocus.py TIMES[f] NAME=PROGRAM...: does a program that listens over UI Automation hear which field has the keyboard? It begins to listen before the browser starts, in the same moment (as uia.py does), or 3 s later. Each time: Tab, Tab, Tab, and how many focus events came from the page. For access, 2 January: on Windows 2025 uia.py heard none at all in 3 of 18 runs, with any version.
import sys; sys.coinit_flags = 0
import ctypes, http.server, os, subprocess as sp, tempfile, threading, time
sys.stdout.reconfigure(encoding='utf-8'); HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE); import hands as g
import comtypes, comtypes.client; comtypes.client.GetModule('UIAutomationCore.dll'); from comtypes.gen import UIAutomationClient as U
class Site(http.server.SimpleHTTPRequestHandler):
    def __init__(self, *a): super().__init__(*a, directory=HERE)
    def log_message(self, *a): pass
s = http.server.ThreadingHTTPServer(('127.0.0.1', 0), Site); threading.Thread(target=s.serve_forever, daemon=True).start()
class Hears(comtypes.COMObject):
    _com_interfaces_ = [U.IUIAutomationFocusChangedEventHandler]
    def IUIAutomationFocusChangedEventHandler_HandleFocusChangedEvent(self, e):
        try: self.came.append(f'{e.CurrentName}'[:20])
        except Exception: self.came.append('gone')
        return 0
def once(name, program, when):
    A = comtypes.CoCreateInstance(U.CUIAutomation8._reg_clsid_, interface=U.IUIAutomation2, clsctx=comtypes.CLSCTX_INPROC_SERVER); h = Hears(); h.came = []; home = tempfile.mkdtemp()
    more = [f'--user-data-dir={home}', '--no-first-run', '--no-default-browser-check', '--force-renderer-accessibility'] if name == 'Chrome' else []; env = {**os.environ, 'LOCALAPPDATA': home} if name != 'Chrome' else None
    if when == 'before': A.AddFocusChangedEventHandler(None, h); time.sleep(.5)
    b = sp.Popen([program, *more, f'http://127.0.0.1:{s.server_address[1]}/typed.html'], env=env)
    if when.startswith('at'): time.sleep(int(when[2:]) / 1000); A.AddFocusChangedEventHandler(None, h)
    time.sleep(4)
    if when == 'later': A.AddFocusChangedEventHandler(None, h); time.sleep(.5)
    w = g.u.GetForegroundWindow(); who = g.who(); r = g.frame(w); g.u.SetCursorPos(r[0] + 700, r[1] + 500); g.u.mouse_event(2, 0, 0, 0, 0); g.u.mouse_event(4, 0, 0, 0, 0); time.sleep(.4); h.came.clear()
    for _ in range(3): g.press(9, 1); time.sleep(.02); g.press(9, 0); time.sleep(.5)
    heard = sum(any(x in c for x in ('Name', 'Number', 'Text')) for c in h.came)
    try: A.RemoveFocusChangedEventHandler(h)
    except Exception: pass
    sp.run(['taskkill', '/T', '/F', '/PID', str(b.pid)], capture_output=True); time.sleep(.6); return heard, who
if sys.argv[1] == 'one':
    name, program = sys.argv[2].split('=', 1); heard, who = once(name, program, sys.argv[3]); print(f'{heard}|{who}'); os._exit(0)
# Each time by a program of its own that has never listened before, as uia.py is: FRESH=1. Otherwise all of it is one program.
fresh = sys.argv[1].endswith('f'); times = int(sys.argv[1].rstrip('f')); moments = ('before', 'at0') if fresh else ('before', 'at0', 'at30', 'at60', 'at100', 'at200', 'later')
def asked(name, program, when):
    if not fresh: return once(name, program, when)
    try: n, _, who = sp.run([sys.executable, '-u', os.path.abspath(__file__), 'one', f'{name}={program}', when], capture_output=True, text=True, encoding='utf-8', errors='replace', timeout=60).stdout.strip().partition('|'); return int(n or 0), who
    except sp.TimeoutExpired: return 0, 'it took more than 60 s'
mine = [x.split('=', 1) for x in sys.argv[2:]]; all = {(name, when): [] for name, _ in mine for when in moments}
if fresh:
    for _ in range(times):
        for name, program in mine:
            for when in moments: all[name, when].append(asked(name, program, when))
for name, program in mine:
    for when in moments:
        got = all[name, when] or [once(name, program, when) for _ in range(times)]; print(f'{name}, listens {when}: heard {" ".join(str(n) for n, _ in got)} of 3 fields; deaf {sum(n == 0 for n, _ in got)} of {len(got)}' + (f'; in front was {[w for _, w in got if "moglobin" not in w and "hrome" not in w][:2]}' if any("moglobin" not in w and "hrome" not in w for _, w in got) else ''), flush=True)
