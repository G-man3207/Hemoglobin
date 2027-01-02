import struct, sys
d = open(sys.argv[1], 'rb').read(); at = struct.unpack('>I', d[12:16])[0] if d[:4] == b'ttcf' else 0
t = {d[at + 12 + 16 * i:at + 16 + 16 * i].decode(): struct.unpack('>II', d[at + 20 + 16 * i:at + 28 + 16 * i]) for i in range(struct.unpack('>H', d[at + 4:at + 6])[0])}
b = {k: d[o:o + n] for k, (o, n) in t.items()}; u = lambda x, o, f='H': struct.unpack_from('>' + f, x, o)[0]
print('tables', ' '.join(f'{k}:{len(v)}' for k, v in b.items())); print('units', u(b['head'], 18), 'hhea', [u(b['hhea'], i, 'h') for i in (4, 6, 8)], 'flags of sbix', u(b['sbix'], 2), 'os2', [u(b['OS/2'], i, 'h') for i in (68, 70, 72, 74, 76)] if 'OS/2' in b else '')
cmap = b['cmap']; g = {}
for i in range(u(cmap, 2)):
    o = u(cmap, 8 + 8 * i, 'I')
    if u(cmap, o) == 12:
        for k in range(u(cmap, o + 12, 'I')):
            a, z, s = struct.unpack_from('>III', cmap, o + 16 + 12 * k)
            for c in (0x1F600, 0x2764, 0x1F680, 0x1F1F8):
                if a <= c <= z: g[c] = s + c - a
print('trak' in b and 'it has a table trak'); n = u(b['hhea'], 34)
for c, i in g.items():
    long = u(b['head'], 50); lo = b.get('loca', b''); f, e = (u(lo, 4 * i, 'I'), u(lo, 4 * i + 4, 'I')) if long else (2 * u(lo, 2 * i), 2 * u(lo, 2 * i + 2))
    box = struct.unpack_from('>hhhhh', b['glyf'], f) if e > f else None; m = min(i, n - 1); print(hex(c), 'glyph', i, 'contours and box', box, 'advance', u(b['hmtx'], 4 * m), 'side', u(b['hmtx'], 4 * m + 2, 'h'), end=' strikes ')
    for k in range(u(b['sbix'], 4, 'I')):
        s = u(b['sbix'], 8 + 4 * k, 'I'); p = s + u(b['sbix'], s + 4 + 4 * i, 'I'); print(u(b['sbix'], s), struct.unpack_from('>hh', b['sbix'], p), b['sbix'][p + 4:p + 8], struct.unpack_from('>II', b['sbix'], p + 24) if b['sbix'][p + 4:p + 8] == b'png ' else '', end='; ')
    print()
