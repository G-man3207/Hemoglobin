import struct, sys, collections
d = open(sys.argv[1], 'rb').read(); u16 = lambda o: struct.unpack_from('>H', d, o)[0]; u32 = lambda o: struct.unpack_from('>I', d, o)[0]; i16 = lambda o: struct.unpack_from('>h', d, o)[0]; u24 = lambda o: d[o] << 16 | d[o + 1] << 8 | d[o + 2]
T = {}
for i in range(u16(4)): e = 12 + 16 * i; T[d[e:e + 4].decode()] = (u32(e + 8), u32(e + 12))
o = T['OS/2'][0]; print('OS/2 version', u16(o), 'x', i16(o + 86), 'cap', i16(o + 88), 'units', u16(T['head'][0] + 18), 'glyphs', u16(T['maxp'][0] + 4))
c, size = T['COLR']; print('COLR', size, 'version', u16(c))
if u16(c) == 0: sys.exit()
bases, layers, clips = c + u32(c + 14), c + u32(c + 18), c + u32(c + 22); n, count = u32(bases), u32(layers); print('bases', bases - c, n, 'layers', layers - c, count, 'clips', clips - c)
P = [(u16(bases + 4 + 6 * i), bases + u32(bases + 6 + 6 * i)) for i in range(n)]
print('kinds of the first', collections.Counter(d[p] for g, p in P), 'all before the layers', all(p + 6 <= layers for g, p in P))
off = [u32(layers + 4 + 4 * i) for i in range(count)]; print('one behind the other', all(a < b for a, b in zip(off, off[1:])), 'first', off[0], 'after the list', 4 + 4 * count, 'last ends before the clips', layers + off[-1] < clips)
kinds = collections.Counter(); most = 0; far = 0
def walk(p, lo, hi, depth=0):
    global far
    k = d[p]; kinds[k] += 1
    if not lo <= p < hi: far += 1
    if k in (2, 3): return
    if k in (4, 5, 6, 7, 8, 9):
        line = p + u24(p + 1)
        if not lo <= line or line + 3 + 6 * u16(line + 1) > hi: far += 1
        return
    if k == 10: return walk(p + u24(p + 1), lo, hi, depth + 1)
    if k == 11 or k == 1: return
    if k == 32: walk(p + u24(p + 1), lo, hi, depth + 1); return walk(p + u24(p + 5), lo, hi, depth + 1)
    if 12 <= k <= 31: return walk(p + u24(p + 1), lo, hi, depth + 1)
for i in range(count): walk(layers + off[i], layers + off[i], layers + off[i + 1] if i + 1 < count else clips)
print('kinds of paint', dict(kinds), 'nodes outside of their layer', far)
spans = []; shared = collections.Counter()
for g, p in P:
    if d[p] == 1: f, m = u32(p + 2), d[p + 1]; shared[f] += 1; spans.append((layers + off[f + m] if f + m < count else clips) - layers - off[f])
print('layers a glyph, most', max(d[p + 1] for g, p in P), 'bytes a glyph, most', max(spans), 'sum', sum(spans), 'the same first layer', sum(1 for x in shared.values() if x > 1), 'same first and other count', len({(u32(p + 2), d[p + 1]) for g, p in P}) - len({u32(p + 2) for g, p in P}))
