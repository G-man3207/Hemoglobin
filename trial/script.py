# editors.py: read by monkey.py (SCRIPT=): documents made at random in an editor of the page (contenteditable), most of them ending in a list or a quotation. Somebody selects all of it, or from the second block on, or up to the last but one, and deletes, types, presses Enter or cuts, with real keys.
# Says what the editor holds then: first this browser, then Chrome if it is installed, with the same documents. kit/editors-cmp.py puts them side by side.
KEYS |= {'f8': 66, 'f9': 67, 'del': 111}
make = random.Random(seed * 1000 + 11); COUNT = 260
def some(n): return ' '.join(make.choice(WORDS) for _ in range(make.randint(1, n)))
def block(depth=0):
    k = make.choice(['p', 'p', 'p', 'h1', 'h2', 'bold', 'br', 'empty', 'div', 'pre', *['ul', 'ol', 'quote'] * (2 if depth < 2 else 0)])
    return {'p': lambda: f'<p>{some(3)}</p>', 'h1': lambda: f'<h1>{some(2)}</h1>', 'h2': lambda: f'<h2>{some(2)}</h2>', 'bold': lambda: f'<p>{some(1)} <b>{some(2)}</b></p>', 'br': lambda: f'<p>{some(1)}<br>{some(1)}</p>', 'empty': lambda: '<p><br></p>', 'div': lambda: f'<div>{some(2)}</div>',
        'pre': lambda: f'<pre>{some(2)}</pre>', 'ul': lambda: listed('ul', depth), 'ol': lambda: listed('ol', depth), 'quote': lambda: '<blockquote>' + ''.join(block(depth + 2) for _ in range(make.randint(1, 2))) + '</blockquote>'}[k]()
def listed(tag, depth): return f'<{tag}>' + ''.join(f'<li>{make.choice([some(2), some(2), some(1) + " <b>" + some(1) + "</b>", "<br>", "<p>" + some(2) + "</p>"])}{listed(make.choice(["ul", "ol"]), depth + 1) if depth < 1 and make.random() < .2 else ""}</li>' for _ in range(make.randint(1, 3))) + f'</{tag}>'
def whole():
    all_ = [block() for _ in range(make.randint(1, 4))]
    if make.random() < .7: all_.append(listed(make.choice(['ul', 'ol']), 0) if make.random() < .65 else '<blockquote>' + block(2) + '</blockquote>')
    return ''.join(all_)
CASES = [(whole(), make.choice(['all', 'all', 'all', 'second', 'but-last']), make.choice(['back', 'back', 'del', 'x', 'enter', 'C+x'])) for _ in range(COUNT)]
PAGE = '''<!doctype html><meta charset=utf-8><title>editors</title><div id=e contenteditable style="min-height:60vh;outline:1px solid"></div><script>const cases = %s; let i = -1
const say = () => fetch('/edited?' + i, { method: 'POST', body: e.innerHTML + '\\n' + (() => { const s = getSelection(); let n = s.anchorNode, way = []; while (n && n != e) { way.unshift((n.nodeType == 3 ? '#' : n.nodeName.toLowerCase()) + [...n.parentNode.childNodes].indexOf(n)); n = n.parentNode } return way.join('/') + ':' + s.anchorOffset + (s.isCollapsed ? '' : ' SELECTED') })() })
addEventListener('keydown', ev => { if (ev.key == 'F8') { ev.preventDefault(); say() } if (ev.key == 'F9') { ev.preventDefault(); i++; e.innerHTML = cases[i][0]; e.focus()
    const all = e.children, from = cases[i][1] == 'second' && all.length > 1 ? all[1] : e, to = cases[i][1] == 'but-last' && all.length > 2 ? all[all.length - 2] : e, r = document.createRange(), w = (n, back) => { const t = document.createTreeWalker(n, 4); let x, l; while (x = t.nextNode()) { l = x; if (!back) break } return l }
    const a = w(from, 0), b = w(to, 1); if (cases[i][1] != 'all' && a && b) { r.setStart(a, 0); r.setEnd(b, b.length); if (r.collapsed) r.selectNodeContents(e); getSelection().removeAllRanges(); getSelection().addRange(r) } fetch('/begun?' + i) } }, true); e.focus(); fetch('/begun?-1')</script>''' % json.dumps(CASES).replace('</', '<\\/')
told, begun = {}, threading.Event()
def do_POST(self): body = self.rfile.read(int(self.headers.get('Content-Length') or 0)).decode(); told[int(self.path.split('?')[1])] = body; self.send_response(200); self.send_header('Content-Length', '0'); self.end_headers(); begun.set()
def do_GET(self):
    path, _, q = self.path.partition('?')
    if path == '/begun': b = b''; begun.set()
    elif path == '/editors': b = PAGE.encode()
    else: return plain_get(self)
    self.send_response(200); self.send_header('Content-Type', 'text/html'); self.send_header('Content-Length', str(len(b))); self.end_headers(); self.wfile.write(b)
plain_get, Site.do_GET, Site.do_POST = Site.do_GET, do_GET, do_POST
def step(k):
    begun.clear(); key(k); return begun.wait(5)
def walk(who):
    told.clear(); key('C+t'); rest(.8); begun.clear(); go(f'127.0.0.1:{PORT}/editors')
    if not begun.wait(15): return print(f'### {who}: the page did not begin', flush=True)
    rest(1); missed = 0
    for i, (html, what, how) in enumerate(CASES):
        if not step('f9'): missed += 1; continue
        rest(.03)
        if what == 'all': key('C+a'); rest(.03)
        key(how); rest(.05)
        if not step('f8'): missed += 1
    print(f'### {who}: {len(told)} of {COUNT} editors, {missed} did not answer', flush=True)
    for i, (html, what, how) in enumerate(CASES): print('CASE ' + json.dumps([who, i, what, how, html, *(told.get(i, '?\n?').rsplit('\n', 1))]), flush=True)
walk('ours')
if shutil.which('google-chrome'):
    told_to_end(); home = top / 'chrome'; (home / 'Default').mkdir(parents=True); (home / 'First Run').write_text('')
    print('###', subprocess.run(['google-chrome', '--version'], capture_output=True, text=True).stdout.strip())
    browser = subprocess.Popen(['google-chrome', f'--user-data-dir={home}', '--ozone-platform=wayland', '--no-first-run', '--no-default-browser-check', '--password-store=basic', '--disable-gpu', HOME + 'plain.html'], cwd=top, env=env, stdout=out, stderr=subprocess.STDOUT, start_new_session=True); rest(8)
    ev('(() => { const w = global.get_window_actors().map(a => a.meta_window).at(-1); w?.activate(global.get_current_time()) })(); 1'); rest(1); walk('chrome')
