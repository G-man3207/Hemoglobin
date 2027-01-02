import cmath, json, math, struct, sys
font, wanted = open(sys.argv[1], 'rb').read(), json.load(open(sys.argv[2]))
u16 = lambda d, a: struct.unpack_from('>H', d, a)[0]; u32 = lambda d, a: struct.unpack_from('>I', d, a)[0]

def tables(index):
    at = u32(font, 12 + 4 * index) if font[:4] == b'ttcf' else 0
    return {font[at + 12 + 16 * i:at + 16 + 16 * i].decode('latin1'): struct.unpack_from('>II', font, at + 20 + 16 * i) for i in range(u16(font, at + 4))}

T = tables(int(sys.argv[3]) if len(sys.argv) > 3 else 20); H = T['hvgl'][0]; h = font[H:H + T['hvgl'][1]]
major, minor, flags, parts, index, glyphs, _ = struct.unpack_from('<HHIIIII', h, 0)
print(f'hvgl {major}.{minor}, flags {flags}, {parts} parts, {glyphs} glyphs, {len(h)} bytes'); 
F = T['fvar'][0]; axes = u16(font, F + 8); print('axes:', [(font[F + u16(font, F + 4) + 20 * i:][:4].decode(), [struct.unpack_from('>i', font, F + u16(font, F + 4) + 20 * i + 4 + 4 * k)[0] / 65536 for k in range(3)]) for i in range(axes)])

def part(i): a, b = struct.unpack_from('<II', h, index + 4 * i); return index + a, index + b
seen = {}
def describe(i, depth=0):
    a, b = part(i); kind, n = struct.unpack_from('<HH', h, a)
    if kind & 1 == 0: p, s = struct.unpack_from('<HH', h, a + 4); return f'shape({n} axes, {p} paths, {s} segments)'
    x = struct.unpack_from('<18H', h, a); subs = [struct.unpack_from('<IHH', h, a + 4 * x[12] + 8 * k) for k in range(x[2])]
    return f'composite({n} axes, tree {x[3]}/{x[4]}, deltas axis {x[6]}+{x[7]}, move {x[8]}+{x[10]}, turn {x[9]}+{x[11]}: ' + ', '.join(f'{s[0]}@{s[1]},{s[2]} ' + (describe(s[0], depth + 1) if depth < 2 else '..') for s in subs) + ')'

CLAMP = False
def weights(values):
    out = []
    for v in values:
        if CLAMP: v = max(-1.0, min(1.0, v))
        out += [-v if v < 0 else 0.0, v if v >= 0 else 0.0]
    return out

def shape(a, values, tangents):
    _, n, paths, segments = struct.unpack_from('<4H', h, a); sizes = struct.unpack_from(f'<{paths}H', h, a + 8); at = a + 8 + 2 * paths; blend = h[at:at + segments]; at += segments
    at += -(at - a) % 8; m = list(struct.unpack_from(f'<{4 * segments}d', h, at)); at += 32 * segments
    for c, w in enumerate(weights(values[:n])):
        if w: d = struct.unpack_from(f'<{4 * segments}d', h, at + 32 * segments * c); m = [x + w * y for x, y in zip(m, d)]
    out, k = [], 0
    for size in sizes:
        seg = [m[4 * (k + i):4 * (k + i) + 4] for i in range(size)]; kinds = blend[k:k + size]; k += size
        if size < 3: continue
        path = []
        for i, (x, y, cx, cy) in enumerate(seg):
            px, py = seg[i - 1][2:]; kind = kinds[i]
            if kind == 0: x, y = px + x * (cx - px), py + x * (cy - py)
            elif tangents and kind == 2: x, y = onto((x, y), (px, py), (cx, cy))
            elif tangents and kind == 3: nx, ny = seg[(i + 1) % size][2:]; x, y = onto((x, y), (px, py), (nx, ny))
            elif tangents and kind == 4: qx, qy = seg[i - 2][2:]; x, y = onto((x, y), (qx, qy), (cx, cy))
            path.append([x, y, cx, cy])
        out.append(path)
    return out

def onto(p, a, b):
    dx, dy = b[0] - a[0], b[1] - a[1]; l = dx * dx + dy * dy
    if l == 0: return p
    t = max(0, min(1, ((p[0] - a[0]) * dx + (p[1] - a[1]) * dy) / l)); return a[0] + t * dx, a[1] + t * dy

ONE = (0.0, 0.0, 0.0)   # a turn, and then a move
def then(a, b):         # first a, then b
    c, s = math.cos(b[0]), math.sin(b[0]); return a[0] + b[0], a[1] * c - a[2] * s + b[1], a[1] * s + a[2] * c + b[2]
