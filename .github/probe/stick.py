"""stick.py PICTURE X TOP HIGH SCALE: whether a page of stick.html is on the screen as it should be: each row of one column, from the first of the page on. Says where the page stands and how many rows are wrong."""
import sys
import numpy as np
from PIL import Image
name, X, TOP, HIGH, K = sys.argv[1], int(sys.argv[2]), int(sys.argv[3]), int(sys.argv[4]), int(sys.argv[5])
a = np.asarray(Image.open(name).convert('RGB')).astype(np.int32)[TOP * K:(TOP + HIGH) * K:K, X * K]
i = np.arange(6000); C = np.stack([(i >> 8) * 8 + 4, (i >> 4 & 15) * 16 + 8, (i & 15) * 16 + 8], 1); HEAD = np.array([0x12, 0x34, 0x56])
PAGE = np.full((6000 // 9 * 400 + 800, 3), 255)
for k in range(6000): y = k // 9 * 400 + 40 + k % 9 * 40; PAGE[y:y + 40] = C[k]
def right(at):
    out = PAGE[at:at + HIGH].copy()
    for k in range(max(at // 400 - 1, 0), (at + HIGH) // 400 + 1):
        y = min(max(k * 400 - at, 0), k * 400 + 360 - at); out[max(y, 0):max(y + 40, 0)] = HEAD
    return out
near = lambda x, y: np.abs(x - y).max(1) <= 7
row = a[HIGH // 2]; found = np.nonzero(near(C, row))[0]; tries = {k // 9 * 400 + 40 + k % 9 * 40 + d - HIGH // 2 for k in found for d in range(40)} if len(found) else set()
tries = [t for t in tries if 0 <= t < len(PAGE) - HIGH]
if not tries: print(f'{name.split("/")[-1]}: no page there'); sys.exit()
at = max(tries, key=lambda t: near(a, right(t)).sum()); bad = np.nonzero(~near(a, right(at)))[0]
print(f'{name.split("/")[-1]}: at {at}, {len(bad)} rows wrong' + (f', from {bad[0]} to {bad[-1]}: {a[bad[0]].tolist()}' if len(bad) else ''))
