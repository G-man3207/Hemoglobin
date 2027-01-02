# serve.py PORT: a website with a sign-in, and one way to sign out for each kind. Each page says in its title what it is, how often its server gave it, and whether it came back as it was.
import http.server, itertools, sys, urllib.parse
PORT = int(sys.argv[1]); IN = set(); N = itertools.count(1); SERVED = {}
WAYS = "control link open value same fetch hop local fetchsame plain framesame frameother clear".split()
# Nobody signs out in these: what else makes a browser load it again?
STAYS = "control script head self fetchown fetchfree xhrown img fetchother post path othersite othercookie".split()
MORE = {"local": "<script>localStorage.token = 1</script>", "self": "<script>let n = 0; setInterval(() => document.cookie = 'seen=' + n++, 100)</script>", "fetchown": "<script>fetch('/data?no')</script>", "fetchfree": "<script>fetch('/data?yes')</script>", "img": "<img src='/data?no'>",
 "xhrown": "<script>const x = new XMLHttpRequest(); x.open('GET', '/data?no'); x.send()</script>", "fetchother": f"<script>fetch('http://127.0.0.1:{PORT}/data?no')</script>", "post": "<script>fetch('/data?yes', { method: 'POST', body: 'x' })</script>"}
# Apps without a cookie: their user is in the storage of the website or of the tab, put there by the page that the sign-in comes back to, and the button takes it away and goes to the provider.
STORE = {"app": "localStorage", "tabapp": "sessionStorage"}
SAYS = "<script>const t = document.title; addEventListener('pageshow', e => document.title = t + (e.persisted ? ' came back' : ''))</script>"
SETS = "<script>document.cookie = 'seen=' + Date.now()</script>"
class Site(http.server.BaseHTTPRequestHandler):
    protocol_version = "HTTP/1.1"
    def log_message(self, *a): pass
    def say(self, status, body="", *heads):
        b = body.encode(); self.send_response(status)
        for k, v in heads: self.send_header(k, v)
        if status == 200: self.send_header("Content-Type", "text/html")
        self.send_header("Content-Length", str(len(b))); self.end_headers(); self.wfile.write(b)
    def do_POST(self): self.rfile.read(int(self.headers.get('Content-Length') or 0)); self.do_GET()
    def do_GET(self):
        p, _, k = self.path.partition("?"); held = dict(x.strip().partition("=")[::2] for x in (self.headers.get("Cookie") or "").split(";")); sid = held.get("sid-" + k, ""); secret = [] if k == "plain" else [("Cache-Control", "no-store")]
        kind = "; Path=/" + ("" if k in ("open", "value", "local") else "; HttpOnly") + ("; SameSite=None; Secure" if k == "frameother" else "")
        # A page that a script changed (White > Red), a link that leads back to the same address by a detour, and Back from there (apps, 2 January). ?WAY: what is different
        if p in ("/colour", "/colour2"):
            w = k.split("&")[0]; to = {"direct": f"/colour?{w}&again", "samehop": f"/finish?{w}"}.get(w, f"http://127.0.0.1:{PORT}/finish?{w}")
            return self.say(200, f"<!doctype html><title>White</title><style>body {{ margin: 0 }} button, a {{ position: absolute; left: 20px; top: 20px; font-size: 30px }} a {{ top: 120px }}</style><button onclick=\"document.title = 'Red'\">Choose red</button><a href='{to}'>Finish and return</a><script>if (location.search.endsWith('again') && '{w}' != 'nostate') history.replaceState(null, '', '/colour?{w}')</script>", *([] if w == "keeps" else [("Cache-Control", "no-store")]))
        if p == "/finish": return self.say(302, "", ("Location", f"http://localhost:{PORT}/{'colour2' if k == 'elsewhere' else 'colour'}?{k}&again"))
        if k in STORE and p == "/in": return self.say(200, f"<!doctype html><title>{k}: call</title><script>{STORE[k]}.setItem('user', 'Ada'); {STORE[k]}.setItem('count', 1); location.replace('/inbox?{k}')</script>", *secret)
        if k in STORE and p == "/inbox":
            SERVED[k] = SERVED.get(k, 0) + 1
            return self.say(200, f"<!doctype html><title>{k}: inbox {SERVED[k]}</title><script>{STORE[k]}.count++; if (!{STORE[k]}.user) document.title = '{k}: nobody {SERVED[k]}'</script>{SAYS}<style>#go {{ font-size: 40px }}</style><button id=go onclick=\"{STORE[k]}.removeItem('user'); location = 'http://127.0.0.1:{PORT}/login?{k}'\">Sign out</button><h1>{k}</h1><script>document.write({STORE[k]}.user ? 'the secret of ' + {STORE[k]}.user : 'nobody')</script>", *secret)
        # Somebody who signs in once the page is there, as with a small window of the provider: the first press puts the user there, the second takes it away.
        if k == "late" and p == "/in": return self.say(302, "", ("Location", "/inbox?late"))
        if k == "late" and p == "/inbox":
            SERVED[k] = SERVED.get(k, 0) + 1
            return self.say(200, f"<!doctype html><title>late: nobody {SERVED[k]}</title><script>document.title = 'late: ' + (localStorage.lateuser ? 'inbox' : 'nobody') + ' {SERVED[k]}'</script>{SAYS}<style>#go {{ font-size: 40px }}</style><button id=go onclick=\"if (localStorage.lateuser) {{ localStorage.removeItem('lateuser'); location = 'http://127.0.0.1:{PORT}/login?late' }} else {{ localStorage.lateuser = 'Ada'; document.title = 'late: inbox {SERVED[k]}'; h.textContent = 'the secret of Ada' }}\">In or out</button><h1 id=h>late</h1>", *secret)
        if p == "/in":
            s = f"s{next(N)}"; IN.add(s); return self.say(302, "", ("Set-Cookie", f"sid-{k}={s}{kind}"), ("Location", "/top?" + k if k.startswith("frame") else "/inbox?" + k))
        if p == "/top":
            host = "localhost" if k == "frameother" else self.headers["Host"].split(":")[0]; SERVED[k] = SERVED.get(k, 0) + 1
            return self.say(200, f"<!doctype html><title>{k}: inbox {SERVED[k]}</title>{SAYS}<h1>{k}</h1><iframe name=f width=600 height=300 src='http://{host}:{PORT}/inbox?{k}'></iframe>")
        if p == "/inbox":
            if sid not in IN: return self.say(302, "", ("Location", "/login?" + k), *secret)
            SERVED[k] = SERVED.get(k, 0) + 1
            go = {"fetch": "fetch('/out?fetch').then(() => location = '/login?fetch')", "fetchsame": "fetch('/out?fetchsame').then(() => location = '/login?fetchsame')", "local": "localStorage.removeItem('token'); location = '/login?local'"}.get(k)
            link = f'<button id=go onclick="{go}">Sign out</button>' if go else f"<a id=go target=_top href='{(f'http://127.0.0.1:{PORT}/login' if k.startswith('othersite') or k == 'othercookie' else '/login') if k in STAYS else '/out'}?{k}'>Sign out</a>"
            return self.say(200, f"<!doctype html><title>{k}: inbox {SERVED[k]}</title>{SAYS}<style>#go {{ font-size: 40px }}</style>{link}<h1>{k}: the secret of Ada</h1><textarea name=letter></textarea>{MORE.get(k, '')}", *secret)
        if p == "/out":
            IN.discard(sid); gone = [("Set-Cookie", f"sid-{k}=; Max-Age=0{kind}")] if k in ("link", "open", "fetch", "hop", "plain", "framesame", "frameother") else [("Set-Cookie", f"sid-{k}=new{next(N)}{kind}")] if k == "value" else [("Clear-Site-Data", '"cache", "storage"')] if k == "clear" else []
            return self.say(200, "out", *secret, *gone) if k.startswith("fetch") else self.say(302, "", *secret, *gone, ("Location", ("/bye?" if k == "hop" else "/login?") + k))
        if p == "/bye": return self.say(302, "", *secret, ("Location", "/login?" + k))
        if p == "/data": return self.say(200, "data", ("Access-Control-Allow-Origin", "*"), *([("Cache-Control", "no-store")] if k == "no" else [("Cache-Control", "max-age=60")]))
        also = [("Set-Cookie", f"other={next(N)}; Path=/")] if k in ("head", "othercookie") else [("Set-Cookie", f"other={next(N)}; Path=/elsewhere; HttpOnly")] if k == "path" else []
        if p == "/login": return self.say(200, f"<!doctype html><title>{k}: login</title>{SETS if k == 'script' else ''}{SAYS}<h1>Sign in</h1><form><input name=user><input type=password name=pass></form>", *secret, *also)
        self.say(404, "nothing")
http.server.ThreadingHTTPServer(("0.0.0.0", PORT), Site).serve_forever()
