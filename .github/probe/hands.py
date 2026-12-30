# hands.py: what g.py is for GNOME, for Windows: a person's hands, and eyes that see the screen. table.py (fresh's, made for Windows by take-table.py) asks for the same words. Python 3 as it is, no packages.
import ctypes as c, re, struct, time, zlib
from ctypes import wintypes as wt
u, gd, dwm = c.WinDLL('user32', use_last_error=True), c.WinDLL('gdi32'), c.WinDLL('dwmapi')
u.SetProcessDpiAwarenessContext.argtypes = [c.c_void_p]; u.SetProcessDpiAwarenessContext(c.c_void_p(-4))
for f, r, a in (('GetDC', c.c_void_p, [c.c_void_p]), ('ReleaseDC', c.c_int, [c.c_void_p, c.c_void_p]), ('SetWindowPos', c.c_int, [c.c_void_p, c.c_void_p, c.c_int, c.c_int, c.c_int, c.c_int, c.c_uint]), ('ShowWindow', c.c_int, [c.c_void_p, c.c_int]),
                ('SetForegroundWindow', c.c_int, [c.c_void_p]), ('GetWindowRect', c.c_int, [c.c_void_p, c.c_void_p]), ('IsWindowVisible', c.c_int, [c.c_void_p]), ('GetClassNameW', c.c_int, [c.c_void_p, c.c_wchar_p, c.c_int]), ('GetWindowTextW', c.c_int, [c.c_void_p, c.c_wchar_p, c.c_int]), ('IsZoomed', c.c_int, [c.c_void_p])):
    g = getattr(u, f); g.restype, g.argtypes = r, a
dwm.DwmGetWindowAttribute.argtypes = [c.c_void_p, c.c_uint, c.c_void_p, c.c_uint]
for f, r, a in (('CreateCompatibleDC', c.c_void_p, [c.c_void_p]), ('CreateCompatibleBitmap', c.c_void_p, [c.c_void_p, c.c_int, c.c_int]), ('SelectObject', c.c_void_p, [c.c_void_p, c.c_void_p]), ('BitBlt', c.c_int, [c.c_void_p, c.c_int, c.c_int, c.c_int, c.c_int, c.c_void_p, c.c_int, c.c_int, c.c_uint]),
                ('GetDIBits', c.c_int, [c.c_void_p, c.c_void_p, c.c_uint, c.c_uint, c.c_void_p, c.c_void_p, c.c_uint]), ('DeleteObject', c.c_int, [c.c_void_p]), ('DeleteDC', c.c_int, [c.c_void_p])):
    g = getattr(gd, f); g.restype, g.argtypes = r, a
MODS = {'C': 0x11, 'S': 0x10, 'A': 0x12, 'Super': 0x5B}; READY = 'ready'
NAMES = {'enter': 13, 'esc': 27, 'tab': 9, 'space': 32, ' ': 32, 'left': 0x25, 'up': 0x26, 'right': 0x27, 'down': 0x28, 'home': 0x24, 'end': 0x23, '.': 0xBE, ';': 0xBA, '/': 0xBF, '=': 0xBB, ',': 0xBC, '-': 0xBD, **{f'f{i}': 0x6F + i for i in range(1, 13)}}
FAR = {0x23, 0x24, 0x25, 0x26, 0x27, 0x28, 0x5B}
def press(vk, on): u.keybd_event(vk, u.MapVirtualKeyW(vk, 0), (1 if vk in FAR else 0) | (0 if on else 2), 0)
def key(name):
    held, k = (name.split('-')[:-1], name.split('-')[-1]) if len(name) > 1 else ([], name)
    for h in held: press(MODS[h], 1)
    vk = NAMES.get(k) or ord(k.upper()); press(vk, 1); time.sleep(0.015); press(vk, 0)
    for h in reversed(held): press(MODS[h], 0)
    time.sleep(0.015)