def apply(t, x, y): c, s = math.cos(t[0]), math.sin(t[0]); return x * c - y * s + t[1], x * s + y * c + t[2]

def part_way(turn, x, y, w):
    if abs(turn) < 1e-9: return w * turn, w * x, w * y
    f = (1 - cmath.exp(1j * w * turn)) / (1 - cmath.exp(1j * turn)) * complex(x, y); return w * turn, f.real, f.imag

LOG = []
SAID = []
def outline(i, values, moves, way, depth=0, trail=(), trail_rows=()):
    """values: of all axes of this tree, own first. moves: of the parts of this tree, own first."""
    a, _ = part(i); kind, n = struct.unpack_from('<HH', h, a)
    if kind & 1 == 0:
        some = shape(a, values, way['tangents']); LOG.extend((i, trail_rows, moves[0], values[:n], struct.unpack_from('<4H', h, a)[2:], list(h[a + 8 + 2 * struct.unpack_from('<H', h, a + 4)[0]:][:struct.unpack_from('<H', h, a + 6)[0]])) for _ in some)
        return [[[*apply(moves[0], *p[:2]), *apply(moves[0], *p[2:])] for p in path] for path in some]
    x = struct.unpack_from('<18H', h, a); W = weights(values[:n])
    values, moves = list(values) + [0.0] * (x[4] - len(values)), list(moves) + [ONE] * (x[3] - len(moves))
    starts = struct.unpack_from(f'<{2 * n + 1}H', h, a + 4 * x[13]); at = a + 4 * x[13] + 2 * (2 * n + 1); mrows = struct.unpack_from(f'<{x[6]}H', h, at); erows = struct.unpack_from(f'<{x[7]}H', h, at + 2 * x[6])
    for r, v in zip(mrows, struct.unpack_from(f'<{x[6]}f', h, a + 4 * x[14])): values[n + r] += v
    ev = struct.unpack_from(f'<{x[7]}f', h, a + 4 * x[15])
    for c in range(2 * n):
        if W[c]:
            for k in range(starts[c], starts[c + 1]): values[n + erows[k]] += W[c] * ev[k]
    turn, move, eturn, emove = [0.0] * x[3], [[0.0, 0.0] for _ in range(x[3])], [0.0] * x[3], [[0.0, 0.0] for _ in range(x[3])]
    at = a + 4 * x[16]; md = struct.unpack_from(f'<{2 * x[8]}f', h, at); at += 8 * x[8]; ed = struct.unpack_from(f'<{2 * x[10]}f', h, at); at += 8 * x[10]; ei = struct.unpack_from(f'<{2 * x[10]}H', h, at); at += 4 * x[10]; mi = struct.unpack_from(f'<{x[8]}H', h, at)
    for k, r in enumerate(mi): move[r][0] += md[2 * k]; move[r][1] += md[2 * k + 1]
    for k in range(x[10]): r, c = ei[2 * k:2 * k + 2]; emove[r][0] += W[c] * ed[2 * k]; emove[r][1] += W[c] * ed[2 * k + 1]
    at = a + 4 * x[17]; md = struct.unpack_from(f'<{x[9]}f', h, at); at += 4 * x[9]; ed = struct.unpack_from(f'<{x[11]}f', h, at); at += 4 * x[11]; ei = struct.unpack_from(f'<{2 * x[11]}H', h, at); at += 4 * x[11]; mi = struct.unpack_from(f'<{x[9]}H', h, at)
    for k, r in enumerate(mi): turn[r] += md[k]
    for k in range(x[11]): r, c = ei[2 * k:2 * k + 2]; eturn[r] += W[c] * ed[k]
    had_of = list(moves[1:]); parts_of = {}
    for k, r in enumerate(struct.unpack_from(f'<{x[8]}H', h, a + 4 * x[16] + 8 * x[8] + 12 * x[10])): parts_of.setdefault(r, []).append(('middle moves', *struct.unpack_from('<2f', h, a + 4 * x[16] + 8 * k)))
    for k in range(x[10]):
        r, c = struct.unpack_from('<2H', h, a + 4 * x[16] + 8 * x[8] + 8 * x[10] + 4 * k)
        if W[c]: parts_of.setdefault(r, []).append((f'extreme {c} by {W[c]:.6f} moves', *struct.unpack_from('<2f', h, a + 4 * x[16] + 8 * x[8] + 8 * k)))
    for k, r in enumerate(struct.unpack_from(f'<{x[9]}H', h, a + 4 * x[17] + 4 * x[9] + 8 * x[11])): parts_of.setdefault(r, []).append(('middle turns', *struct.unpack_from('<f', h, a + 4 * x[17] + 4 * k)))
    for k in range(x[11]):
        r, c = struct.unpack_from('<2H', h, a + 4 * x[17] + 4 * x[9] + 4 * x[11] + 4 * k)
        if W[c]: parts_of.setdefault(r, []).append((f'extreme {c} by {W[c]:.6f} turns', *struct.unpack_from('<f', h, a + 4 * x[17] + 4 * x[9] + 4 * k)))
    SAID.append((i, trail_rows, parts_of))
    each = {}
    at = a + 4 * x[16] + 8 * x[8]
    for k in range(x[10]):
        r, c = struct.unpack_from('<2H', h, at + 8 * x[10] + 4 * k); e = each.setdefault(r, {}).setdefault(c, [0.0, 0.0, 0.0]); u, v = struct.unpack_from('<2f', h, at + 8 * k); e[1] += u; e[2] += v
    at = a + 4 * x[17] + 4 * x[9]
    for k in range(x[11]):
        r, c = struct.unpack_from('<2H', h, at + 4 * x[11] + 4 * k); each.setdefault(r, {}).setdefault(c, [0.0, 0.0, 0.0])[0] += struct.unpack_from('<f', h, at + 4 * k)[0]
    for r in range(x[3] - 1):
        ends = ONE
        for c in sorted(each.get(r, {})):
            if not W[c]: continue
            one = part_way(*each[r][c], W[c]) if way['centre'] else tuple(W[c] * q for q in each[r][c])
            ends = tuple(p + q for p, q in zip(ends, one)) if way['ends'] == 'sum' else then(ends, one) if way['ends'] == 'one after the other' else then(one, ends)
        own = then(ends, (turn[r], *move[r])) if way['middle'] == 'after' else then((turn[r], *move[r]), ends)
        had = moves[1 + r]
        moves[1 + r] = {'above, own': lambda: then(had, own), 'own, above': lambda: then(own, had), 'sums': lambda: (had[0] + own[0], had[1] + own[1], had[2] + own[2]),
            'turns first': lambda: (had[0] + own[0], *apply((0, had[1], had[2]), *apply((had[0], 0, 0), own[1], own[2]))), 'own turned': lambda: (had[0] + own[0], *apply((0, own[1], own[2]), *apply((own[0], 0, 0), had[1], had[2])))}[way['nested']]()
    out = []
    for k in range(x[2]):
        sub, r, ax = struct.unpack_from('<IHH', h, a + 4 * x[12] + 8 * k); b, _ = part(sub); kd, m = struct.unpack_from('<HH', h, b)
        size, tree = (struct.unpack_from('<HH', h, b + 6) if kd & 1 else (1, m))
        mine = list(moves[1 + r:1 + r + size]); mine[0] = then(mine[0], moves[0])
        out += outline(sub, values[n + ax:n + ax + tree], mine, way, depth + 1, trail + ((i, [tuple(round(q, 4) for q in m) for m in [(turn[r], *move[r]), had_of[r]]]),), trail_rows + ((i, r),))
    return out

