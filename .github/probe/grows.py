from beside import *
import io, math, wave
from ctypes import wintypes as wt
class Counters(ctypes.Structure): _fields_ = [('size', wt.DWORD), ('faults', wt.DWORD)] + [(n, ctypes.c_size_t) for n in 'peak work a b c d page peak_page private'.split()]
k32 = ctypes.WinDLL('kernel32'); k32.OpenProcess.restype = ctypes.c_void_p; k32.K32GetProcessMemoryInfo.argtypes = [ctypes.c_void_p, ctypes.c_void_p, wt.DWORD]; k32.GetProcessHandleCount.argtypes = [ctypes.c_void_p, ctypes.c_void_p]
def mem(pid): h = k32.OpenProcess(0x1410, False, pid); c = Counters(); c.size = ctypes.sizeof(c); k32.K32GetProcessMemoryInfo(h, ctypes.byref(c), c.size); n = wt.DWORD(); k32.GetProcessHandleCount(h, ctypes.byref(n)); k32.CloseHandle(ctypes.c_void_p(h)); return c.private / 1048576, n.value
t = io.BytesIO(); w = wave.open(t, 'wb'); w.setnchannels(1); w.setsampwidth(2); w.setframerate(8000); w.writeframes(b''.join(int(9000 * math.sin(k / 3)).to_bytes(2, 'little', signed=True) for k in range(8000))); w.close()
T = 'text/html; charset=utf-8'; parts = ''.join(f'<img src=/i.svg?{k}>' for k in range(20))
State.files = {'/plain': (T, b'<!doctype html><title>plain</title><p>Plain</p><a href=/other>on</a>'), '/other': (T, b'<!doctype html><title>other</title><p>Other</p>'), '/many': (T, f'<!doctype html><title>many</title>{parts}'.encode()), '/i.svg': ('image/svg+xml', b'<svg xmlns="http://www.w3.org/2000/svg" width="9" height="9"><path d="M0 0h9v9z"/></svg>'), '/tone.wav': ('audio/wav', t.getvalue()), '/file.bin': ('application/octet-stream', b'x' * 5000, ('Content-Disposition', 'attachment; filename="file.bin"')), '/frames': (T, b'<!doctype html><title>frames</title><iframe src=http://localhost:28451/plain></iframe><iframe src=/other></iframe>')}
PAGE = '<!doctype html><meta charset=utf-8><title>x</title><style>body { margin: 0; height: 4000px; font: 20px Arial }</style><p>Words of a page</p><textarea id=t></textarea>'
A = f'http://127.0.0.1:{P}'; only = (os.environ.get('ONLY') or '').split()
if 'nocache' in only: only.remove('nocache'); os.environ['BLOOD_RT_NOCACHE'] = '1'; print('without the cache of the memory of Blood')
for who, b in browsers(PAGE):
    if who not in ('next', 'old'): continue
    b.click(500, 400); SLEEP = time.sleep
    def go(a): g.key('C-l'); SLEEP(.15); write(a); g.key('enter')
    def tab(a=f'127.0.0.1:{P}/plain'): g.key('C-t'); SLEEP(.3); go(a); SLEEP(.7); g.key('C-w'); SLEEP(.35)
    def js(x, wait=.1): b.ask(x); SLEEP(wait)
    def private(): g.key('C-S-n'); SLEEP(1.3); g.press(0x12, 1); g.press(0x73, 1); g.press(0x73, 0); g.press(0x12, 0); SLEEP(.8); g.bring(b.w); SLEEP(.2)
    THINGS = {
        'nothing': lambda: SLEEP(.5), 'tab': tab, 'tab, 20 pictures': lambda: tab(f'127.0.0.1:{P}/many'), 'tab, two frames': lambda: tab(f'127.0.0.1:{P}/frames'),
        'a window by a script': lambda: js(f"(async () => {{ const w = open('{A}/plain', '_blank', 'width=300,height=200'); await new Promise(r => setTimeout(r, 700)); w?.close() }})()", .5),
        'a private window': private, 'full screen': lambda: (g.key('f11'), SLEEP(.6), g.key('f11'), SLEEP(.6)), 'Settings': lambda: (g.key('C-,'), SLEEP(.9), g.key('C-w'), SLEEP(.4)),
        'a download': lambda: js("(() => { const a = document.createElement('a'); a.href = '/file.bin'; a.click() })()", .7), 'sound': lambda: js("new Promise(r => { const a = new Audio('/tone.wav?' + Math.random()); a.onended = r; a.onerror = r; a.play().catch(r); setTimeout(r, 1500) })", .2),
        '50 requests': lambda: js("Promise.all([...Array(50)].map((_, k) => fetch('/i.svg?' + Math.random()).then(r => r.text()))).then(() => 1)"), '100 cookies': lambda: js("for (let k = 0; k < 100; k++) document.cookie = 'a' + k % 20 + '=' + Math.random(); 1"),
        '100 addresses in the history': lambda: js("for (let k = 0; k < 100; k++) history.replaceState(0, '', '?next&' + k); 1"), '100 in localStorage': lambda: js("for (let k = 0; k < 100; k++) localStorage['a' + k % 20] = Math.random(); 1"), 'new titles': lambda: js("(async () => { for (let k = 0; k < 20; k++) { document.title = 'beside ' + k; await new Promise(r => setTimeout(r, 15)) } })()"),
        'keys': lambda: write('abcdefghij'), 'the wheel': lambda: ([(u.mouse_event(0x800, 0, 0, d, 0), SLEEP(.02)) for d in [-120] * 6 + [120] * 6], SLEEP(.3)), 'the mouse': lambda: [b.at(100 + k * 13 % 700, 100 + k * 7 % 300) for k in range(40)], 'a menu': lambda: (b.click(500, 300, 1, RIGHT), g.key('esc'), SLEEP(.3)), 'another program in front': lambda: (u.ShowWindow(b.w, 6), SLEEP(.5), u.ShowWindow(b.w, 9), SLEEP(.5)),
    }
    for k in range(12): tab()
    for name, do in THINGS.items():
        if only and not any(o in name for o in only): continue
        SLEEP(1.5); at, handles = mem(b.pid); line = []
        for _ in range(3):
            for _ in range(20): do()
            SLEEP(1.2); now, h2 = mem(b.pid); line.append(now - at); at = now
        print(f'  {name}: {at:.1f} MB, each twenty {" ".join(f"{x:+.2f}" for x in line)}, the last forty {(line[1] + line[2]) * 1024 / 40:.1f} KB each, handles {h2 - handles:+d}', flush=True)
