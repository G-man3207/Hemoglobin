import struct, sys
d = open(sys.argv[1], 'rb').read(); u = lambda o, f='I': struct.unpack_from('>' + f, d, o)[0]
def boxes(a, b):
    while a + 8 <= b:
        n, k, h = u(a), d[a + 4:a + 8], 8
        if n == 1: n, h = u(a + 8, 'Q'), 16
        elif n == 0: n = b - a
        yield k, a + h, a + n; a += n
def find(a, b, path):
    for k, x, y in boxes(a, b):
        if k == path[0]: return (x, y) if len(path) == 1 else find(x, y, path[1:])
moov = find(0, len(d), [b'moov'])
for k, x, y in boxes(*moov):
    if k != b'trak' or d[find(x, y, [b'mdia', b'hdlr'])[0] + 8:][:4] != b'vide': continue
    s = find(x, y, [b'mdia', b'minf', b'stbl']); scale = u(find(x, y, [b'mdia', b'mdhd'])[0] + (20 if d[find(x, y, [b'mdia', b'mdhd'])[0]] else 12))
    e = find(*s, [b'stsd'])[0] + 8; n, code = u(e), d[e + 4:e + 8]; w, h = u(e + 32, 'H'), u(e + 34, 'H')
    setup = next(d[a:b] for t, a, b in boxes(e + 86, e + n) if t in (b'avcC', b'hvcC', b'vpcC', b'av1C'))
    z = find(*s, [b'stsz'])[0]; count = u(z + 8); sizes = [u(z + 4) or u(z + 12 + 4 * i) for i in range(count)]
    co = find(*s, [b'stco']); big = co is None; co = co or find(*s, [b'co64']); chunks = [u(co[0] + 8 + i * (8 if big else 4), 'Q' if big else 'I') for i in range(u(co[0] + 4))]
    sc = find(*s, [b'stsc'])[0]; runs = [struct.unpack_from('>III', d, sc + 8 + 12 * i) for i in range(u(sc + 4))]; at, i = [], 0
    for c, o in enumerate(chunks):
        per = [r[1] for r in runs if r[0] <= c + 1][-1]
        for _ in range(per):
            if i < count: at.append(o); o += sizes[i]; i += 1
    ts = find(*s, [b'stts'])[0]; dts, t = [], 0
    for i in range(u(ts + 4)):
        for _ in range(u(ts + 8 + 8 * i)): dts.append(t); t += u(ts + 12 + 8 * i)
    ct = find(*s, [b'ctts']); off = []
    if ct:
        for i in range(u(ct[0] + 4)): off += [u(ct[0] + 12 + 8 * i, 'i')] * u(ct[0] + 8 + 8 * i)
    ss = find(*s, [b'stss']); keys = {u(ss[0] + 8 + 4 * i) for i in range(u(ss[0] + 4))} if ss else set(range(1, count + 1))
    with open(sys.argv[2], 'wb') as f:
        f.write(code + struct.pack('<III', w, h, len(setup)) + setup + struct.pack('<I', count))
        for i in range(count): f.write(struct.pack('<IdI', 1 if i + 1 in keys else 0, (dts[i] + (off[i] if off else 0)) / scale, sizes[i]) + d[at[i]:at[i] + sizes[i]])
    print(sys.argv[2], code.decode(), f'{w}x{h}', count, 'packets,', len(keys), 'keys,', round(sum(sizes) * 8 / (t / scale) / 1e6, 1), 'Mbit/s'); break
