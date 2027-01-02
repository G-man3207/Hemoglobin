import struct, sys, glob, os
u = lambda x, o, f='H': struct.unpack_from('>' + f, x, o)[0] if o + struct.calcsize('>' + f) <= len(x) else 0
def fonts(p):
    d = open(p, 'rb').read(); starts = [u(d, 12 + 4 * i, 'I') for i in range(u(d, 8, 'I'))] if d[:4] == b'ttcf' else [0]
    for at in starts: yield {d[at + 12 + 16 * i:at + 16 + 16 * i].decode('latin1'): d[u(d, at + 20 + 16 * i, 'I'):u(d, at + 20 + 16 * i, 'I') + u(d, at + 24 + 16 * i, 'I')] for i in range(u(d, at + 4))}
def names(n, ids):
    s = u(n, 4); out = []
    for i in range(u(n, 2)):
        p, e, l, k, z, o = struct.unpack_from('>6H', n, 6 + 12 * i)
        if k in ids: raw = n[s + o:s + o + z]; out.append(f"{k}: {p}/{e}/{l:x} {raw.decode('utf-16-be', 'replace') if p in (0, 3) else raw.decode('mac_roman', 'replace')}")
    return out
def track(t):
    at = u(t, 6)
    if not at: return 'no horizontal one'
    n, z, f = u(t, at), u(t, at + 2), u(t, at + 4, 'I'); sizes = [round(u(t, f + 4 * i, 'i') / 65536, 2) for i in range(z)]
    return f'sizes {sizes} ' + '; '.join(f"track {u(t, at + 8 + 8 * i, 'i') / 65536} name {u(t, at + 12 + 8 * i)}: {[u(t, u(t, at + 14 + 8 * i) + 2 * k, 'h') for k in range(z)]}" for i in range(n))
for p in [q for a in sys.argv[1:] for q in glob.glob(a.replace('[fc]', '?')) or [a]]:
    if not os.path.exists(p): print('no', p); continue
    for i, b in enumerate(fonts(p)):
        o = b.get('OS/2', b''); c = b.get('cmap', b''); h = b.get('hhea', b'')
        print(f"{os.path.basename(p)} #{i} units {u(b['head'], 18)} tables {' '.join(b)} | os2 v{u(o, 0)} weight {u(o, 4)} width {u(o, 6)} panose {list(o[32:42])} selection {u(o, 62):x} first {u(o, 64):x} last {u(o, 66):x} typo {[u(o, k, 'h') for k in (68, 70, 72)]} win {[u(o, k) for k in (74, 76)]} | hhea {[u(h, k, 'h') for k in (4, 6, 8)]} | cmap {[(u(c, 4 + 8 * k), u(c, 6 + 8 * k), u(c, u(c, 8 + 8 * k, 'I'))) for k in range(u(c, 2))]}")
        print('    ', ' || '.join(names(b.get('name', b''), (1, 2, 4, 16, 17)))[:900])
        if 'trak' in b: print('     trak:', track(b['trak']))
print('--- all with trak'); seen = 0
for p in sorted(glob.glob('/System/Library/Fonts/**/*.tt[fc]', recursive=True) + glob.glob('/System/Library/Fonts/**/*.otf', recursive=True)):
    try:
        for i, b in enumerate(fonts(p)):
            if 'trak' in b and i == 0: print(os.path.basename(p), 'units', u(b['head'], 18), track(b['trak'])[:420])
    except Exception as e: print(p, e)
