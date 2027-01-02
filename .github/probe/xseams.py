import struct, sys
data, H = open(sys.argv[1], 'rb').read(), int(sys.argv[2]); size = 8 + 4 * H
def imul(a, b): return (a * b) & 0xFFFFFFFF
def rnd(i): x = (i * 2654435761 + 12345) & 0xFFFFFFFF; x ^= x >> 15; x = imul(x, 0x2c1b3c6d); x ^= x >> 12; return x / 4294967296
first = [90 + int(rnd(i) * 520) for i in range(900)]; full = [h + (60 + int(rnd(i + 5000) * 380) if i % 3 == 1 else 0) for i, h in enumerate(first)]
P = [(struct.unpack_from('d', data, i * size)[0], struct.unpack_from(f'{H}I', data, i * size + 8)) for i in range(len(data) // size)]
def look(rows):
    wrong, last, blank, blanks, begin = [], None, 0, 0, None
    for y, v in enumerate(rows):
        if v >> 23 != 1 or v == 0xFFFFFF: blank += 1; blanks += 1; continue
        c, o = v >> 12 & 1023, v & 4095
        if begin is None: begin = (c, o - y)
        if last:
            a, p = last
            if blank: wrong.append(f'{blank} empty rows at {y - blank} between {a}:{p} and {c}:{o}')
            elif c == a and o != p + 1 or c != a and (c != a + 1 or o != 0 or a > 899 or p + 1 not in (first[a], full[a])): wrong.append(f'at {y}: {a}:{p} then {c}:{o}')
        last = c, o; blank = 0
    return wrong, blanks, begin
bad, held, back, empty, moves, before, t0 = [], 0, [], 0, [], None, P[0][0] if P else 0
for k, (t, rows) in enumerate(P):
    wrong, blanks, begin = look(rows); dt = min((P[k + 1][0] if k + 1 < len(P) else t + 16) - t, 1000)
    if wrong: bad.append((t - t0, dt, wrong)); held += dt
    if blanks > 8: empty += 1
    if begin and before and begin[0] == before[0] and begin[1] < before[1]: back.append((round(t - t0), before[1] - begin[1]))
    if begin: before = begin
    if k: moves.append(t - P[k - 1][0])
moves.sort(); print(f"{sys.argv[3]}: {len(P)} pictures, {len(bad)} torn, for {held:.0f} ms together; {empty} with empty rows, {len(back)} steps back; {sum(x > 50 for x in moves[:-1])} pauses of more than 50 ms, from picture to picture {moves[len(moves) // 2] if moves else 0:.1f} ms in the middle; the last begins with cell {before}")
for t, dt, wrong in bad[:4]: print(f'    {t:.0f} ms, for {dt:.0f}: ' + '; '.join(wrong[:2]))
if back: sizes = sorted(b for _, b in back); print(f'    steps back by {sizes[len(sizes) // 2]} rows in the middle, {sizes[-1]} at the most: ' + ', '.join(f'{b} at {t}' for t, b in back[:12]))
