import sys
from PIL import Image, ImageChops
a, b = (Image.open(f).convert('RGB') for f in sys.argv[1:3]); k = a.size[0] / 2256 if a.size[0] > 2400 else 1
print(f'  {a.size} and {b.size}', end=': ')
if a.size != b.size: w, h = min(a.size[0], b.size[0]), min(a.size[1], b.size[1]); a, b = a.crop((0, 0, w, h)), b.crop((0, 0, w, h))
d = ImageChops.difference(a, b); box = d.getbbox()
if not box: print('the same in every point'); sys.exit()
bad = []; s = 32 * k
for r in range(int(a.size[1] / s)):
    for c in range(70):
        x, y = 8 * k + c * s, 8 * k + r * s; e = d.crop((int(x), int(y), int(x + s), int(y + s))); m = max(v for _, v in e.getextrema())
        if m: bad.append((r, c, m))
print(f'{len(bad)} cells are not the same, {sum(1 for x in bad if x[2] > 60)} of them by more than 60 of 255; the first: {bad[:8]}')
