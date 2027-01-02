import math, random, struct, sys, wave
RATE, LONG = 48000, 50
def make(path):
    r = random.Random(11); out = [0.0] * (RATE * LONG)
    chords = [(220, 277.2, 329.6), (196, 246.9, 293.7), (174.6, 220, 261.6), (164.8, 207.7, 246.9)]
    t = 0.0; k = 0
    while t < LONG - 2:
        c = chords[k // 8 % 4]; notes = [c[k % 3] * (2 if k % 5 == 3 else 1)] + ([c[0] / 2] if k % 8 == 0 else [])
        for f in notes:
            n0 = int(t * RATE); a = r.uniform(.5, .9); cut = 1.4
            for h in range(1, 9):
                w = 2 * math.pi * f * h * (1 + .0004 * h * h) / RATE; d = math.exp(-(1.6 + .9 * h) / RATE); v = a / h ** 1.1; p = r.uniform(0, 6.28); n = min(int(cut * RATE), len(out) - n0)
                c0, s0, cw, sw = math.cos(p), math.sin(p), math.cos(w), math.sin(w); e = v
                for i in range(n): out[n0 + i] += e * s0 * min(1, i / 120); c0, s0 = c0 * cw - s0 * sw, s0 * cw + c0 * sw; e *= d
        t += .25 + r.choice((0, 0, .125)); k += 1
    top = max(abs(x) for x in out)
    with wave.open(path, 'wb') as w: w.setparams((1, 2, RATE, 0, 'NONE', '')); w.writeframes(b''.join(struct.pack('<h', int(11000 * x / top + r.gauss(0, 12))) for x in out))
if sys.argv[1] == 'make': make(sys.argv[2]); sys.exit()
import numpy as np
with wave.open(sys.argv[1]) as w: song = np.frombuffer(w.readframes(w.getnframes()), '<i2') / 32768
for path in sys.argv[2:]:
    x = np.fromfile(path, '<f4').astype(float); on = np.argmax(np.abs(x) > .01); W = 2048; lag = None; rows = []
    for at in range(on + 2400, len(x) - 2 * W, W // 2):
        y = x[at:at + W]; level = math.sqrt(np.mean(y * y))
        if level < 1e-3: continue
        mid = at - on if lag is None else at + lag; far = 96000 if lag is None else 4000; lo = max(0, mid - far); part = song[lo:mid + far + W]
        if len(part) < W + 10: break
        f = np.fft.rfft(part, 2 ** 18 if far > 9000 else 2 ** 15); g = np.fft.rfft(y, 2 ** 18 if far > 9000 else 2 ** 15); cc = np.fft.irfft(f * np.conj(g))[:len(part) - W]
        en = np.concatenate([[0], np.cumsum(part * part)]); en = np.sqrt(np.maximum(en[W:W + len(cc)] - en[:len(cc)], 1e-12)); k = int(np.argmax(cc / en)); ref = part[k:k + W]; gain = y @ ref / (ref @ ref); rest = y - gain * ref
        new = lo + k - at; rows.append((at, new, 20 * math.log10(math.sqrt(np.mean(rest * rest)) / level + 1e-9))); lag = new
    print(f'== {path.split("/")[-1]}: {len(rows)} looks of 43 ms, the piece begins {rows[0][1] / 48:.0f} ms from the first sound')
    usual = np.median([r[2] for r in rows]); good = [r for r in rows if r[2] < -22]; jumps = [(a, b) for a, b in zip(good, good[1:]) if abs(b[1] - a[1]) > 24 and b[0] - a[0] < 24000]; total = sum(b[1] - a[1] for a, b in jumps)
    print(f'   what isn\'t of the piece: {usual:.0f} dB in the middle; {len(jumps)} places where time was left out (+) or put in (-), {total / 48:.0f} ms in all, {len(rows) - len(good)} of {len(rows)} looks unclear')
    bend = np.abs(np.diff(x, 2)); loud = lambda v: math.sqrt(np.mean(v * v)) + 1e-9
    for a, b in jumps[:60]:
        lo, hi = a[0] + W // 2, b[0] + W // 2; zone = bend[lo:hi]; near = np.concatenate([bend[max(0, lo - 24000):lo], bend[hi:hi + 24000]])
        frames = [loud(x[t:t + 480]) / max(1e-9, (loud(song[t + a[1]:t + a[1] + 480]) + loud(song[t + b[1]:t + b[1] + 480])) / 2) for t in range(lo, hi, 240)]
        print(f'   {(a[0] + b[0] + W) / 2 / RATE - on / RATE:6.2f} s: {(b[1] - a[1]) / 48:+6.1f} ms | sharpest bend {zone.max() / np.quantile(near, .999):4.1f} times the sharpest of the music around | loudness there {20 * math.log10(min(frames)):+.1f} to {20 * math.log10(max(frames)):+.1f} dB')
    jumps = [(0, b[1] - a[1]) for a, b in jumps]
    if len(rows) > 50: print(f'   pace: {1e6 * (rows[-1][1] - rows[0][1] - sum(j for _, j in jumps)) / (rows[-1][0] - rows[0][0]):.0f} millionths faster beside those places')
