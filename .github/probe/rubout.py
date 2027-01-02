from beside import *
DOCS = {
    'list': '<h2>Title</h2><p>Before</p><ul><li>One</li><li>Two</li><li>Three</li></ul><p>After</p>',
    'numbers': '<p>Before</p><ol><li>One</li><li>Two</li></ol><p>After</p>',
    'quote': '<h2>Title</h2><p>Before</p><blockquote><p>Said</p><p>More</p></blockquote><p>After</p>',
    'inner': '<p>Before</p><ul><li>One<ul><li>Inner</li><li>Last</li></ul></li><li>Two</li></ul><p>After</p>',
    'table': '<p>Before</p><table border=1><tbody><tr><td>A</td><td>B</td></tr></tbody></table><p>After</p>',
    'plain': '<p>One</p><p>Two</p><p>Three</p>', 'divs': 'One<div>Two</div><div>Three</div>',
}
PAGE = '<!doctype html><meta charset=utf-8><title>x</title><style>body { margin: 0; font: 20px/30px Arial } #e { padding: 10px 40px; min-height: 400px } #e * { margin: 0 }</style><div id=e contenteditable></div><script>const DOCS = ' + json.dumps(DOCS) + ''';
const spot = (words, end) => { const w = document.createTreeWalker(e, 4); while (w.nextNode()) { const i = w.currentNode.data.indexOf(words); if (i >= 0) { const r = document.createRange(); const k = end ? i + words.length : i; r.setStart(w.currentNode, k); r.setEnd(w.currentNode, k); const b = r.getBoundingClientRect(); return [b.left + (end ? 1 : 0), b.top + b.height / 2] } } return null }
const now = () => { const s = getSelection(); let h; if (s.rangeCount && s.isCollapsed) { const m = document.createComment('^'), r = s.getRangeAt(0).cloneRange(); r.insertNode(m); h = e.innerHTML; m.remove(); e.normalize() } else h = e.innerHTML; return h.replace('<!--^-->', '^').replace(/ style="[^"]*"/g, '').replace(/\\u00a0/g, '~') }
const fill = d => { e.innerHTML = DOCS[d]; e.blur(); getSelection().removeAllRanges() }</script>'''
DEL, BACK = (lambda: (g.press(0x2E, 1), g.press(0x2E, 0))), (lambda: (g.press(8, 1), g.press(8, 0)))
def keys(*k): return lambda: [(g.key(x), time.sleep(.03)) for x in k]
CASES = [('a paragraph into the first item', 'list', 'Before', keys('home', 'S-down', 'S-end')), ('the heading into the second item', 'list', 'Title', keys('home', 'S-down', 'S-down', 'S-down', 'S-end')), ('a paragraph to the middle of an item', 'list', 'Before', keys('home', 'S-down', 'S-down', 'S-right')), ('from the middle of a paragraph into the list', 'list', 'Before', keys('home', 'right', 'right', 'S-down', 'S-end')),
    ('an item into the paragraph behind', 'list', 'Two', keys('home', 'S-down', 'S-down', 'S-end')), ('a paragraph over the whole list', 'list', 'Before', keys('home', 'S-down', 'S-down', 'S-down', 'S-down', 'S-end')), ('into a list with numbers', 'numbers', 'Before', keys('home', 'S-down', 'S-end')), ('the heading into a quotation', 'quote', 'Title', keys('home', 'S-down', 'S-down', 'S-end')), ('a quotation into the paragraph behind', 'quote', 'More', keys('home', 'S-down', 'S-end')),
    ('into a list in a list', 'inner', 'Before', keys('home', 'S-down', 'S-down', 'S-end')), ('into a table', 'table', 'Before', keys('home', 'S-down', 'S-end')), ('two paragraphs', 'plain', 'One', keys('home', 'S-down', 'S-end')), ('text and a div', 'divs', 'One', keys('home', 'S-down', 'S-end')), ('all of it', 'list', 'Before', keys('C-a')), ('to the end by Ctrl+Shift+End', 'list', 'Before', keys('home', 'S-C-end'))]
ENDS = [('Delete', DEL), ('Backspace', BACK), ('x', lambda: write('x')), ('Enter', keys('enter')), ('Ctrl+X, Ctrl+V', keys('C-x', 'C-v'))]
for who, b in browsers(PAGE):
    for name, doc, word, select in CASES:
        for what, do in ENDS:
            b.ask(f'fill({doc!r})'); x, y = b.ask(f'spot({word!r})'); b.click(x + 8, y); select(); time.sleep(.05); had = b.ask("getSelection() + ''"); do(); time.sleep(.12); print(f'  {name}, {what}: {b.ask("now()")}   [{had!r}]', flush=True)
    for name, doc, a, z in [('pulled from a paragraph into an item', 'list', 'Before', 'Two'), ('pulled from the heading into a quotation', 'quote', 'Title', 'Said')]:
        b.ask(f'fill({doc!r})'); x, y = b.ask(f'spot({a!r})'); x2, y2 = b.ask(f'spot({z!r}, true)'); b.at(x, y); button(LEFT, 1); [b.at(x + (x2 - x) * k / 8, y + (y2 - y) * k / 8) for k in range(1, 9)]; time.sleep(.05); button(LEFT, 0); time.sleep(.1); had = b.ask("getSelection() + ''"); DEL(); time.sleep(.12); print(f'  {name}, Delete: {b.ask("now()")}   [{had!r}]', flush=True)
    b.ask("fill('list')"); x, y = b.ask("spot('Before')"); b.click(x + 8, y); keys('home', 'S-down', 'S-end')(); DEL(); time.sleep(.1); g.key('C-z'); time.sleep(.15); print(f'  Ctrl+Z after that: {b.ask("now()")}', flush=True)