class Info(c.Structure): _fields_ = [('kind', wt.UINT), ('id', wt.UINT), ('frame', wt.UINT), ('flags', wt.UINT), ('device', c.c_void_p), ('window', c.c_void_p), ('at', wt.POINT), ('fine', wt.POINT), ('raw', wt.POINT), ('fine_raw', wt.POINT), ('time', wt.DWORD), ('history', wt.UINT), ('data', c.c_int), ('keys', wt.DWORD), ('count', c.c_uint64), ('change', c.c_int)]
class Touch(c.Structure): _fields_ = [('info', Info), ('flags', wt.UINT), ('mask', wt.UINT), ('contact', wt.RECT), ('contact_raw', wt.RECT), ('turned', wt.UINT), ('pressure', wt.UINT)]
at = None
def touch(what, x=0, y=0):
    global at
    if at is None and what != 'down': return
    if what == 'down' and not getattr(touch, 'begun', 0): touch.begun = u.InitializeTouchInjection(1, 1)
    x, y = (at if what == 'up' else (int(x), int(y))); at = None if what == 'up' else (x, y)
    t = Touch(); t.info.kind = 2; t.info.flags = {'down': 0x10006, 'move': 0x20006, 'up': 0x40000}[what]; t.info.at = wt.POINT(x, y); t.mask = 7; t.contact = wt.RECT(x - 2, y - 2, x + 2, y + 2); t.turned = 90; t.pressure = 32000
    if not u.InjectTouchInput(1, c.byref(t)): print('  (no finger:', c.get_last_error(), ')', flush=True)

def ev(js):
    m = re.match(r'desk\.([\w.]+)\((.*)\)$', js)
    if m:
        name, a = m[1], [x.strip() for x in m[2].split(',')]; n = lambda i: float(a[i])
        if name == 'to': u.SetCursorPos(int(n(0)), int(n(1))); u.mouse_event(1, 0, 0, 0, 0)
        elif name == 'button': u.mouse_event({1: (4, 2), 2: (64, 32), 3: (16, 8)}[int(n(0))][int(n(1))], 0, 0, 0, 0)
        elif name == 'click': u.mouse_event(0x800, 0, 0, -120 if int(n(0)) else 120, 0)
        elif name == 'key': press(int(n(0)), int(n(1)))
        elif name == 'finger':
            if n(0): u.mouse_event(0x800, 0, 0, -round(n(0) * 1.2), 0)
        elif name == 'touch': touch('down', n(1), n(2))
        elif name == 't.notify_touch_motion': touch('move', eval(a[-2]), eval(a[-1]))
        elif name == 'lift': touch('up')
        else: raise ValueError(js)
    elif 'get_workspace_by_index(1)' in js: key('Super-C-d')
    elif 'get_workspace_by_index(0)' in js: key('Super-C-f4')
    elif js != READY: raise ValueError(js[:80])
    return 1

SCREEN = lambda: (u.GetSystemMetrics(0), u.GetSystemMetrics(1))
def ours():
    found = []; Each = c.WINFUNCTYPE(c.c_int, c.c_void_p, c.c_void_p)
    def each(w, _):
        k = c.create_unicode_buffer(60); u.GetClassNameW(w, k, 60)
        if k.value == 'Hemoglobin' and u.IsWindowVisible(w):
            t = c.create_unicode_buffer(200); u.GetWindowTextW(w, t, 200)
            if t.value: found.append(w)
        return 1
    u.EnumWindows(Each(each), None); return found[0] if found else None
