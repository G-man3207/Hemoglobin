#!/usr/bin/python3
"""The frame of a window in a picture of a white screen: how dark its shadow is, how round its corners are, and the numbers for `Shadow` in window/shade.blood that come closest. Needs Pillow and numpy.

frame.py PICTURE...    AT=100,100,800,500 says where the window is, SCALE=1 how many pixels a point has, FIT=ROUND also looks for the numbers of a window with corners that are so round

31 December 2026: percent of the light that is gone so many points from the edge, in front and behind another window. The pixel right at the edge is a line, 22 for all in front.
                                     1     2     4     8     12    16    24    32    corners
GNOME 50.1, Files, all sides         15.3  13.3  9.4   4.7   2.0   0.8   0     0     15, all four
  behind                             5.9   5.5   4.3   2.0   0.4   0     0     0
GNOME 48, Files, left                16.5  15.3  12.2  8.6   5.9   4.3   2.0   0.8   15, all four
Plasma 6.8.4, KWrite, left           39.6  38.0  35.3  29.0  23.1  18.4  10.6  5.5   8, all four
  above, below                       23.9, 54.1             11.4, 37.3   2.4, 20.8
  behind, left                       20.4  20.0  18.0  14.5  12.2  9.4   5.5   2.4
Closest of dark * (1 - d / wide) ^ 2.5, with d from a shape that is `bend` round and lies `fall` lower: GNOME 50.1 to 0.2 on average, Plasma to 1.5.
"""
import os, sys, numpy as np
from PIL import Image
S = float(os.environ.get('SCALE', 1)); X, Y, W, H = (float(v) for v in os.environ.get('AT', '100,100,800,500').split(','))
def away(x, y, round_, fall=0):
    """How far these points are from the window, with corners that are so round and so much lower."""
    across, down = (np.maximum(np.maximum(a + round_ - at, at - b + round_), 0) for a, b, at in ((X, X + W, x), (Y + fall, Y + H + fall, y)))
    return np.hypot(across, down) - round_
for name in sys.argv[1:]:
    dark = 100 - np.asarray(Image.open(name).convert('RGB')).astype(float).mean(2) / 2.55; high, wide = dark.shape
    l, t, r, b = (round(v * S) for v in (X, Y, X + W, Y + H)); mx, my = round((X + W * .37) * S), round((Y + H * .62) * S)
    print(name)
    for side, row in (('left', dark[my, :l][::-1]), ('right', dark[my, r:]), ('above', dark[:t, mx][::-1]), ('below', dark[b:, mx])):
        print(f'  {side:6}', ' '.join(f'{row[int(d * S)]:5.1f}' for d in (0, 1, 2, 3, 4, 6, 8, 12, 16, 20, 24, 28, 32, 40, 48) if int(d * S) < len(row)))
    # The window begins (sqrt(2) - 1) times as far from the corner of its box as that is round. Only a dark one is told from its shadow.
    say = []
    for x, y, right, down in ((l, t, 1, 1), (r - 1, t, -1, 1), (l, b - 1, 1, -1), (r - 1, b - 1, -1, -1)):
        first = next((i for i in range(int(20 * S)) if dark[y + down * i, x + right * i] > 60), 0)
        say.append(f'{first * 2 ** .5 / (2 ** .5 - 1) / S:.0f}')
    print('  corners', *say)
    if 'FIT' not in os.environ: continue
    y, x = (np.mgrid[0:high, 0:wide] + .5) / S; near = away(x, y, float(os.environ['FIT']))
    seen = (near > 1) & (near < 90); x, y, want = x[seen][::7], y[seen][::7], dark[seen][::7]; best = []
    for fall in range(0, 14, 2):
        for bend in range(10, 50, 2):
            d = away(x, y, bend, fall)
            for reach in range(16, 90, 4):
                g = np.clip(1 - (d + fall) / reach, 0, 1) ** 2.5; k = (g * want).sum() / max((g * g).sum(), 1e-9)
                best.append((np.sqrt(((k * g - want) ** 2).mean()), reach, bend, fall, k))
    print('  off by %.2f with wide %d, bend %d, fall %d, dark %.1f' % min(best))
