#!/usr/bin/python3
# k.py STEP...: a person at a Plasma desktop, set up by prepare.sh. The steps of g.py: `to`, `by`, `down`, `up`, `click`, `twice`,
# `glide`, `wheel`, `finger`, `touch`, `drag`, `untouch`, `wait`, `key`, `press`, `release`, `type`, `shot FILE [X Y W H]`, `screen FILE NAME` (one monitor in its own pixels), `windows`, `script JS` (what it hands to say() is printed), `outputs`.
import json, os, struct, sys, threading, time, zlib
import gi
from gi.repository import Gio, GLib
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from wl import Wayland
from g import PLACES, MODS, SHIFTED, code
bus = Gio.bus_get_sync(Gio.BusType.SESSION)
def call(name, path, face, what, args=None): return bus.call_sync(name, path, face, what, args, None, 0, 20000, None).unpack()
def png(name, w, h, rows):
    raw = b"".join(b"\0" + r for r in rows)
    def part(kind, data): return struct.pack(">I", len(data)) + kind + data + struct.pack(">I", zlib.crc32(kind + data))
    open(name, "wb").write(b"\x89PNG\r\n\x1a\n" + part(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 2, 0, 0, 0)) + part(b"IDAT", zlib.compress(raw, 1)) + part(b"IEND", b""))
def shot(name, area=None):
    r, w = os.pipe(); got = []
    t = threading.Thread(target=lambda: [got.append(b) for b in iter(lambda: os.read(r, 1 << 20), b"")]); t.start()
    fds = Gio.UnixFDList.new(); i = fds.append(w); os.close(w)
    face = "org.kde.KWin.ScreenShot2"; o = {"native-resolution": GLib.Variant("b", True), "include-cursor": GLib.Variant("b", True)}
    if isinstance(area, str): a = GLib.Variant("(sa{sv}h)", (area, o, i)); what = "CaptureScreen"
    elif area: a = GLib.Variant("(iiuua{sv}h)", (*area, o, i)); what = "CaptureArea"
    else: a = GLib.Variant("(a{sv}h)", (o, i)); what = "CaptureWorkspace"
    try: out, _ = bus.call_with_unix_fd_list_sync("org.kde.KWin", "/org/kde/KWin/ScreenShot2", face, what, a, None, 0, 20000, fds, None)
    finally: del fds
    t.join(5); m = out.unpack()[0]; data = b"".join(got); w, h, s = m["width"], m["height"], m["stride"]
    rows = []; r, b_ = (0, 2) if m.get("format") in (16, 17, 18) else (2, 0)  # QImage: these have red first, as KWin 6.8 gives them
    for y in range(h):
        q = data[y * s:y * s + w * 4]; row = bytearray(w * 3); row[0::3] = q[r::4]; row[1::3] = q[1::4]; row[2::3] = q[b_::4]; rows.append(bytes(row))
    png(name, w, h, rows); print(name, w, h, "format", m.get("format"), "scale", m.get("scale"))
def script(js):
    said, loop = [], GLib.MainLoop()
    node = Gio.DBusNodeInfo.new_for_xml('<node><interface name="io.desk.Hear"><method name="say"><arg type="s" direction="in"/></method></interface></node>')
    def hear(c, sender, path, face, what, args, inv): said.append(args.unpack()[0]); inv.return_value(None); loop.quit()
    reg = bus.register_object("/hear", node.interfaces[0], hear, None, None); me = bus.get_unique_name()
    f = f"{os.environ['XDG_RUNTIME_DIR']}/desk-{os.getpid()}.js"; open(f, "w").write(f"function say(x) {{ callDBus('{me}', '/hear', 'io.desk.Hear', 'say', typeof x === 'string' ? x : JSON.stringify(x)) }}\n" + js)
    n = call("org.kde.KWin", "/Scripting", "org.kde.kwin.Scripting", "loadScript", GLib.Variant("(ss)", (f, f)))[0]
    # Plasma 5 has another place for it.
    for path in (f"/Scripting/Script{n}", f"/{n}"):
        try: call("org.kde.KWin", path, "org.kde.kwin.Script", "run"); break
        except GLib.Error: pass
    GLib.timeout_add(1500, loop.quit); loop.run()
    call("org.kde.KWin", "/Scripting", "org.kde.kwin.Scripting", "unloadScript", GLib.Variant("(s)", (f,))); bus.unregister_object(reg); os.unlink(f)
    return said
