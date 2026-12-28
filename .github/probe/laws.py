import math, random, statistics
def after(at, speed, to, ms, pace):
    far = at - to; k = speed + far / pace; left = math.exp(-ms / pace); return to + (far + k * ms) * left, (speed - k * ms / pace) * left
def toward(at, speed, to, pace):
    most = (to - at) / pace
    if speed * most > 0 and abs(speed) > abs(most): speed = most
    return at, speed, to
def messages(kind, r, T=2500):
    out = []; i = 0
    every, each, noise, late = kind
    while i * every < T: out.append((i * every + r.random() * late, each * (1 + (r.random() * 2 - 1) * noise))); i += 1
    return sorted(out)
def run(kind, frame, how, r):
    m = messages(kind, r); phase = r.random() * frame; steps = []; total = []; t = phase; k = 0; P = 0.0; at = speed = to = 0.0; since = 0.0; last = 0.0; lag = []
    cum = [(0.0, 0.0)]
    for a, b in m: cum.append((a, cum[-1][1] + b))
    def interp(x):
        if x <= 0: return 0.0
        for (a0, p0), (a1, p1) in zip(cum, cum[1:]):
            if a0 <= x <= a1: return p0 + (p1 - p0) * ((x - a0) / (a1 - a0) if a1 > a0 else 1)
        return cum[-1][1]
    while t < 2400:
        while k < len(m) and m[k][0] <= t:
            if how[0] == 'spring': at, speed = after(at, speed, to, m[k][0] - since, how[1]); since = m[k][0]; to += m[k][1]; at, speed, to = toward(at, speed, to, how[1])
            P += m[k][1]; k += 1
        if how[0] == 'direct': now = P
        elif how[0] == 'spring': at, speed = after(at, speed, to, t - since, how[1]); since = t; now = at
        elif how[0] == 'between': now = interp(t - how[1])
        steps.append(round(now) - round(last)); lag.append(P - now); last = now; t += frame
    s = steps[25:-5]; v = [200 * abs(a - b) / (a + b) if a + b else 0 for a, b in zip(s, s[1:])]; v.sort()
    return v[len(v) // 2], v[int(len(v) * .9)], statistics.mean(lag[25:-5]) / (kind[1] / kind[0]), statistics.pstdev(s) / statistics.mean(s) * 100, sum(x == 0 for x in s)
for name, kind in [('even, 8 ms', (8, 8, 0, 0)), ('7 ms, noise', (7, 7, .15, 2)), ('8 ms, noise 20 %, up to 3 ms late', (8, 8, .2, 3)), ('10 ms, up to 4 late', (10, 10, .15, 4)), ('16 ms, up to 3 late', (16, 16, .15, 3))]:
    for frame in (16.67, 6.94):
        print(f'--- {name}, a screen of {1000 / frame:.0f}')
        for how in [('direct',), ('between', 8), ('between', 12), ('between', 16), ('spring', 8), ('spring', 12), ('spring', 16), ('spring', 30)]:
            x = [run(kind, frame, how, random.Random(i)) for i in range(12)]
            print('  %-14s neighbours differ by %3.0f %%, a tenth by %3.0f %%; spread %3.0f %%; %2.0f ms behind; stood still %d' % (' '.join(map(str, how)), *(statistics.mean(c[i] for c in x) for i in (0, 1, 3, 2)), statistics.mean(c[4] for c in x)))
