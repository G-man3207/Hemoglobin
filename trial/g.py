#!/usr/bin/python3
# g.py STEP...: a person at a GNOME desktop that runs with --unsafe-mode: mouse, keyboard, fingers, and eyes. Runs in the session of its user.
# Several fingers, moved evenly by timers in the shell itself: `on ID X Y`, `off ID`, `fly TIMES MS ID X Y [ID X Y ..]` (from where they are), `flick` (the same, and they lift at the end).
# `to X Y`, `by DX DY`, `down [N]`, `up [N]`, `click [N]`, `twice`, `glide X Y TIMES [MS]`, `wheel CLICKS`, `finger UNITS TIMES`, `lift`, `touch X Y`, `drag X Y`, `untouch`, `wait MS`,
# `key NAME` (`C-S-t`, `Super-left`; names of wl/keys.py, or hex numbers of Linux), `press NAME`, `release NAME`, `type TEXT`, `shot FILE [X Y W H]`, `windows`, `eval JS`, `scales A B`, `set SCHEMA KEY VALUE`
import json, sys, time
from gi.repository import Gio, GLib
bus = Gio.bus_get_sync(Gio.BusType.SESSION)
def call(name, path, face, what, args=None, wait=20000): return bus.call_sync(name, path, face, what, args, None, 0, wait, None).unpack()
def ev(js):
    ok, out = call("org.gnome.Shell", "/org/gnome/Shell", "org.gnome.Shell", "Eval", GLib.Variant("(s)", (js,)))
    if not ok: raise SystemExit("eval: " + out)
    return json.loads(out) if out else None
READY = """(async () => { if (globalThis.desk?.fly) return 1; const Clutter = (await import('gi://Clutter')).default, seat = (global.stage.context?.get_backend?.() ?? Clutter.get_default_backend()).get_default_seat();
const T = Clutter.InputDeviceType, now = () => GLib.get_monotonic_time();
globalThis.desk = { Clutter, p: seat.create_virtual_device(T.POINTER_DEVICE), k: seat.create_virtual_device(T.KEYBOARD_DEVICE), t: seat.create_virtual_device(T.TOUCHSCREEN_DEVICE),
to(x, y) { this.p.notify_absolute_motion(now(), x, y) }, button(b, on) { this.p.notify_button(now(), b, on ? 1 : 0) }, key(c, on) { this.k.notify_key(now(), c, on ? 1 : 0) },
at: {}, touch(id, x, y) { this.at[id] = [x, y]; this.t.notify_touch_down(now(), id, x, y) }, lift(id) { delete this.at[id]; this.t.notify_touch_up(now(), id) },
fly(times, ms, list, lifts) { const from = list.map(([id]) => this.at[id]); let k = 0; return new Promise(done => GLib.timeout_add(GLib.PRIORITY_HIGH, ms, () => { k++
list.forEach(([id, x, y], i) => { const [a, b] = from[i], to = this.at[id] = [a + (x - a) * k / times, b + (y - b) * k / times]; this.t.notify_touch_motion(now(), id, ...to) })
if (k < times) return true; if (lifts) list.forEach(([id]) => this.lift(id)); done(1); return false })) },
click(dir) { this.p.notify_discrete_scroll(now(), dir, Clutter.ScrollSource.WHEEL) }, finger(dy, end) { this.p.notify_scroll_continuous(now(), 0, dy, Clutter.ScrollSource.FINGER, end ? Clutter.ScrollFinishFlags.VERTICAL | Clutter.ScrollFinishFlags.HORIZONTAL : 0) } }; return 1 })()"""
PLACES = {c: n for n, c in list(enumerate("1234567890-=", 2)) + list(enumerate("qwertyuiop[]", 16)) + list(enumerate("asdfghjkl;'`", 30)) + list(enumerate("\\zxcvbnm,./", 43))} | {"space": 57, " ": 57, "enter": 28, "back": 14, "esc": 1, "left": 105, "right": 106, "up": 103, "down": 108, "tab": 15, "f5": 63, "f10": 68, "f11": 87, "f4": 62, "delete": 111, "home": 102, "end": 107, "pgup": 104, "pgdn": 109, "caps": 58, "menu": 127, ".": 52, ",": 51}
MODS = {"S": 42, "C": 29, "A": 56, "AR": 100, "Super": 125}
SHIFTED = dict(zip('!@#$%^&*()_+{}:"~|<>?', "1234567890-=[];'`\\,./"))
BUTTONS = {1: 1, 2: 2, 3: 3}
def code(c): return PLACES[c] if c in PLACES else MODS[c] if c in MODS else int(c, 16)
def rest(ms): time.sleep(ms / 1000)
def key(name):
    # `S--` is an underscore.
    *held, c = [*name[:-2].split("-"), "-"] if name.endswith("--") else name.split("-") if len(name) > 1 else [name]
    js = "".join(f"desk.key({MODS[h]},1);" for h in held) + f"desk.key({code(c)},1)"
    ev(js); rest(15); ev(f"desk.key({code(c)},0);" + "".join(f"desk.key({MODS[h]},0);" for h in reversed(held))); rest(15)
