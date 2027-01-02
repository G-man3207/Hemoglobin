"""A small website of our own, for films of the window: pages with names and icons, one that takes its time, questions, files, a plugin."""
import pathlib
import http.server, json, threading, time, urllib.parse

PAGES = {  # name: title, colour, letter, dark
    'tides': ('Tide pools of the North Sea', '#2b6cb0', 'T', 0), 'news': ('Harbour News', '#c05621', 'H', 0), 'code': ('Pull requests · kelp', '#1a202c', 'K', 1),
    'garden': ('Allotment gardens in spring', '#2f855a', 'G', 0), 'music': ('Night train, live', '#805ad5', 'N', 1), 'food': ('Vegetable stew with barley', '#b83280', 'V', 0),
    'trains': ('Train times Gothenburg to Oslo', '#0987a0', 'O', 0), 'long': ('A very long title that goes on and on, since somebody wrote a whole sentence into it', '#975a16', 'L', 0),
}
TEXT = 'Between the high water line and the low one lie the pools that the sea leaves behind twice a day. Crabs, anemones and small fish live there, and each pool is a world of its own until the water comes back. '
ASKS = '''<button onclick="alert('The tide comes in at 16:20.')">alert</button><button onclick="confirm('Leave the boat here?')">confirm</button><button onclick="prompt('What is the boat called?', 'Kittiwake')">prompt</button>
<button onclick="navigator.geolocation.getCurrentPosition(()=>0,()=>0)">where</button><button onclick="Notification.requestPermission()">notes</button><button onclick="navigator.mediaDevices.getUserMedia({audio:true,video:true}).catch(()=>0)">camera</button>
<select><option>Low tide<option>High tide<option>Spring tide<option>Neap tide</select><input type=date value=2026-12-31><input type=color value=#2b6cb0><a href=/file/tides.bin>file</a><a href=/slow>slow</a><a href=/none.example title="What the link says">gone</a>'''


