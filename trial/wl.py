# A tiny Wayland client for tests: it types, points and drags like a person, over the protocols that wlroots has for that.
import array, os, socket, struct, sys, time

class Wayland:
    def __init__(self):
        name = os.environ["WAYLAND_DISPLAY"]
        self.s = socket.socket(socket.AF_UNIX)
        self.s.connect(name if name[0] == "/" else os.environ["XDG_RUNTIME_DIR"] + "/" + name)
        self.next, self.on, self.buf, self.fds, self.globals = 2, {}, b"", [], {}
        self.on[1] = lambda op, b: op == 0 and sys.exit("compositor: " + self.text(b, 8)[0])
        self.registry = self.new(lambda op, b: op == 0 and self.note(b))
        self.say(1, 1, struct.pack("I", self.registry))
        self.sync()

    def new(self, f=lambda op, b: None):
        n = self.next
        self.next += 1
        self.on[n] = f
        return n

    def note(self, b):
        name, = struct.unpack_from("I", b)
        what, at = self.text(b, 4)
        self.globals.setdefault(what, (name, struct.unpack_from("I", b, at)[0]))

    @staticmethod
    def text(b, at):
        n, = struct.unpack_from("I", b, at)
        return b[at + 4:at + 3 + n].decode(), at + 4 + (n + 3) // 4 * 4

    @staticmethod
    def string(t):
        t = t.encode() + b"\0"
        return struct.pack("I", len(t)) + t + b"\0" * (-len(t) % 4)

    @staticmethod
    def fixed(x): return struct.pack("i", round(x * 256))

    def say(self, obj, op, body=b"", fds=[]):
        m = struct.pack("IHH", obj, op, 8 + len(body)) + body
        self.s.sendmsg([m], [(socket.SOL_SOCKET, socket.SCM_RIGHTS, array.array("i", fds))] if fds else [])

    def bind(self, what, version=1, f=lambda op, b: None):
        if what not in self.globals: sys.exit("the compositor has no " + what)
        name, most = self.globals[what]
        n = self.new(f)
        self.say(self.registry, 0, struct.pack("I", name) + self.string(what) + struct.pack("II", min(version, most), n))
        return n

    def read(self, wait=None):
        self.s.settimeout(wait)
        try: data, extra, _, _ = self.s.recvmsg(65536, 1024)
        except (TimeoutError, BlockingIOError): return False
        if not data: sys.exit("the compositor went away")
        for level, kind, d in extra: self.fds += list(array.array("i", d[:len(d) // 4 * 4]))
        self.buf += data
        while len(self.buf) >= 8:
            obj, op, size = struct.unpack_from("IHH", self.buf)
            if len(self.buf) < size: break
            body, self.buf = self.buf[8:size], self.buf[size:]
            self.on.get(obj, lambda op, b: None)(op, body)
        return True

    def sync(self):
        done = []
        n = self.new(lambda op, b: done.append(1))
        self.say(1, 0, struct.pack("I", n))
        while not done: self.read()

    def rest(self, seconds):
        end = time.time() + seconds
        while time.time() < end: self.read(max(end - time.time(), 0.001))

def ms(): return int(time.monotonic() * 1000) & 0xFFFFFFFF