WINDOWS = """say((workspace.windowList ?? workspace.clientList)().filter(w => w.normalWindow || w.dialog).map(w => [w.caption, w.resourceClass, w.resourceName, w.desktopFileName, 'frame', w.frameGeometry.x, w.frameGeometry.y, w.frameGeometry.width, w.frameGeometry.height, 'client', w.clientGeometry.x, w.clientGeometry.y, w.clientGeometry.width, w.clientGeometry.height, 'buffer', w.bufferGeometry.width, w.bufferGeometry.height, 'noBorder', w.noBorder, 'max', w.maximizeMode, 'full', w.fullScreen, 'min', w.minimized, 'active', w.active, 'output', w.output.name, 'tile', !!w.tile, 'attention', w.demandsAttention, 'icon', String(w.icon)]))"""
rest = lambda ms: w.rest(ms / 1000)
if __name__ == "__main__":
    a = sys.argv[1:]; w = Wayland(); f = w.bind("org_kde_kwin_fake_input", 6); w.say(f, 0, w.string("desks") + w.string("tests")); w.sync()
    BUTTONS = {1: 0x110, 2: 0x112, 3: 0x111}; at = [0.0, 0.0]
    def num(default=None):
        try: x = float(a[0])
        except (IndexError, ValueError):
            if default is None: raise SystemExit("a number is missing")
            return default
        a.pop(0); return x
    def to(x, y): at[:] = [x, y]; w.say(f, 9, w.fixed(x) + w.fixed(y)); w.sync()
    def button(n, on): w.say(f, 2, struct.pack("II", BUTTONS[n], on)); w.sync()
    def push(n, on): w.say(f, 10, struct.pack("II", n, on)); w.sync()
    def key(name):
        *held, c = name.split("-") if len(name) > 1 else [name]
        for h in held: push(MODS[h], 1)
        push(code(c), 1); rest(15); push(code(c), 0)
        for h in reversed(held): push(MODS[h], 0)
        rest(15)
    while a:
        s = a.pop(0)
        if s == "to": to(num(), num()); rest(20)
        elif s in ("down", "up"): button(int(num(1)), int(s == "down")); rest(20)
        elif s == "by": w.say(f, 1, w.fixed(num()) + w.fixed(num())); w.sync()
        elif s == "click": n = int(num(1)); button(n, 1); rest(20); button(n, 0); rest(30)
        elif s == "twice":
            for on in (1, 0, 1, 0): button(1, on); rest(25)
        elif s == "glide":
            x, y, n = num(), num(), int(num()); ms = num(8); b = list(at)
            for i in range(1, n + 1): to(b[0] + (x - b[0]) * i / n, b[1] + (y - b[1]) * i / n); rest(ms)
        elif s == "wheel":
            n = int(num())
            for _ in range(abs(n)): w.say(f, 3, struct.pack("I", 0) + w.fixed(15 if n > 0 else -15)); w.sync(); rest(12)
        elif s == "finger":
            d, n = num(), int(num())
            for _ in range(n): w.say(f, 3, struct.pack("I", 0) + w.fixed(d)); w.sync(); rest(10)
        elif s == "touch": w.say(f, 4, struct.pack("I", 0) + w.fixed(num()) + w.fixed(num())); w.say(f, 8); w.sync(); rest(20)
        elif s == "drag": w.say(f, 5, struct.pack("I", 0) + w.fixed(num()) + w.fixed(num())); w.say(f, 8); w.sync(); rest(10)
        elif s == "untouch": w.say(f, 6, struct.pack("I", 0)); w.say(f, 8); w.sync(); rest(20)
        elif s == "wait": rest(num())
        elif s == "key": key(a.pop(0))
        elif s in ("press", "release"): push(code(a.pop(0)), int(s == "press")); rest(10)
        elif s == "type":
            for c in a.pop(0): key("S-" + (SHIFTED.get(c) or c.lower()) if c in SHIFTED or c.isupper() else c)
        elif s == "shot":
            name = a.pop(0)
            try: area = [int(a[i]) for i in range(4)]; del a[:4]
            except (IndexError, ValueError): area = None
            shot(name, area)
        elif s == "screen": shot(a.pop(0), a.pop(0))
        elif s == "windows":
            for x in script(WINDOWS):
                for r in json.loads(x): print(r)
        elif s == "script": print(*script(a.pop(0)), sep="\n")
        else: raise SystemExit("no such step: " + s)
    w.sync()