def page(name):
    t, c, l, dark = PAGES[name]
    icon = urllib.parse.quote(f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 32 32"><rect width="32" height="32" rx="7" fill="{c}"/><text x="16" y="23" font-size="20" font-family="sans-serif" font-weight="700" text-anchor="middle" fill="#fff">{l}</text></svg>')
    more = f'<nav>{ASKS}</nav>' if name == 'tides' else ''
    return f'''<!doctype html><html lang=en><title>{t}</title><link rel=icon href="data:image/svg+xml,{icon}"><style>body{{margin:0 auto;max-width:760px;padding:48px 32px;font:17px/28px serif;background:{'#14171c' if dark else '#fff'};color:{'#d8dde4' if dark else '#222'}}}html{{background:{'#14171c' if dark else '#fff'}}}h1{{font:600 34px/42px serif}}nav>*{{font:14px sans-serif;margin:0 6px 6px 0;height:30px}}</style><h1>{t}</h1>{more}{f'<p>{TEXT}</p>' * 14}'''


GROWS = []


class Site(http.server.BaseHTTPRequestHandler):
    protocol_version = 'HTTP/1.1'
    def log_message(s, *a): pass
    def say(s, body, kind='text/html; charset=utf-8', code=200, **more):
        s.send_response(code); s.send_header('Content-Type', kind); s.send_header('Content-Length', str(len(body)))
        for k, v in more.items(): s.send_header(k.replace('_', '-'), v)
        s.end_headers(); s.wfile.write(body)
    def do_GET(s):
        name = s.path.split('?')[0].strip('/')
        try:
            if name in PAGES: s.say(page(name).encode())
            elif name == 'ways': s.say(b'<!doctype html><title>Ways</title><style>a{display:block;font:20px/100px sans-serif;height:100px}</style>' + b''.join(f'<a {t} href="/{p}#:~:text=On%20day%209%20the">{p}{t}</a>'.encode() for p in ('ferry', 'ferries') for t in ('', 'target=_blank rel=noopener')))
            elif name in ('ferry', 'ferries'): s.say(('<!doctype html><meta name=viewport content="width=device-width"><title>The old ferry</title><style>:root{color-scheme:light dark}body{margin:0 auto;max-width:640px;padding:30px;font:18px/30px serif}</style><h1>The old ferry</h1>' + ''.join(f'<p>On day {n} the ferry left at {5 + n % 7} and {n * 3} people were on board. Nobody counted the {w}, who came for the bread and stayed until the harbour was out of sight.</p>' for n, w in enumerate('gulls dogs children seals sailors cousins painters singers bakers geese crabs poets'.split() * (10 if name == 'ferries' else 1), 1))).encode())
            elif name == 'marked': s.say(b'<!doctype html><title>Harbour News</title><link rel=icon href=/mark.svg><body style="font:20px serif;margin:60px"><h1>Harbour News</h1><p>The ferry leaves at five.')
            elif name == 'mark.svg': time.sleep(0.6); s.say(b'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 32 32"><rect width="32" height="32" rx="7" fill="#c05621"/><circle cx="16" cy="16" r="8" fill="#fff"/></svg>', 'image/svg+xml')
            elif name == 'slow': time.sleep(2.5); s.say(page('trains').encode())
            elif name == 'sign':
                s.say(b'<!doctype html><title>Sign in</title><style>body{font:16px sans-serif;padding:60px}input,button{display:block;margin:8px 0;height:32px;width:240px}</style><h1>Sign in</h1><form action=/news method=get><input name=u autocomplete=username><input name=p type=password autocomplete=current-password><button>Sign in</button></form>')
            elif name == 'when': s.say(b'<!doctype html><title>When</title><meta name=viewport content="width=device-width"><body style="font:16px sans-serif;margin:20px"><p>When does the walk begin?<p><input type=datetime-local value=2026-03-16T12:15 onclick=this.showPicker() style=width:220px>')
            elif name == 'plug/plugin.json': s.say(json.dumps({'api': 1, 'name': 'Wide pages', 'about': 'Text as wide as the window, on the pages that you choose', 'pages': ['127.0.0.1'], 'commands': {'wide': 'Make this page wide'}}).encode(), 'application/json')
            elif name == 'plug/main.js': s.say(b"hemo.command('wide', () => 'Done')\n", 'text/javascript')
            elif name == 'switches':
                css = 'input,b{position:relative;display:block;width:80px;height:40px;margin:20px;appearance:none;border:2px solid #555;border-radius:20px;transition:background-color .3s}:is(input,b)::before{content:"";position:absolute;left:4px;top:4px;width:28px;height:28px;border-radius:50%;background:#555;transition:transform .3s}:is(input:checked,b.on){background:#111}:is(input:checked,b.on)::before{transform:translateX(40px);background:#fff}.s input{position:absolute;opacity:0}input:checked + b{background:#111}input:checked + b::before{transform:translateX(40px)}'
                s.say(('<!doctype html><title>Switches</title><style>' + css + 'div{width:200px;float:left}</style><div><input type=checkbox></div><div class=s><label><input type=checkbox><b></b></label></div><div><b onclick="this.classList.toggle(\'on\')"></b></div><div><input type=checkbox id=x style="pointer-events:none"></div><div onclick="x.checked=!x.checked" style="background:#ddd;height:80px">by script</div>').encode())
            elif name.startswith('plugs/grows/'):
                file = name.split('/')[-1]; GROWS.append(file) if file == 'plugin.json' else None; more = GROWS.count('plugin.json') > 1
                if file == 'plugin.json': s.say(json.dumps({'api': 1, 'name': 'Reader', 'about': 'Pages without what is around them', 'pages': ['*.example.org'], 'commands': {'read': 'Show only the article'}, **({'talks_to': ['api.example.net']} if more else {})}).encode(), 'application/json')
                elif file == 'main.js': s.say(b"hemo.command('read', () => 'Done')\n" + (b"// It sends more now\n" if more else b''), 'text/javascript')
                else: s.say(b'', code=404)
            elif name.startswith('plugs/'):
                f = pathlib.Path(__file__).parent / 'plugs' / name.split('/')[1] / name.split('/')[2]
                s.say(f.read_bytes(), 'application/json' if name.endswith('.json') else 'image/svg+xml' if name.endswith('.svg') else 'text/plain') if f.is_file() else s.say(b'', code=404)
            elif name.startswith('raw/'):
                _, which, file = name.split('/'); f = pathlib.Path(__file__).parent / 'plugs' / 'notes' / file
                if which == 'bare' and file == 'icon.svg' or not f.is_file(): s.say(b'', code=404)
                else: s.say(f.read_bytes(), 'image/svg+xml' if file.endswith('.svg') else 'text/plain; charset=utf-8', Content_Security_Policy="default-src 'none'; style-src 'unsafe-inline'; sandbox", X_Content_Type_Options='nosniff')
            elif name == 'gets': s.say(b'<!doctype html><title>Harbour files</title><body style="font:20px sans-serif;margin:40px"><p><a href=/got/readme.md>readme.md</a><p><a href=/got/harbour.zip>harbour.zip</a><p><a href=/got/chart.pdf>chart.pdf</a>')
            elif name.startswith('got/'): s.say({'readme.md': b'# Harbour\n\nTides, ships and weather.\n', 'harbour.zip': b'PK\x05\x06' + bytes(18)}.get(name[4:], b'%PDF-1.4'), 'application/octet-stream', Content_Disposition=f'attachment; filename="{name[4:]}"')
            elif name.startswith('file/'):
                n = 24; s.send_response(200); s.send_header('Content-Type', 'application/octet-stream'); s.send_header('Content-Disposition', 'attachment; filename="tides.bin"'); s.send_header('Content-Length', str(n * 40000)); s.end_headers()
                for _ in range(n): s.wfile.write(bytes(40000)); s.wfile.flush(); time.sleep(0.12)
            else: s.say(b'<!doctype html><title>Not found</title>', code=404)
        except (BrokenPipeError, ConnectionResetError): pass


def serve():
    srv = http.server.ThreadingHTTPServer(('127.0.0.1', 0), Site); srv.daemon_threads = True
    threading.Thread(target=srv.serve_forever, daemon=True).start()
    return f'http://127.0.0.1:{srv.server_port}'
