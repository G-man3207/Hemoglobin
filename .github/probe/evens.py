import os, struct, sys
data, H = open(sys.argv[1], 'rb').read(), int(sys.argv[2]); size = 8 + 4 * H
P = []; torn = 0
for i in range(len(data) // size):
    t, rows = struct.unpack_from('d', data, i * size)[0], struct.unpack_from(f'{H}I', data, i * size + 8)
    at = [(v >> 9 & 0x3FFF) * 512 + (v & 511) - y for y, v in enumerate(rows) if v >> 23 == 1 and v != 0xFFFFFF]
    if len(at) < H / 2: continue
    torn += len(set(at)) > 1; P.append((t, at[0]))
if len(P) < 30: print(f'{sys.argv[3]}: only {len(P)} pictures'); sys.exit()
raw = open(sys.argv[1] + '.turns', 'rb').read(); T = [struct.unpack_from('dd', raw, i * 16) for i in range(len(raw) // 16)]
gaps = sorted(b[0] - a[0] for a, b in zip(P, P[1:])); beat = 1000 / float(os.environ.get('RATE') or 60)
start, end = T[0][0] + 700, T[-1][0] - 300; mid = [p for p in P if start < p[0] < end]; steps = []; stood = 0; longest = 0
for (a, x), (b, y) in zip(mid, mid[1:]):
    k = max(1, round((b - a) / beat)); stood += k - 1; longest = max(longest, k - 1); steps += [0] * (k - 1) + [y - x]
    if y == x: stood += 1
of = lambda l, p: sorted(l)[min(len(l) - 1, int(len(l) * p))]
apart = [200 * abs(abs(a) - abs(b)) / (abs(a) + abs(b)) if a or b else 0 for a, b in zip(steps, steps[1:])]; back = sum(s < 0 for s in steps)
line = f"{sys.argv[3]}: {len(mid)} pictures in {len(steps)} beats, a step {of(steps, .5)} px (from {of(steps, .05)} to {of(steps, .95)}), stood still {stood} times (at most {longest} beats), {back} back, {torn} torn; neighbours differ by {of(apart, .5):.0f} %, a tenth by over {of(apart, .9):.0f} %"
if len(sys.argv) > 4:
    lag = []; k = 0; zero = P[0][1]
    for t, p in mid:
        q = p - zero
        while k + 1 < len(T) and T[k + 1][1] < q: k += 1
        if k + 1 < len(T): (a, x), (b, y) = T[k], T[k + 1]; lag.append(t - (a + (b - a) * (q - x) / (y - x) if y > x else a))
    if lag: line += f"; {of(lag, .5):.0f} ms behind the fingers (from {of(lag, .1):.0f} to {of(lag, .9):.0f})"
g = sorted(b[0] - a[0] for a, b in zip(T, T[1:]) if start < a[0] < end)
print(line + f"; turns {of(g, .5):.1f} ms apart (from {of(g, .05):.1f} to {of(g, .95):.1f})"); print('    ' + ' '.join(str(s) for s in steps[40:100]))
