# htmlclip.py next=PROGRAM chrome=PROGRAM [old=PROGRAM] (win4, 2 January 2027): what does `paste` have, and what comes into a field and an editor, when the clipboard has HTML without a text? With real keys. The sets are those of lang's cliptypes.js.
import ctypes, http.server, json, os, subprocess as sp, sys, tempfile, threading, time
sys.stdout.reconfigure(encoding='utf-8'); HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE); import hands as g
P = 28431; WHO = dict(x.split('=', 1) for x in sys.argv[1:]); SAID = {}
SETS = {'text': {'text/plain': 'first'}, 'html': {'text/html': '<b>bold</b>'}, 'both': {'text/plain': 'x', 'text/html': '<i>x</i>'}, 'own': {'application/x-mine': '{"a":1}'}, 'ownhtml': {'application/x-mine': '{"a":2}', 'text/html': '<u>u</u>'}}
PAGE = '''<!doctype html><meta charset=utf-8><title>clip</title><style>textarea, #ed { width: 400px; height: 60px; border: 1px solid; display: block }</style>
<div id=free tabindex=0>nothing selected here</div><textarea id=ta></textarea><div id=ed contenteditable tabindex=0></div><script>
const sets = ''' + json.dumps(list(SETS.values())) + '''; let give = null, heard = []
const short = x => x.replace(/<meta[^>]*>/g, '').replace(/ style="[^"]*"/g, ' style').replace(/\\s+/g, ' ').slice(0, 90)
addEventListener('copy', e => { if (!give) return; heard.push('copy'); for (const k in give) e.clipboardData.setData(k, give[k]); e.preventDefault() })
addEventListener('paste', e => { const d = e.clipboardData; heard.push('paste [' + [...d.types] + '] ' + [...d.types].filter(t => t !== 'Files').map(t => t + '=' + short(d.getData(t))).join(' | ') + ' items ' + [...d.items].map(i => i.kind + ':' + i.type)) })
addEventListener('keydown', e => { if (e.key === 'Escape') { ta.value = ed.innerHTML = ''; heard = []; free.focus() } else if (document.activeElement === free && sets[e.key - 1]) give = sets[e.key - 1] })
addEventListener('keyup', e => { if (e.code === 'KeyV' || e.code === 'KeyC') setTimeout(() => fetch('/said' + location.search, { method: 'POST', body: JSON.stringify([e.code, document.activeElement.id, heard.splice(0), ta.value, short(ed.innerHTML)]) }), 250) })
onload = () => free.focus()
</script>'''
class Site(http.server.BaseHTTPRequestHandler):
    def log_message(self, *a): pass
    def answer(self, body): self.send_response(200); self.send_header('Content-Type', 'text/html; charset=utf-8'); self.send_header('Content-Length', str(len(body))); self.end_headers(); self.wfile.write(body)
    def do_GET(self): self.answer(PAGE.encode())
    def do_POST(self): SAID.setdefault(self.path.partition('?')[2], []).append(json.loads(self.rfile.read(int(self.headers['Content-Length'])))); self.answer(b'')
threading.Thread(target=http.server.ThreadingHTTPServer(('127.0.0.1', P), Site).serve_forever, daemon=True).start()
ours_all, pids = g.all_ours, {}
def windows_of(kind):
    found = []; Each = ctypes.WINFUNCTYPE(ctypes.c_int, ctypes.c_void_p, ctypes.c_void_p)
    def each(w, _):
        k = ctypes.create_unicode_buffer(60); g.u.GetClassNameW(w, k, 60)
        if k.value == kind and g.u.IsWindowVisible(w):
            t = ctypes.create_unicode_buffer(400); g.u.GetWindowTextW(w, t, 400)
            if t.value: found.append(w)
        return 1
    g.u.EnumWindows(Each(each), None); return found
