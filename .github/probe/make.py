#!/usr/bin/env python3
# make.py: writes ink.html beside it: in all 256 greys (dark ones on white, light ones on black) a wedge whose uppermost row covers its pixels by a 64th more from one to the next, and a slanted bar whose sides cover
# them from left and right by a twelfth more from row to row. `?grey`: letters without colours, which a browser keeps in 256 steps and not in 32. ../ink-read.py reads the photos that ask.ps1 takes of it.
import base64, io, os
from fontTools.fontBuilder import FontBuilder
from fontTools.pens.ttGlyphPen import TTGlyphPen
def shape(*points):
    p = TTGlyphPen(None); p.moveTo(points[0]); [p.lineTo(q) for q in points[1:]]; p.closePath(); return p.glyph()
X0, Y0, W, H, N = 20, 20, 90, 16, 20
g = {'.notdef': shape((0, 0), (0, 100), (100, 100), (100, 0)), 'W': shape((0, 0), (0, 256), (2048, 288), (2048, 0)), 'V': shape((0, 0), (32, 384), (224, 384), (192, 0))}
f = FontBuilder(1024, isTTF=True); f.setupGlyphOrder(list(g)); f.setupCharacterMap({87: 'W', 86: 'V'}); f.setupGlyf(g); f.setupHorizontalMetrics({'.notdef': (500, 0), 'W': (2176, 0), 'V': (256, 0)})
f.setupHorizontalHeader(ascent=768, descent=-256); f.setupNameTable({'familyName': 'Wedge', 'styleName': 'Regular'}); f.setupOS2(sTypoAscender=768, sTypoDescender=-256, usWinAscent=768, usWinDescent=256); f.setupPost(); b = io.BytesIO(); f.save(b)
open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'ink.html'), 'w').write('''<!doctype html><meta charset=utf-8><title>ink</title><style>@font-face { font-family: Wedge; src: url(data:font/ttf;base64,''' + base64.b64encode(b.getvalue()).decode() + f''') }}
.grey p {{ will-change: transform }} html, body {{ margin: 0; background: #fff; overflow: hidden }} #mark {{ position: absolute; left: 0; top: 0; width: 8px; height: 8px; background: #f0f }} div {{ position: absolute; width: {W}px; height: {H}px }} p {{ position: absolute; left: 4px; top: -9px; margin: 0; font: 32px/32px Wedge; white-space: pre }}</style><body><div id=mark></div><script>
if (location.search === '?grey') document.body.className = 'grey'
for (let v = 0; v < 256; v++) {{ const d = document.createElement('div'), p = document.createElement('p'); d.style.left = {X0} + v % {N} * {W} + 'px'; d.style.top = {Y0} + Math.floor(v / {N}) * {H} + 'px'; d.style.background = v < 128 ? '#fff' : '#000'; p.style.color = `rgb(${{v}},${{v}},${{v}})`; p.textContent = 'WV'; d.append(p); document.body.append(d) }}
</script>''')
