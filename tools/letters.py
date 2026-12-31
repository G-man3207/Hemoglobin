#!/usr/bin/python3
"""Letters of our own window beside those of other programs. Needs GTK 4 or Qt 6, Pillow and numpy.

letters.py gtk [dark]    the lines of letters.html as GTK 4 draws them, in a window without a frame
letters.py qt [dark]     as Qt 6 does
letters.py NATIVE.png OURS.png [SCALE]    two pictures of these windows at the same place of the screen, ours with its bar, line by line

Ubuntu 26.04 with "Subpixel", Plasma 6.7 and macOS 26, 31 December 2026: ink of ours for 100 of theirs, and how sharp both are from left to right.
                          with the letters of pages            with its own
GNOME 50.1, light, 1      104.7, 0.83 for 1.00                 100.4, 1.00 for 1.00
GNOME 50.1, dark, 1       114.3, 0.79 for 1.00                 100.4, 1.00 for 1.00
Plasma 6.7, light, 1      99.1, 0.93 for 0.93                  100.3, 0.93 for 0.93
Plasma 6.7, dark, 1       106.1, 0.88 for 0.93                 100.3, 0.93 for 0.93
macOS 26, light and dark  98.3 and 100.3, the same             the same letters
Windows 11, light, 1      in Segoe UI, with colour             101.5, 0.97 for 0.99 ("Home" in Settings of both)
Lines are as wide as theirs to 2 px, but Qt writes in whole pixels: 11 points are 15 px, and the 10 of Plasma 13. In GTK 4 11 points are 14.67 px.
"""
import re, sys
PAGE = open(__file__.replace('.py', '.html')).read()
WORDS = eval(re.search(r'const words = (.*)', PAGE)[1])
LINES = [(size, weight, f'{size} {text}') for size in ('11px', '12px', '13px', '14px', '14.6667px', '15px', '16px') for weight in (400, 600) for text in WORDS[:3 if weight == 400 else 1]]
dark = 'dark' in sys.argv; ground, ink = ('#222', '#fff') if dark else ('#fff', '#000')

def gtk():
    import gi
    gi.require_version('Gtk', '4.0')
    from gi.repository import Gdk, Gtk
    def start(app):
        w = Gtk.ApplicationWindow(application=app, decorated=False, default_width=1200, default_height=700); w.add_css_class('lines')
        box = Gtk.Box(orientation=1, margin_start=10, margin_top=10); w.set_child(box)
        rules = f'window.lines {{ background: {ground}; }} window.lines label {{ color: {ink}; }}'
        for i, (size, weight, text) in enumerate(LINES):
            label = Gtk.Label(label=text, xalign=0, height_request=22); label.add_css_class(f'l{i}'); box.append(label)
            rules += f' label.l{i} {{ font-size: {size}; font-weight: {weight}; }}'
        css = Gtk.CssProvider(); css.load_from_string(rules)
        Gtk.StyleContext.add_provider_for_display(Gdk.Display.get_default(), css, 900); w.present()
    app = Gtk.Application(application_id='org.example.letters'); app.connect('activate', start); app.run([])

def qt():
    from PyQt6.QtGui import QFont
    from PyQt6.QtWidgets import QApplication, QLabel, QWidget
    app = QApplication(['letters']); w = QWidget(); w.setStyleSheet(f'* {{ background: {ground}; color: {ink} }}')
    for i, (size, weight, text) in enumerate(LINES):
        label = QLabel(text, w); font = QFont(app.font()); font.setPointSizeF(float(size[:-2]) * .75); font.setWeight(QFont.Weight(weight)); label.setFont(font)
        label.setGeometry(10, 10 + 22 * i, 1180, 22)
    w.resize(1200, 700); w.show(); app.exec()

def compare(native, ours, scale):
    import numpy as np
    from PIL import Image
    def lines(name, top):
        p = np.asarray(Image.open(name).convert('RGB')).astype(float)[int(top * scale):, int(5 * scale):int(1190 * scale)]
        ground = np.median(p.reshape(-1, 3), axis=0); cover = np.abs(p - ground) / (255 - ground if ground[0] < 128 else ground); out = []; at = None
        for y, has in enumerate([*(cover.max(axis=(1, 2)) > .12), False]):
            if has and at is None: at = y
            elif not has and at is not None:
                if y - at >= 5 * scale: out.append(cover[at:y])
                at = None
        return out
    def about(l):
        c = l.mean(axis=2); x = np.nonzero(c.max(axis=0) > .1)[0]
        return np.array([x[-1] - x[0] + 1, len(l), c.sum(), np.abs(np.diff(c, axis=1)).sum() / c.sum(), np.abs(np.diff(c, axis=0)).sum() / c.sum(), (l.max(axis=2) - l.min(axis=2)).sum() / c.sum()])
    print(f'{"line":>13} {"width":>11} {"height":>7} {"ink":>6} {"sharp across":>14} {"sharp down":>12} {"colour":>10}'); ink = []
    for (size, weight, _), a, b in zip(LINES, lines(native, 0), lines(ours, 84)):
        a, b = about(a), about(b); ink.append(b[2] / a[2] * 100)
        print(f'{size:>9} {weight} {a[0]:5.0f} {b[0]:5.0f} {a[1]:3.0f} {b[1]:3.0f} {ink[-1]:6.1f} {a[3]:7.2f} {b[3]:6.2f} {a[4]:6.2f} {b[4]:5.2f} {a[5]:5.2f} {b[5]:4.2f}')
    print(f'ink of ours for 100 of theirs: {np.mean(ink):.1f}')

if sys.argv[1] == 'gtk': gtk()
elif sys.argv[1] == 'qt': qt()
else: compare(sys.argv[1], sys.argv[2], float(sys.argv[3]) if len(sys.argv) > 3 else 1)