def spots(paths):
    """Many points along the curves, to compare shapes whatever their points are."""
    out = []
    for p in paths:
        for i, (x, y, cx, cy) in enumerate(p):
            nx, ny = p[(i + 1) % len(p)][:2]
            for t in (0, .25, .5, .75): out.append(((1 - t) ** 2 * x + 2 * t * (1 - t) * cx + t * t * nx, (1 - t) ** 2 * y + 2 * t * (1 - t) * cy + t * t * ny))
    return out

def far(a, b):
    if not a or not b: return (1e9, 1e9)
    grid = {}
    for p in b: grid.setdefault((math.floor(p[0]), math.floor(p[1])), []).append(p)
    def one(x, y):
        i, j = math.floor(x), math.floor(y); near = min(((x - u) ** 2 + (y - v) ** 2 for di in (-1, 0, 1) for dj in (-1, 0, 1) for u, v in grid.get((i + di, j + dj), ())), default=9)
        return (near if near <= 1 else min((x - u) ** 2 + (y - v) ** 2 for u, v in b)) ** .5
    d = sorted(one(x, y) for x, y in a); return d[-1], d[len(d) // 2]

if __name__ == '__main__':
    kinds = {}
    for i in range(0, glyphs, 97): kinds.setdefault(struct.unpack_from('<H', h, part(i)[0])[0] & 1, []).append(i)
    print('glyphs that are', {('composites' if k else 'shapes'): len(v) for k, v in kinds.items()}); print(' ', describe(wanted[0]['glyphs'][0]['id'])[:1500])
    AV = T['avar'][0]; at = AV + 8; maps = []
    for _ in range(u16(font, AV + 6)):
        n = u16(font, at); maps.append([(struct.unpack_from('>h', font, at + 2 + 4 * k)[0] / 16384, struct.unpack_from('>h', font, at + 4 + 4 * k)[0] / 16384) for k in range(n)]); at += 2 + 4 * n
    print('avar', maps)
    def place(axis, v):
        lo, d, hi = [struct.unpack_from('>i', font, F + u16(font, F + 4) + 20 * axis + 4 + 4 * k)[0] / 65536 for k in range(3)]; x = max(lo, min(hi, v)); x = 0 if x == d else (x - d) / (d - lo) if x < d else (x - d) / (hi - d); m = maps[axis]
        for (a, b), (c, e) in zip(m, m[1:]):
            if a <= x <= c and c > a: return b + (x - a) / (c - a) * (e - b)
        return x
    way = dict(nested='above, own', tangents=True)
    I = F + u16(font, F + 4) + 20 * axes
    print('named:', [[struct.unpack_from('>i', font, I + k * u16(font, F + 14) + 4 + 4 * j)[0] / 65536 for j in range(axes)] for k in range(u16(font, F + 12))])
    def rigid(a, b):
        n = len(a); ax, ay = sum(p[0] for p in a) / n, sum(p[1] for p in a) / n; bx, by = sum(p[0] for p in b) / n, sum(p[1] for p in b) / n
        c = sum((p[0] - ax) * (q[0] - bx) + (p[1] - ay) * (q[1] - by) for p, q in zip(a, b)); d = sum((p[0] - ax) * (q[1] - by) - (p[1] - ay) * (q[0] - bx) for p, q in zip(a, b)); t = math.atan2(d, c)
        m = (t, bx - ax * math.cos(t) + ay * math.sin(t), by - ax * math.sin(t) - ay * math.cos(t)); return max(math.dist(apply(m, *p), q) for p, q in zip(a, b)), m
    print('where the weights lie by the font itself:', {v: round(place(1, v), 5) for v in (100, 200, 300, 400, 500, 600)})
    for face_no in range(20, 22):
        try: X = tables(face_no); X['avar']
        except Exception: break
        a = X['avar'][0]; f = X['fvar'][0]; n = X['name'][0]; name = [font[n + u16(font, n + 4) + u16(font, n + 6 + 12 * k + 10):][:u16(font, n + 6 + 12 * k + 8)].decode('utf-16-be' if u16(font, n + 6 + 12 * k) != 1 else 'latin1', 'replace') for k in range(u16(font, n + 2)) if u16(font, n + 6 + 12 * k + 6) in (4, 6)][:2]
        print(face_no, name, font[a:a + X["avar"][1]].hex()[:180] if face_no < 2 else (font[a:a + X['avar'][1]] == font[AV:AV + T['avar'][1]]), [struct.unpack_from('>i', font, f + u16(font, f + 4) + 20 + 4 + 4 * k)[0] / 65536 for k in range(3)])
    for way in [dict(nested='above, own', tangents=True, centre=True, ends=e, middle=m) for m in ('after', 'before') for e in ('sum', 'one after the other', 'the last first')] + [dict(nested='above, own', tangents=True, centre=False, ends='sum', middle='after')]:
        print('=====', way)
        for w in wanted:
            c = {'PingFangSC-Regular': -.3, 'PingFangSC-Semibold': .2, 'PingFangSC-Ultralight': -1, 'PingFangSC-Medium': 0, 'PingFangSC-Thin': -.8, 'PingFangSC-Light': -.6}[w['name']]; r = []
            for g in w['glyphs']:
                LOG.clear(); SAID.clear(); r.append((far([tuple(q) for q in g['spots']], spots(outline(g['id'], [0, c, 0], [ONE], way)))[0], g['id'], chr(g['char'])))
            r.sort(); print(f"--- {w['name']}: middle {r[len(r) // 2][0]:.4f}, the worst {r[-1][0]:.4f} {r[-1][2]}, {sum(x[0] > .05 for x in r)} of {len(r)} more than .05 off, {sum(x[0] > .01 for x in r)} more than .01: {[(round(x[0], 3), x[2]) for x in r if x[0] > .01][-12:]}", flush=True)