WINDOWS = """JSON.stringify(global.get_window_actors().map(a => { const w = a.meta_window, r = w.get_frame_rect(), b = w.get_buffer_rect(); return [w.get_title(), w.get_wm_class(), w.get_gtk_application_id(), 'frame', r.x, r.y, r.width, r.height, 'buffer', b.x, b.y, b.width, b.height, 'max', w.maximized_horizontally ? 1 : 0, w.maximized_vertically ? 1 : 0, 'full', w.fullscreen, 'min', w.minimized, 'focus', w.has_focus(), 'x11', w.get_client_type() == 1, 'monitor', w.get_monitor(), 'attention', w.demands_attention, w.urgent, 'suspended', w.suspended ?? w.is_suspended?.() ?? null, 'app', Main.overview && a.meta_window.get_sandboxed_app_id?.()] }))"""
def scales(want, primary=0):
    face = "org.gnome.Mutter.DisplayConfig"; path = "/org/gnome/Mutter/DisplayConfig"
    serial, monitors, logical, props = call(face, path, face, "GetCurrentState")
    out = []; x = 0
    for i, m in enumerate(monitors):
        if i >= len(want): break
        mode = next((v for v in m[1] if v[6].get("is-current")), m[1][0]); s = min(mode[5], key=lambda v: abs(v - want[i]))
        out.append((x, 0, s, 0, i == primary, [(m[0][0], mode[0], {})])); x += round(mode[1] / s) if props.get("layout-mode", 1) == 1 else mode[1]
    call(face, path, face, "ApplyMonitorsConfig", GLib.Variant("(uua(iiduba(ssa{sv}))a{sv})", (serial, 1, out, {})))
    print("scales", [(o[0], o[2]) for o in out], "layout-mode", props.get("layout-mode"))
def main():
    a = sys.argv[1:]
    def num(default=None):
        try: x = float(a[0])
        except (IndexError, ValueError):
            if default is None: raise SystemExit("a number is missing")
            return default
        a.pop(0); return x
    ev(READY); at = None
    while a:
        s = a.pop(0)
        if s == "to": at = (num(), num()); ev(f"desk.to({at[0]},{at[1]})"); rest(20)
        elif s == "by": ev(f"desk.p.notify_relative_motion(GLib.get_monotonic_time(),{num()},{num()}); 1"); rest(20)
        elif s in ("down", "up"): ev(f"desk.button({int(num(1))},{int(s == 'down')})"); rest(20)
        elif s == "click": n = int(num(1)); ev(f"desk.button({n},1)"); rest(20); ev(f"desk.button({n},0)"); rest(30)
        elif s == "twice":
            for on in (1, 0, 1, 0): ev(f"desk.button(1,{on})"); rest(25)
        elif s == "glide":
            x, y, n = num(), num(), int(num()); ms = num(8); b = at or ev("global.get_pointer().slice(0,2)")
            for i in range(1, n + 1): ev(f"desk.to({b[0] + (x - b[0]) * i / n},{b[1] + (y - b[1]) * i / n})"); rest(ms)
            at = (x, y)
        elif s == "wheel":
            n = int(num())
            for _ in range(abs(n)): ev(f"desk.click({1 if n > 0 else 0})"); rest(12)
        elif s == "finger":
            d, n = num(), int(num())
            for _ in range(n): ev(f"desk.finger({d},0)"); rest(10)
        elif s == "lift": ev("desk.finger(0,1)")
        elif s == "touch": ev(f"desk.t.notify_touch_down(GLib.get_monotonic_time(),0,{num()},{num()})"); rest(20)
        elif s == "drag": ev(f"desk.t.notify_touch_motion(GLib.get_monotonic_time(),0,{num()},{num()})"); rest(10)
        elif s == "untouch": ev("desk.t.notify_touch_up(GLib.get_monotonic_time(),0)"); rest(20)
        elif s == "on": ev(f"desk.touch({int(num())},{num()},{num()})")
        elif s == "off": ev(f"desk.lift({int(num())})")
        elif s in ("fly", "flick"):
            n, ms, list_ = int(num()), int(num()), []
            while a and a[0].replace(".", "").replace("-", "").isdigit(): list_.append([int(num()), num(), num()])
            ev(f"desk.fly({n},{ms},{json.dumps(list_)},{int(s == 'flick')})")
        elif s == "wait": rest(num())
        elif s == "key": key(a.pop(0))
        elif s in ("press", "release"): ev(f"desk.key({code(a.pop(0))},{int(s == 'press')})"); rest(10)
        elif s == "type":
            for c in a.pop(0): key("S-" + (SHIFTED.get(c) or c.lower()) if c in SHIFTED or c.isupper() else c)
        elif s == "shot":
            f = a.pop(0); face = "org.gnome.Shell.Screenshot"
            try: area = [int(a[i]) for i in range(4)]
            except (IndexError, ValueError): area = None
            if area: del a[:4]
            print(f, call(face, "/org/gnome/Shell/Screenshot", face, "ScreenshotArea", GLib.Variant("(iiiibs)", (*area, False, f))) if area else call(face, "/org/gnome/Shell/Screenshot", face, "Screenshot", GLib.Variant("(bbs)", (True, False, f))))
        elif s == "windows":
            for w in json.loads(ev(WINDOWS)): print(w)
        elif s == "eval": print(json.dumps(ev(a.pop(0)), ensure_ascii=False))
        elif s == "scales":
            want = [num()]
            while a and a[0].replace(".", "").isdigit(): want.append(num())
            scales(want); rest(300)
        elif s == "set": schema, k, v = a.pop(0), a.pop(0), a.pop(0); t = Gio.Settings.new(schema); t.set_value(k, GLib.Variant.parse(t.get_value(k).get_type(), v)); Gio.Settings.sync(); rest(200)
        else: raise SystemExit("no such step: " + s)
if __name__ == "__main__": main()
