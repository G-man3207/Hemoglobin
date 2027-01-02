import sys
from PIL import Image
im = Image.open(sys.argv[1]).convert('RGB'); w, h = im.size; p = im.load()
pink = lambda c: c[0] > 200 and c[1] < 90 and c[2] > 200
top = next(((x, y) for y in range(0, h, 1) for x in range(0, w, 3) if pink(p[x, y])), None)
if not top: print('no grid in the picture'); sys.exit()
y = top[1]; x = top[0]
while x > 0 and pink(p[x - 1, y]): x -= 1
right = x
while right + 1 < w and pink(p[right + 1, y]): right += 1
k = (right + 1 - x) / 960; y0 = y
while pink(p[x + 5, y0]): y0 += 1
rows, empty, there = {}, 0, 0
for r in range(25):
    for c in range(40):
        a, b, e, f = round(x + c * 24 * k) + 1, round(y0 + r * 24 * k) + 1, round(x + (c + 1) * 24 * k) - 1, round(y0 + (r + 1) * 24 * k) - 1
        if f >= h or e >= w: continue
        there += 1; ink = sum(765 - sum(p[i, j]) for i in range(a, e, max(1, round(k))) for j in range(b, f, max(1, round(k))))
        if ink < 1500: empty += 1; rows[r] = rows.get(r, 0) + 1
print(f'{empty} of {there} cells are empty' + (f', rows {rows}' if empty else ''))