def frame(w): r = wt.RECT(); dwm.DwmGetWindowAttribute(w, 9, c.byref(r), 16); return [r.left, r.top, r.right - r.left, r.bottom - r.top]
def js(code, pid=0):
    w = ours()
    if not w: return None
    r = frame(w)
    for part in code.split(';'):
        part = part.strip()
        if part.startswith('w.move_resize_frame'):
            x, y, a, b = [int(v) for v in re.findall(r'\d+', part)]
            if u.IsZoomed(w): u.ShowWindow(w, 9)
            o = wt.RECT(); u.GetWindowRect(w, c.byref(o)); r = frame(w); left, top = r[0] - o.left, r[1] - o.top; u.SetWindowPos(w, None, x - left, y - top, a + (o.right - o.left - r[2]), b + (o.bottom - o.top - r[3]), 0x14)
        elif part.startswith('w.activate'): press(0x12, 1); u.SetForegroundWindow(w); press(0x12, 0)
        elif part in ('w.minimize()', 'w.unminimize()', 'w.maximize(3)', 'w.unmaximize(3)'): u.ShowWindow(w, {'w.minimize()': 6, 'w.maximize(3)': 3}.get(part, 9))
    is_full = tuple(r) == (0, 0, *SCREEN())
    return is_full if 'return w.is_fullscreen()' in code else [*r, is_full] if 'get_frame_rect' in code else 1
def scales(want): u.SystemParametersInfoW(0x9F, {1: 0, 1.25: 1, 1.5: 2}[want[0]], None, 1)

def picture(x, y, w, h, file):
    s = u.GetDC(None); d = gd.CreateCompatibleDC(s); b = gd.CreateCompatibleBitmap(s, w, h); old = gd.SelectObject(d, b); gd.BitBlt(d, 0, 0, w, h, s, x, y, 0xCC0020); gd.SelectObject(d, old)
    p = c.create_string_buffer(w * h * 4); gd.GetDIBits(d, b, 0, h, p, c.create_string_buffer(struct.pack('<IiiHHIIiiII', 40, w, -h, 1, 32, 0, 0, 0, 0, 0, 0)), 0); gd.DeleteObject(b); gd.DeleteDC(d); u.ReleaseDC(None, s)
    q = bytearray(p.raw); q[0::4], q[2::4], q[3::4] = q[2::4], q[0::4], b'\xff' * (w * h); chunk = lambda k, v: struct.pack('>I', len(v)) + k + v + struct.pack('>I', zlib.crc32(k + v))
    open(file, 'wb').write(b'\x89PNG\r\n\x1a\n' + chunk(b'IHDR', struct.pack('>IIBBBBB', w, h, 8, 6, 0, 0, 0)) + chunk(b'IDAT', zlib.compress(b''.join(b'\0' + q[i * w * 4:(i + 1) * w * 4] for i in range(h)), 1)) + chunk(b'IEND', b''))
    return w, h, w * 4, 4, bytes(q), file

def paper(n=30):
    """A PDF of so many sheets."""
    out = [b'<</Type/Catalog/Pages 2 0 R>>', b'<</Type/Pages/Kids[' + b' '.join(b'%d 0 R' % (4 + 2 * i) for i in range(n)) + b']/Count %d>>' % n, b'<</Type/Font/Subtype/Type1/BaseFont/Helvetica>>']
    for i in range(n):
        t = b'BT /F1 30 Tf 60 700 Td (Sheet %d) Tj ET %.1f .7 .9 rg 60 200 400 300 re f' % (i + 1, i % 9 / 10); out += [b'<</Type/Page/Parent 2 0 R/MediaBox[0 0 595 842]/Contents %d 0 R/Resources<</Font<</F1 3 0 R>>>>>>' % (5 + 2 * i), b'<</Length %d>>stream\n%s\nendstream' % (len(t), t)]
    b = b'%PDF-1.4\n'; places = []
    for i, x in enumerate(out): places.append(len(b)); b += b'%d 0 obj%s\nendobj\n' % (i + 1, x)
    return b + b'xref\n0 %d\n0000000000 65535 f \n' % (len(out) + 1) + b''.join(b'%010d 00000 n \n' % p for p in places) + b'trailer<</Size %d/Root 1 0 R>>\nstartxref\n%d\n%%%%EOF' % (len(out) + 1, len(b))
