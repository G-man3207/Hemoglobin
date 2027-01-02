import struct, sys, glob
def fonts(d):
    if d[:4] == b'ttcf': n = struct.unpack('>I', d[8:12])[0]; return [struct.unpack('>I', d[12 + 4 * i:16 + 4 * i])[0] for i in range(n)]
    return [0]
seen = set()
for p in sorted(glob.glob('/System/Library/Fonts/**/*.tt*', recursive=True) + glob.glob('/System/Library/Fonts/**/*.otf', recursive=True) + glob.glob('/Library/Fonts/*')):
    try: d = open(p, 'rb').read()
    except OSError: continue
    for k, o in enumerate(fonts(d)):
        n = struct.unpack('>H', d[o + 4:o + 6])[0]; t = {d[o + 12 + 16 * i:o + 16 + 16 * i]: struct.unpack('>II', d[o + 20 + 16 * i:o + 28 + 16 * i]) for i in range(n)}
        if b'trak' not in t: continue
        a, size = t[b'trak']; x = d[a:a + size]; upem = struct.unpack('>H', d[t[b'head'][0] + 18:t[b'head'][0] + 20])[0]
        h = struct.unpack('>H', x[6:8])[0]
        if not h: print(p, k, 'no horizontal'); continue
        tracks, sizes, at = struct.unpack('>HHI', x[h:h + 8]); zs = [struct.unpack('>i', x[at + 4 * i:at + 4 * i + 4])[0] / 65536 for i in range(sizes)]
        out = []
        for i in range(tracks):
            v, name, off = struct.unpack('>iHH', x[h + 8 + 8 * i:h + 16 + 8 * i]); out.append((v / 65536, [struct.unpack('>h', x[off + 2 * j:off + 2 * j + 2])[0] for j in range(sizes)]))
        key = (p.split('/')[-1], str(out)); 
        if key in seen: continue
        seen.add(key); print(p.split('/')[-1], k, 'upem', upem, 'sizes', zs, 'tracks', out if len(str(out)) < 900 else [(v, r) for v, r in out if v == 0] , 'tables', ' '.join(sorted(x.decode() for x in t)))
