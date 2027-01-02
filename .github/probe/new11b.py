# new11b.py old=PROGRAM next=PROGRAM chrome=PROGRAM (win4, 2 January 2027), with real keys and a real mouse. Parts (ONLY=...):
# day: tabs of 0.11, then the older version over the same profile, with nothing opened or two tabs of its own, then 0.11 again: who is there, what lies in the profile (fresh-aside)?
# area: lines typed and pasted into text areas whose style says normal, nowrap or pre-line, and what Ctrl+A, Ctrl+C gives to other programs (px-area). three: three clicks in a paragraph of an editor, then a word (lang-beside).
import ctypes, glob, http.server, json, os, subprocess as sp, sys, tempfile, threading, time, urllib.parse
sys.stdout.reconfigure(encoding='utf-8'); HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE); import hands as g
P = 28411; WHO = dict(x.split('=', 1) for x in sys.argv[1:]); ONLY = (os.environ.get('ONLY') or 'area three day').split()
AREA = '''<!doctype html><title>area</title><style>body { margin: 0 } textarea { display: block; margin: 0; padding: 0; border: 0; outline: 1px solid; width: 400px; height: 150px; font: 20px/30px Consolas }</style>
<textarea id=a autofocus style="white-space: normal"></textarea><textarea id=b style="white-space: nowrap"></textarea><textarea id=c style="white-space: pre-line"></textarea>
<script>oninput = () => document.title = JSON.stringify([a, b, c].map(x => [x.value, x.scrollHeight / 30])); onload = onresize = () => document.title = 'area ' + innerHeight</script>'''
THREE = '''<!doctype html><title>x</title><style>body { margin: 0 } p { margin: 0; font: 40px/100px Arial }</style><div id=e contenteditable><p>One here</p><p>Two here</p><p>Three here</p></div>
<script>const say = () => document.title = innerHeight + ' ' + e.innerHTML + ' | ' + getSelection(); document.onselectionchange = say; oninput = say; onload = onresize = say</script>'''
class Site(http.server.BaseHTTPRequestHandler):
    def log_message(self, *a): pass
    def do_GET(self):
        p, _, q = self.path.partition('?'); body = {'/area': AREA, '/three': THREE}.get(p, f'<!doctype html><title>Page {q}</title><h1>Page {q}</h1><textarea name=words autofocus></textarea><script>const t = document.title; setInterval(() => document.title = t + (document.querySelector("textarea").value ? " [" + document.querySelector("textarea").value + "]" : ""), 200)</script>').encode()
        self.send_response(200); self.send_header('Content-Type', 'text/html; charset=utf-8'); self.send_header('Content-Length', str(len(body))); self.end_headers(); self.wfile.write(body)
threading.Thread(target=http.server.ThreadingHTTPServer(('127.0.0.1', P), Site).serve_forever, daemon=True).start()
ours_all = g.all_ours
def windows_of(kind):
    found = []; Each = ctypes.WINFUNCTYPE(ctypes.c_int, ctypes.c_void_p, ctypes.c_void_p)
    def each(w, _):
        k = ctypes.create_unicode_buffer(60); g.u.GetClassNameW(w, k, 60)
        if k.value == kind and g.u.IsWindowVisible(w):
            t = ctypes.create_unicode_buffer(400); g.u.GetWindowTextW(w, t, 400)
            if t.value: found.append(w)
        return 1
    g.u.EnumWindows(Each(each), None); return found
def title():
    w = g.ours(); t = ctypes.create_unicode_buffer(900); w and g.u.GetWindowTextW(w, t, 900); return t.value.rpartition(' — ')[0] or t.value.rpartition(' - ')[0] or t.value
def write(text):
    for ch in text:
        k = ctypes.windll.user32.VkKeyScanW(ord(ch)); vk, shift = k & 0xFF, k & 0x100
        if shift: g.press(0x10, 1)
        g.press(vk, 1); time.sleep(.012); g.press(vk, 0)
        if shift: g.press(0x10, 0)
        time.sleep(.01)
def go(a): g.key('C-l'); time.sleep(.3); write(a); g.key('enter'); time.sleep(1.4)
def ps(line): return sp.run(['powershell', '-NoProfile', '-Command', line], capture_output=True, text=True, encoding='utf-8', errors='replace').stdout
N = 0
def still(name):
    global N; N += 1; w = g.ours()
    if w: r = g.frame(w); g.picture(*r, f'out/{N:02}-{name}.png')
def begins(who, home, *more):
    g.all_ours = ours_all if who != 'chrome' else lambda: windows_of('Chrome_WidgetWin_1')
    b = sp.Popen([WHO[who], *(['--user-data-dir=' + home, '--no-first-run', '--no-default-browser-check'] if who == 'chrome' else []), *more], env={**os.environ, 'LOCALAPPDATA': home} if who != 'chrome' else None, stderr=open('out/stderr.txt', 'ab'))
    for _ in range(60):
        if g.ours(): break
        time.sleep(.25)
    time.sleep(3 if who != 'chrome' else 5); w = g.ours(); w and g.bring(w); return b
def ends(b, who):
    if who == 'chrome': sp.run(['taskkill', '/T', '/F', '/PID', str(b.pid)], capture_output=True); time.sleep(1); return 'ended'
    g.key('C-S-q')
    try: return f'exit {b.wait(15)}'
    except sp.TimeoutExpired: still('wont-quit'); sp.run(['taskkill', '/T', '/F', '/PID', str(b.pid)], capture_output=True); time.sleep(1); return 'DID NOT QUIT'