WINDOW = {}
def use(who):
    # The Alt key with which Windows lets another window come to the front opens Chrome's menu, and the click puts it away again.
    w = WINDOW[who]; g.all_ours = lambda: [w]
    if g.u.GetForegroundWindow() != w: g.bring(w); time.sleep(.3)
    r = g.frame(w); g.u.SetCursorPos(r[0] + r[2] // 2, r[1] + r[3] - 60); time.sleep(.05)
    for _ in range(2): g.u.mouse_event(2, 0, 0, 0, 0); g.u.mouse_event(4, 0, 0, 0, 0); time.sleep(.7)
def ps(line): r = sp.run(['powershell', '-NoProfile', '-STA', '-Command', 'Add-Type -AssemblyName System.Windows.Forms, System.Drawing; ' + line], capture_output=True, text=True, encoding='utf-8', errors='replace'); return (r.stdout + r.stderr).strip()
def formats(): return ps('($d = [Windows.Forms.Clipboard]::GetDataObject()) -and $false | Out-Null; ($d.GetFormats($false) | Where-Object { $_ -notmatch "Chromium|Locale|^System\\." }) -join ", "')
def press(who, key):
    n = len(SAID.get(who, [])); g.key(key)
    for _ in range(30):
        time.sleep(.1)
        if len(SAID.get(who, [])) > n: return SAID[who][-1]
    return ['?', '?', ['the page heard no key'], '', '']
def pasted(who):
    use(who); g.key('esc'); time.sleep(.2); out = []
    for at in 'page', 'field', 'editor':
        _, where, heard, field, editor = press(who, 'C-v'); out.append(f'{at}: {"; ".join(heard) or "NOTHING HEARD"}' + (f' -> "{field}"' if at == 'field' else f' -> {editor or "empty"}' if at == 'editor' else '')); g.key('tab'); time.sleep(.2)
    return out
def copied(who, n): use(who); g.key('esc'); time.sleep(.2); g.key(str(n + 1)); time.sleep(.1); return press(who, 'C-c')[2]
def show(case, results):
    first = next(iter(results.values())); same = all(x == first for x in results.values()); print(f'--- {case}: ' + ('ALL THE SAME' if same else 'DIFFERENT'))
    for who, x in results.items():
        if same and who != next(iter(results)): continue
        for line in x: print(f'    {who:6} {line}')
    sys.stdout.flush()
NAMES = [w for w in ('chrome', os.environ.get('OURS', 'next')) if w in WHO]
for who in NAMES:
    home = tempfile.mkdtemp(); before = windows_of('Hemoglobin') + windows_of('Chrome_WidgetWin_1'); at = f'http://127.0.0.1:{P}/clip?{who}'
    sp.Popen([WHO[who], *(['--user-data-dir=' + home, '--no-first-run', '--no-default-browser-check'] if who == 'chrome' else []), at], env=None if who == 'chrome' else {**os.environ, 'LOCALAPPDATA': home}, stderr=sp.DEVNULL)
    for _ in range(80):
        new = [w for w in windows_of('Hemoglobin') + windows_of('Chrome_WidgetWin_1') if w not in before]
        if new: break
        time.sleep(.25)
    time.sleep(5); WINDOW[who] = new[0]; use(who)
print('=== each in itself')
for n, name in enumerate(SETS):
    got = {}
    for who in NAMES: ps("[Windows.Forms.Clipboard]::SetText('BEFORE')"); heard = copied(who, n); got[who] = [f'copied: {"; ".join(heard) or "nothing"}; Windows has {formats()}', *pasted(who)]
    show(name, got)
print('=== from one into the other')
for n, name in enumerate(SETS):
    for a in NAMES:
        ps("[Windows.Forms.Clipboard]::SetText('BEFORE')"); copied(a, n); show(f'{name}, copied in {a}', {b: pasted(b) for b in NAMES})
print('=== from other programs')
HTML = "$h = '<b>bold</b>'; $b = '<html><body><!--StartFragment-->'; $e = '<!--EndFragment--></body></html>'; $x = 'Version:0.9' + \"`r`n\" + ('StartHTML:{0:D10}' -f 105) + \"`r`n\" + ('EndHTML:{0:D10}' -f (105 + $b.Length + $h.Length + $e.Length)) + \"`r`n\" + ('StartFragment:{0:D10}' -f (105 + $b.Length)) + \"`r`n\" + ('EndFragment:{0:D10}' -f (105 + $b.Length + $h.Length)) + \"`r`n\" + $b + $h + $e; $d = New-Object Windows.Forms.DataObject; "
PICTURE = "$p = New-Object Drawing.Bitmap 8, 8; $g = [Drawing.Graphics]::FromImage($p); $g.Clear([Drawing.Color]::Red); $g.Dispose(); $d.SetImage($p); "
PUT = '[Windows.Forms.Clipboard]::SetDataObject($d, $true)'
for name, line in {'html alone': HTML + "$d.SetData('HTML Format', $x); " + PUT, 'html and a picture, as "Copy image" of a browser': HTML.replace("'<b>bold</b>'", "'<img src=\"http://127.0.0.1:%d/red.png\">'" % P) + "$d.SetData('HTML Format', $x); " + PICTURE + PUT, 'a picture alone': '$d = New-Object Windows.Forms.DataObject; ' + PICTURE + PUT, 'html and a text': HTML + "$d.SetData('HTML Format', $x); $d.SetText('bold'); " + PUT}.items():
    wrong = ps(line); print(f'  ({name}: Windows has {formats()}{"; " + wrong[:200] if wrong else ""})'); show(name, {who: pasted(who) for who in NAMES})
for who in NAMES: use(who); r = g.frame(WINDOW[who]); g.picture(*r, f'out/{who}.png')
for f in 'hemo.exe', 'chrome.exe': sp.run(['taskkill', '/F', '/IM', f], capture_output=True)
