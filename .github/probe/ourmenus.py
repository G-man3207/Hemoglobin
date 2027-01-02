# ourmenus.py next=PROGRAM: our own menus on Windows with a real right button: in the page, on a tab, on the address, on a page beside an open menu. Photographs while it is held and after: out/. What the page hears is in rightmenu.py.
import os, sys; HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
from beside import *
N = 0
def shot(b, name): global N; N += 1; g.picture(*b.frame, f'out/{N:02}-{name}.png')
PAGE = '<!doctype html><meta charset=utf-8><title>x</title><style>body { margin: 0; height: 500px; font: 20px Arial }</style><p>Words of a page</p><a id=l href=#x>a link</a>'
for who, b in browsers(PAGE):
    if who not in ('next', 'old'): continue
    r = b.frame; top = b.top - r[1]
    def right(name, x, y, away=None):
        """Held for half a second, and let go. Is something else on the screen meanwhile, and after?"""
        u.SetCursorPos(int(x), int(y)); u.mouse_event(1, 0, 0, 0, 0); time.sleep(.5); was = g.picture(*b.frame, 'out/a.png')[4]; button(RIGHT, 1); time.sleep(.5); shot(b, f'{who}-{name}-held'); held = g.picture(*b.frame, 'out/b.png')[4]
        if away: u.SetCursorPos(int(away[0]), int(away[1])); u.mouse_event(1, 0, 0, 0, 0); time.sleep(.3)
        button(RIGHT, 0); time.sleep(.7); shot(b, f'{who}-{name}-let-go'); gone = g.picture(*b.frame, 'out/c.png')[4]
        odd = lambda p, q: sum(p[k:k + 400] != q[k:k + 400] for k in range(0, len(p), 400))
        print(f'  {name}: held {odd(was, held)}, let go {odd(was, gone)} of {len(was) // 400} pieces of the window are other than before', flush=True)
    def esc(): g.key('esc'); time.sleep(.5)
    L, T = b.left, b.top
    right('page', L + 300, T + 200); esc(); right('link', L + 30, T + 62); esc(); right('tab', r[0] + 90, r[1] + 20); esc(); right('address', L + 400, T - 24); esc()
    right('page-first', L + 300, T + 200); right('page-beside-the-open-menu', L + 600, T + 380); right('tab-beside-the-open-menu', r[0] + 90, r[1] + 20); esc()
    right('pulled-60-px', L + 300, T + 200, (L + 360, T + 200)); esc()