def tabs():
    """The titles of all tabs, by Ctrl+Tab until the first one is there again."""
    got = []
    for _ in range(12):
        t = title()
        if got and t == got[0]: break
        got.append(t); g.key('C-tab'); time.sleep(.45)
    return got
def kept(home): return ', '.join(f'{os.path.basename(f)} {os.path.getsize(f)}' for f in sorted(glob.glob(home + r'\Hemoglobin\Profiles\default\tabs*'))) or 'none'

if 'area' in ONLY:
    print('=== area: typed "one", Enter, "two  three", Enter, pasted "four CRLF five"; value and visible lines of normal, nowrap, pre-line')
    for who in 'chrome', 'old', 'next':
        if who not in WHO: continue
        b = begins(who, tempfile.mkdtemp(), f'http://127.0.0.1:{P}/area'); ps('Set-Clipboard -Value "four`r`nfive"')
        # Chrome leaves the keyboard with its address at first. The page says how high it is.
        r = g.frame(g.ours()); high = int((title().split() or ['0'])[-1]) if title()[-1:].isdigit() else 0; g.u.SetCursorPos(r[0] + 200, r[1] + r[3] - high + 75); time.sleep(.1); g.u.mouse_event(2, 0, 0, 0, 0); g.u.mouse_event(4, 0, 0, 0, 0); time.sleep(.4); print(f'  {who:6} begins in {title()[:40]}')
        for k in range(3):
            if k: g.key('tab'); time.sleep(.2)
            write('one'); g.key('enter'); write('two  three'); g.key('enter'); g.key('C-v'); time.sleep(.4)
        t = title(); still(f'area-{who}'); g.key('C-a'); time.sleep(.2); g.key('C-c'); time.sleep(.5); out = ps('$t = Get-Clipboard -Raw; ($t -replace "`r", "<CR>") -replace "`n", "<LF>"').strip()
        # The way back into the first one, in the middle of its second line.
        g.key('S-tab'); g.key('S-tab'); time.sleep(.3); g.key('C-home'); g.key('down'); g.key('end'); write('!'); time.sleep(.4); t2 = title()
        print(f'  {who:6} {t}\n         to other programs: {out}\n         Ctrl+Home, Down, End, "!": {t2[:60]}', flush=True); ends(b, who)
if 'three' in ONLY:
    print('=== three: three clicks in the second paragraph, then "new"; then Ctrl+B over the third by three clicks')
    for who in 'chrome', 'old', 'next':
        if who not in WHO: continue
        b = begins(who, tempfile.mkdtemp(), f'http://127.0.0.1:{P}/three'); r = g.frame(g.ours()); high = int((title().split() or ['0'])[0]) if title()[:1].isdigit() else 0
        def clicks(x, y, n):
            g.u.SetCursorPos(r[0] + x, r[1] + r[3] - high + y); g.u.mouse_event(1, 0, 0, 0, 0); time.sleep(.2)
            for _ in range(n): g.u.mouse_event(2, 0, 0, 0, 0); time.sleep(.02); g.u.mouse_event(4, 0, 0, 0, 0); time.sleep(.07)
            time.sleep(.6)
        print(f'  {who:6} begins: {title()}'); clicks(60, 150, 3); print(f'         chosen: {title()}'); write('new'); time.sleep(.4); print(f'         typed:  {title()}')
        clicks(60, 250, 3); g.key('C-b'); time.sleep(.5); print(f'         Ctrl+B: {title()}'); clicks(60, 50, 2); print(f'         two clicks in the first: {title()}', flush=True); still(f'three-{who}'); ends(b, who)
if 'day' in ONLY and 'old' in WHO:
    for automatic in False, True:
        for since in 0, 2:
            home = tempfile.mkdtemp(); own = home + r'\Hemoglobin\Profiles\default'; os.makedirs(own, exist_ok=True)
            if automatic: open(own + r'\reopens', 'w', newline='').write('on\n')
            print(f'=== day: "Open my last tabs" {"on" if automatic else "off"}, {since or "no"} tabs in the older version')
            b = begins('next', home, f'http://127.0.0.1:{P}/page?1')
            for n in 2, 3: g.key('C-t'); time.sleep(.5); go(f'127.0.0.1:{P}/page?{n}')
            write('words of mine'); time.sleep(7); print(f'  0.11: {tabs()}; {ends(b, "next")}; {kept(home)}')
            b = begins('old', home); still(f'old-{automatic}-{since}'); print(f'  the older one begins: {tabs()}; {kept(home)}')
            for n in range(since):
                if n or 'Page' in title(): g.key('C-t'); time.sleep(.5)
                go(f'127.0.0.1:{P}/page?since{n}')
            if since: time.sleep(6)
            print(f'  and has {tabs()}; {ends(b, "old")}; {kept(home)}')
            b = begins('next', home); still(f'back-{automatic}-{since}'); print(f'  0.11 again: {tabs()}; {kept(home)}')
            if not (automatic and since): g.key('C-l'); time.sleep(.3); g.key('down'); time.sleep(.3); still(f'offer-{automatic}-{since}'); g.key('enter'); time.sleep(2.5); print(f'  Down and Enter: {tabs()}')
            for _ in range(3 if since else 0): g.key('C-S-t'); time.sleep(1.3)
            if since: print(f'  Ctrl+Shift+T, three times: {tabs()}')
            time.sleep(6); print(f'  {ends(b, "next")}; {kept(home)}'); b = begins('next', home); print(f'  the next day: {tabs()}; {ends(b, "next")}; {kept(home)}', flush=True)
