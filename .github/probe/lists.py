# lists.py OUT PROGRAM...: the open list of seven selects in a real window, photographed at the same places in ours and in Edge: height of the rows, colours, fonts, titles of groups, a long list, a zoomed one.
import hands as g, http.server, os, queue, re, shutil, subprocess as sp, sys, tempfile, threading, time, urllib.parse as U
nap = time.sleep; said = queue.Queue(); out = sys.argv[1]
PAGE = '''<!doctype html><meta charset=utf-8><title>shop</title><style>body { margin: 0; font: 16px/24px Segoe UI, sans-serif } .s { position: absolute } </style>
<select class=s style="left:20px;top:20px"><option>One<option>Two<option disabled>Three, off<option>Four<option>Five with a longer name</select>
<select class=s style="left:260px;top:20px;background:#1b1b1f;color:#eee;border:1px solid #555;font-size:15px;padding:6px"><option>Dark<option>Two<option disabled>Three, off<option>Four</select>
<select class=s style="left:480px;top:20px;font:700 20px Georgia"><option>Large<option>Two<option>Three</select>
<select class=s style="left:680px;top:20px"><optgroup label="Fruit"><option>Apple<option>Pear</optgroup><optgroup label="Trees" disabled><option>Oak<option>Fir</optgroup></select>
<select class=s style="left:850px;top:20px;width:70px"><option>A<option>A much longer one than the field is wide<option style="background:#c33;color:#fff">Red<option style="background:#383;color:#fff">Green</select>
<select class=s style="left:20px;top:420px"></select><select class=s style="left:260px;top:420px;zoom:.8"><option>Zoomed<option>Two<option>Three</select>
<script>for (let i = 1; i < 41; i++) document.querySelectorAll('select')[5].append(new Option('Row ' + i)); const say = () => fetch('/say?inner%20' + innerWidth + '%20' + innerHeight); say(); addEventListener('resize', say); const dark = Object.assign(document.createElement('p'), { innerHTML: '<select><option>a</select><button>b</button><input><select multiple><option>c</select><textarea></textarea><input type=button value=d><select disabled><option>e</select>' }); dark.style.cssText = 'position:absolute;top:700px;color-scheme:dark'; document.body.append(dark); const light = dark.cloneNode(true); light.style.colorScheme = 'light'; light.style.left = '600px'; document.body.append(light); for (const [n, e] of [['dark', dark], ['light', light]]) fetch('/say?system%20' + n + '%20' + encodeURIComponent('AccentColor AccentColorText ActiveText ButtonBorder ButtonFace ButtonText Canvas CanvasText Field FieldText GrayText Highlight HighlightText LinkText Mark MarkText SelectedItem SelectedItemText VisitedText ActiveBorder ActiveCaption AppWorkspace Background ButtonHighlight ButtonShadow CaptionText InactiveBorder InactiveCaption InactiveCaptionText InfoBackground InfoText Menu MenuText Scrollbar ThreeDDarkShadow ThreeDFace ThreeDHighlight ThreeDLightShadow ThreeDShadow Window WindowFrame WindowText -webkit-focus-ring-color -webkit-link -webkit-activelink'.split(' ').map(c => { e.style.color = c; return c + ' ' + getComputedStyle(e).color.replace('rgb', '') }).join(' | '))); dark.style.color = light.style.color = ''; for (const [n, all] of [['dark', dark], ['light', light]]) fetch('/say?colours%20' + n + '%20' + encodeURIComponent([...all.children].map(e => e.localName + ' ' + ['backgroundColor', 'color', 'borderTopColor'].map(k => getComputedStyle(e)[k].replace('rgb', '')).join(' ')).join(' | '))); fetch('/say?colours%20' + encodeURIComponent([...document.querySelectorAll('select')].slice(0, 2).map(e => ['backgroundColor', 'color', 'borderTopColor'].map(k => getComputedStyle(e)[k]).join(' ')).join(' | ') + ' | Field ' + ['Field', 'ButtonFace', 'Canvas'].map(c => { document.body.style.color = c; return getComputedStyle(document.body).color }).join(' '))); document.body.style.color = ''</script>'''
SPOTS = [(60, 31), (300, 38), (530, 36), (715, 31), (870, 31), (55, 431), (290, 430), (20, 712)]
class Web(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        p, _, q = self.path.partition('?'); b = PAGE.encode() if p == '/' else b''
        if p == '/say': said.put(U.unquote(q))
        self.send_response(200); self.send_header('content-type', 'text/html; charset=utf-8'); self.send_header('content-length', str(len(b))); self.end_headers(); self.wfile.write(b)
    def log_message(self, *a): pass
web = http.server.ThreadingHTTPServer(('127.0.0.1', 0), Web); web.daemon_threads = True; threading.Thread(target=web.serve_forever, daemon=True).start(); AT = f'http://127.0.0.1:{web.server_port}/'
END = re.compile(r' [-\u2014] (Hemoglobin.*|Google Chrome|(Personal|Profile 1) - Microsoft.*|Microsoft.*)$'); EACH = g.c.WINFUNCTYPE(g.c.c_int, g.c.c_void_p, g.c.c_void_p)
def wins():
    found, front = [], g.u.GetForegroundWindow()
    def each(w, m):
        k, t = g.c.create_unicode_buffer(100), g.c.create_unicode_buffer(400); g.u.GetClassNameW(w, k, 100); g.u.GetWindowTextW(w, t, 400)
        if g.u.IsWindowVisible(w) and k.value in ('Hemoglobin', 'Chrome_WidgetWin_1') and t.value: found.append([END.sub('', t.value), w == front, *g.frame(w), w])
        return 1
    g.u.EnumWindows(EACH(each), None); return found
def lay(w, x, y, wide, high):
    g.u.ShowWindow(w, 9); o = g.wt.RECT(); g.u.GetWindowRect(w, g.c.byref(o)); r = g.frame(w); g.u.SetWindowPos(w, None, x - r[0] + o.left, y - r[1] + o.top, wide + o.right - o.left - r[2], high + o.bottom - o.top - r[3], 0x14)
def hit(x, y): g.u.SetCursorPos(int(x), int(y)); g.u.mouse_event(1, 0, 0, 0, 0); nap(0.1); g.u.mouse_event(2, 0, 0, 0, 0); nap(0.03); g.u.mouse_event(4, 0, 0, 0, 0)
def heard():
    got = []
    while not said.empty(): got.append(said.get())
    return got
for prog in sys.argv[2:]:
    who = next((x for x in ('chrome', 'edge') if x in prog.lower()), None) or os.path.basename(os.path.dirname(prog)); home = tempfile.mkdtemp(prefix='lists-'); env = {**os.environ, 'LOCALAPPDATA': home}
    p = sp.Popen([prog, f'--user-data-dir={home}/c', '--no-first-run', '--no-default-browser-check', AT] if who in ('chrome', 'edge') else [prog, AT], env=env, stdout=sp.DEVNULL, stderr=sp.DEVNULL)
    for _ in range(80):
        nap(0.25)
        if any(w[0].startswith('shop') for w in wins()): break
    nap(1.5); shop = next((w for w in wins() if w[0].startswith('shop')), None)
    if not shop: print(f'{who}: NO PAGE: {wins()}', flush=True); p.kill(); continue
    lay(shop[6], 60, 40, 1100, 900); g.bring(shop[6]); nap(1); x0, y0, w0, h0 = g.frame(shop[6]); all = heard(); size = [x for x in all if x.startswith('inner')]; [print(who, x, flush=True) for x in all if x.startswith(('colours', 'system'))]
    wide, high = (int(x) for x in size[-1].split()[1:]) if size else (1084, 761); edge = (w0 - wide) // 2; left, top = x0 + edge, y0 + h0 - high - edge
    for i, (x, y) in enumerate(SPOTS):
        hit(left + x, top + y); nap(0.8); g.u.SetCursorPos(left + 5, top + 380); g.u.mouse_event(1, 0, 0, 0, 0); nap(0.4); g.picture(left + max(0, x - 70), top + (0 if y < 300 else y - 420), 330, 420, f'{out}/{who}-{i + 1}.png')
        g.press(0x1B, 1); g.press(0x1B, 0); nap(0.4)
    print(f'{who}: page at {left}, {top}, {wide}x{high}', flush=True); [sp.run(['taskkill', '/F', '/T', '/IM', x], capture_output=True) for x in ('hemo.exe', 'chrome.exe', 'msedge.exe')]; p.wait(); shutil.rmtree(home, ignore_errors=True); nap(1)
