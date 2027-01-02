#!/usr/bin/python3
# ring.py LOG WIRE: reads what gnome-shell says with WAYLAND_DEBUG=server. All but the messages of Wayland goes on into LOG at once, and the last 60,000 lines of everything into WIRE once it is gone, or at SIGTERM.
# The last line of LOG says how soon programs answered its question whether they are there: GNOME 48 and later write nothing about that themselves.
import collections, re, signal, sys
last = collections.deque(maxlen=60000)
wire, ping = re.compile(rb'^\[ *\d+[.:]'), re.compile(rb'^\[ *(?:(\d+):(\d+):)?(\d+\.\d+)\].*xdg_wm_base#\d+\.(ping|pong)\((\d+)\)')
sent, waits, now = {}, [], 0.0
def end(*_):
    open(sys.argv[2], 'wb').writelines(list(last)); waits.sort()
    late = [f'{(now - t) / 1000:.1f} s before the end' for t in sent.values() if now - t > 1000]
    with open(sys.argv[1], 'a') as log: log.write(f'\n### PINGS of the wire: {len(waits) + len(sent)}, ' + (f'answered after {waits[len(waits) // 2]:.1f} ms in the middle, 99 % {waits[int(len(waits) * .99)]:.0f}, at most {waits[-1]:.0f}' if waits else 'none answered') + f'; {len(late)} never: {" | ".join(late[-6:])}\n')
    sys.exit(0)
signal.signal(signal.SIGTERM, end)
with open(sys.argv[1], 'ab', buffering=0) as log:
    for line in sys.stdin.buffer:
        last.append(line)
        if not wire.match(line): log.write(line)
        elif b'xdg_wm_base#' in line and (m := ping.match(line)):
            # Newer ones say the time of the day, older ones thousandths of a second.
            now = (int(m[1]) * 3600 + int(m[2]) * 60 + float(m[3])) * 1000 if m[1] else float(m[3])
            if m[4] == b'ping': sent[m[5]] = now
            elif m[5] in sent: waits.append(now - sent.pop(m[5]))
end()
