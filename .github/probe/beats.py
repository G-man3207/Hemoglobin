import re, sys
L = [(int(a) / 1000, b) for a, b in (l.rstrip('\n').split(' ', 1) for l in open(sys.argv[1], errors='replace') if re.match(r'^\d+ ', l))]; L.sort(key=lambda x: x[0])
of = lambda l, p: sorted(l)[min(len(l) - 1, int(len(l) * p))] if l else 0
say = lambda name, l: print(f"    {name}: {of(l, .5):.1f} ms in the middle, from {of(l, .1):.1f} to {of(l, .9):.1f}, {len(l)} times")
shown = [t for t, w in L if w == 'W shown']; say('from one picture handed over to the next', [b - a for a, b in zip(shown, shown[1:])])
def after(first, then):
    out = []; at = None
    for t, w in L:
        if w.startswith(first): at = t
        elif w.startswith(then) and at is not None: out.append(t - at); at = None
    return out
for a, b in (('W asks', 'W beat'), ('W beat', 'B beat'), ('B beat', 'B painted'), ('B painted', 'W begins'), ('B painted', 'W shown'), ('W begins', 'W shown'), ('W shown', 'W asks'), ('W shown', 'B beat')): say(f'{a} -> {b}', after(a, b))
waits = [int(w.split()[-1]) / 1000 for t, w in L if w.startswith('W begins')]; say('waits for a free one', waits)
uses = {}
for t, w in L:
    m = re.match(r'W begins, front (\d) uses (\d+)', w)
    if m: k = 'front ' + m[2][int(m[1])] + ', others ' + ''.join(sorted(c for i, c in enumerate(m[2]) if i != int(m[1]))); uses[k] = uses.get(k, 0) + 1
print('    in use when a picture begins:', uses); mid = len(L) // 2
for t, w in L[mid:mid + 48]: print(f'      {t - L[mid][0]:7.1f} {w}')
