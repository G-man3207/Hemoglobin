#!/bin/bash
sw_vers | tail -2; python3 -m venv /tmp/v > /dev/null && /tmp/v/bin/pip -q install fonttools 2>&1 | tail -1; cat > /tmp/who.py <<'PY'
import glob, os
from fontTools.ttLib import TTFont, TTCollection
from fontTools.varLib.instancer import instantiateVariableFont
signs = 'ₕₙ₼₿ℓ℮∕∙⧵⸱⭘🄁🅏'; found = {c: [] for c in signs}
for folder in ('/System/Library/Fonts', '/Library/Fonts', os.path.expanduser('~/Library/Fonts'), '/System/Library/PrivateFrameworks/FontServices.framework/Resources/Reserved'):
    for path in sorted(glob.glob(folder + '/**/*', recursive=True)):
        if not path.lower().endswith(('.ttf', '.otf', '.ttc', '.otc')): continue
        try: faces = TTCollection(path, lazy=True).fonts if path.lower().endswith('c') else [TTFont(path, lazy=True)]
        except Exception as e: print('  cannot read', path, str(e)[:60]); continue
        for i, f in enumerate(faces):
            try: cmap, k = f.getBestCmap() or {}, 40 / f['head'].unitsPerEm
            except Exception: continue
            for c in signs:
                if ord(c) in cmap:
                    try: found[c].append((f['name'].getDebugName(1), f['OS/2'].usWeightClass, os.path.relpath(path, '/System/Library'), i, round(f['hmtx'][cmap[ord(c)]][0] * k, 1), [a.axisTag for a in f['fvar'].axes] if 'fvar' in f else []))
                    except Exception as e: pass
for c, all in found.items():
    print(f'  {c} U+{ord(c):04X}: {len(all)}'); [print('     ', *x) for x in all[:16]]
PY
/tmp/v/bin/python /tmp/who.py
