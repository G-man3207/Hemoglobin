#!/usr/bin/env python3
"""Writes a page that says how wide accents are in each script. Open it in Chrome:

    tools/accents.py > accents.html

Its fonts have letters of 0.6 em and accents of 0.4 em, and in all but the first a rule makes the accents 0.3 em wider. The page says for a letter of each script in `SCRIPTS`
(engine/font/features.blood) by how much of an em an accent makes it wider: without the rule, with it, and with it in a font that doesn't say what is an accent. Chrome 159 says:

    0.4 0.7 0.7  the nine Indian scripts and Khmer: `Writing.wide`
    0 0.3 0.3    Sinhala, Burmese and those in `WITH_WIDTHS`
    0 0 0        all others, but Hangul, which is wrong here: 0 0.7 0.7
"""
import base64, io, json
from fontTools.feaLib.builder import addOpenTypeFeaturesFromString
from fontTools.fontBuilder import FontBuilder
from fontTools.pens.ttGlyphPen import TTGlyphPen

SCRIPTS = {
    'latn': 'x\u0301', 'grek': 'β\u0301', 'cyrl': 'ж\u0301', 'armn': 'ա\u0301', 'hebr': 'א\u05b0', 'arab': 'ب\u064b', 'syrc': 'ܒ\u0730', 'thaa': 'ހ\u07a6', 'nko ': 'ߊ\u07eb',
    'dev2': 'क\u0902', 'bng2': 'ক\u0981', 'gur2': 'ਕ\u0a02', 'gjr2': 'ક\u0a82', 'ory2': 'କ\u0b01', 'tml2': 'க\u0b82', 'tel2': 'క\u0c4d', 'knd2': 'ಕ\u0cbf', 'mlm2': 'ക\u0d4d', 'sinh': 'ක\u0dca',
    'thai': 'ก\u0e31', 'lao ': 'ກ\u0eb1', 'tibt': 'ཀ\u0f72', 'mym2': 'က\u102d', 'geor': 'ა\u0301', 'hang': '가\u0301', 'ethi': 'ሀ\u135d', 'cher': 'Ꭰ\u0301', 'khmr': 'ក\u17c6', 'mong': 'ᠠ\u18a9',
    'hani': '一\u302a', 'kana': 'か\u3099', 'rohg': '\U00010d00\U00010d24', 'adlm': '\U0001e900\U0001e944',
}

def box(width):
    pen = TTGlyphPen(None)
    pen.moveTo((50, 0)); pen.lineTo((50, 500)); pen.lineTo((width - 50, 500)); pen.lineTo((width - 50, 0)); pen.closePath()
    return pen.glyph()

def font(rule, says):
    names = {ord(c): f'u{ord(c):04X}' for s in SCRIPTS.values() for c in s}
    accents = sorted({names[ord(s[1])] for s in SCRIPTS.values()})
    widths = {n: 400 if n in accents else 600 for n in ['.notdef', *names.values()]}
    b = FontBuilder(1000, isTTF=True)
    b.setupGlyphOrder(list(widths)); b.setupCharacterMap(names); b.setupGlyf({n: box(w) for n, w in widths.items()}); b.setupHorizontalMetrics({n: (w, 50) for n, w in widths.items()})
    b.setupHorizontalHeader(ascent=800, descent=-200); b.setupNameTable({'familyName': 'A'}); b.setupOS2(); b.setupPost()
    text = 'languagesystem DFLT dflt;\n' + ''.join(f'languagesystem {s} dflt;\n' for s in SCRIPTS)
    if says: text += f"table GDEF {{ GlyphClassDef [{' '.join(n for n in widths if n not in accents)}],,[{' '.join(accents)}],; }} GDEF;\n"
    if rule: text += f"feature mark {{ pos [{' '.join(accents)}] 300; }} mark;\n"
    addOpenTypeFeaturesFromString(b.font, text)
    out = io.BytesIO(); b.font.save(out)
    return base64.b64encode(out.getvalue()).decode()

print('<!DOCTYPE html>\n<meta charset=utf-8>\n<title>How wide accents are</title>\n<style>')
for name, data in [('plain', font(False, True)), ('rule', font(True, True)), ('silent', font(True, False))]: print(f'@font-face {{ font-family: {name}; src: url(data:font/ttf;base64,{data}) }}')
print(f'''</style>
<pre id=out></pre>
<script>
const SCRIPTS = {json.dumps(SCRIPTS)}, FONTS = ['plain', 'rule', 'silent']
const width = (text, font) => {{
  const s = document.createElement('span')
  s.style.cssText = `position: absolute; font: 100px ${{font}}`; s.textContent = text; document.body.append(s)
  const w = s.getBoundingClientRect().width
  s.remove()
  return w
}}
Promise.all(FONTS.map(f => document.fonts.load('100px ' + f))).then(() => {{
  out.textContent = window.RESULT = Object.entries(SCRIPTS).map(([script, text]) => script + ' ' + FONTS.map(f => Math.round(width(text, f) - width([...text][0], f)) / 100).join(' ')).join('\\n')
  document.title = 'done'
}})
</script>''')
