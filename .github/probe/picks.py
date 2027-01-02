import struct, sys, zlib
def png(path):
    d = open(path, 'rb').read(); at, idat = 8, b''
    while at < len(d):
        n, kind = struct.unpack('>I4s', d[at:at + 8]); body = d[at + 8:at + 8 + n]; at += 12 + n
        if kind == b'IHDR': w, h, depth, color = struct.unpack('>IIBB', body[:10])
        if kind == b'IDAT': idat += body
    raw = zlib.decompress(idat); k = {2: 3, 6: 4}[color] * depth // 8; rows = []; last = bytearray(w * k); at = 0
    for _ in range(h):
        f = raw[at]; row = bytearray(raw[at + 1:at + 1 + w * k]); at += 1 + w * k
        for i in range(w * k):
            a, b, c = row[i - k] if i >= k else 0, last[i], last[i - k] if i >= k else 0
            if f == 1: row[i] = row[i] + a & 255
            elif f == 2: row[i] = row[i] + b & 255
            elif f == 3: row[i] = row[i] + (a + b >> 1) & 255
            elif f == 4: p = a + b - c; q = min((abs(p - a), 0, a), (abs(p - b), 1, b), (abs(p - c), 2, c))[2]; row[i] = row[i] + q & 255
        rows.append(row); last = row
    return w, h, k, depth // 8, rows
w, h, k, step, rows = png(sys.argv[1]); X, Y = int(sys.argv[2]), int(sys.argv[3]); s = 2 if w > 1500 else 1
Y = next((y - 80 for y in range(Y, h // s - 1) if (lambda c: c[0] > 130 and c[1] < 60 and c[2] < 60)([rows[y * s][(X + 280) * s * k + i * step] for i in range(3)])), Y + 80)
if len(sys.argv) > 4: print(Y); sys.exit()
at = lambda x, y: tuple(rows[(Y + y) * s][(X + x) * s * k + c * step] for c in range(3)); names = ['on white', 'on black', 'yellow on red', 'on grey', 'on black in a dark part', 'a green picture', 'on white, the last']
for i, name in enumerate(names):
    y = i * 40; count = {}
    for yy in range(y + 8, y + 32):
        for x in range(4, 150): c = at(x, yy); count[c] = count.get(c, 0) + 1
    ground = max(count, key=count.get); letters = max(count, key=lambda c: (sum(abs(a - b) for a, b in zip(c, ground)), count[c])); print(f"    {name}: behind #{'%02x%02x%02x' % ground}, letters #{'%02x%02x%02x' % letters}; without: #{'%02x%02x%02x' % at(280, y + 20)}")
