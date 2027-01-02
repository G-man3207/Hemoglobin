# wordclick.py NAME=PROGRAM...: double clicks on words and between them, with a real mouse, in text, fields and an editor. | shows where the click was, [ ] what is selected.
from beside import *
ROWS = [('a word with a space behind it', 'one two three', 4), ('the last word', 'one two three', 10), ('before a comma', 'one, two', 1), ('on the comma', 'one, two', 3), ('two spaces', 'one  two', 1), ('a fixed space', 'one\u00a0two', 1), ('a tab', 'one\ttwo', 1), ('a line end', 'one\ntwo', 1), ('a space and a line end', 'one \ntwo', 1), ('on the space', 'one two', 3), ('on the second of two', 'one  two', 4), ('well-known', 'well-known thing', 2), ("don't", "don't know", 1), ('Japanese', '今日は 天気', 1), ('a dot', 'end. Next', 1), ('brackets', '(one) two', 2), ('an address', 'see a.example/x now', 6), ('a number', '1,000.50 kr', 2), ('beside the end', 'one two', 7)]
PAGE = '<!doctype html><meta charset=utf-8><title>x</title><style>body { margin: 0; font: 20px/24px Arial } .r { white-space: pre; height: 24px; overflow: hidden } textarea, #ed, input { position: absolute; left: 560px; width: 300px; height: 60px; font: 20px/24px Arial; padding: 0; border: 1px solid; box-sizing: border-box; white-space: pre-wrap }</style><div id=rows></div><p style="position: absolute; left: 560px; top: 0; margin: 0; width: 200px" id=parts>one <b>two</b> three <i>fo</i>ur five</p><p style="position: absolute; left: 560px; top: 60px; width: 95px; margin: 0" id=wrap>aaaa bbbb cccc dddd</p><textarea id=ta style="top: 130px"></textarea><div id=ed contenteditable style="top: 200px"></div><input id=line style="top: 270px; height: 30px">' + f'''<script>const ROWS = {json.dumps([r[1] for r in ROWS])}; for (const t of ROWS) rows.append(Object.assign(document.createElement('div'), {{ className: 'r', textContent: t }}))
const place = (n, i) => {{ const r = document.createRange(); r.setStart(n, i); r.setEnd(n, Math.min(i + 1, n.length)); let b = r.getBoundingClientRect(); if (!b.width) {{ r.setStart(n, Math.max(0, n.length - 1)); b = r.getBoundingClientRect(); return [b.right + 40, b.top + b.height / 2] }} return [b.left + b.width / 2, b.top + b.height / 2] }}
const texts = el => {{ const w = document.createTreeWalker(el, 4), all = []; while (w.nextNode()) all.push(w.currentNode); return all }}
const chosen = () => {{ const a = document.activeElement; if (a && /TEXTAREA|INPUT/.test(a.nodeName)) return a.value.slice(0, a.selectionStart) + '[' + a.value.slice(a.selectionStart, a.selectionEnd) + ']' + a.value.slice(a.selectionEnd); const s = getSelection(); if (!s.rangeCount) return 'nothing'; const r = s.getRangeAt(0); return '[' + r + '] ' + [r.startContainer, r.endContainer].map((n, i) => (n.data ?? n.nodeName).slice(0, 12) + ':' + (i ? r.endOffset : r.startOffset)).join(' to ') }}
</script>'''
SHOW = lambda x: str(x).replace('\n', '\\n').replace('\t', '\\t').replace('\u00a0', '~')
ONLY = os.environ.get('ONLY') or ''
for who, b in browsers(PAGE):
    for k, (name, text, i) in enumerate(ROWS if not ONLY else []):
        b.ask('getSelection().removeAllRanges()'); x, y = b.ask(f'place(rows.children[{k}].firstChild, {i})'); b.click(x, y, 2); print(f'  {name}: {SHOW(b.ask("chosen()"))}'); time.sleep(.45)
    for name, where, i in [] if ONLY else [('a word in <b>, the space behind that', 'texts(parts)[1]', 1), ('a word over two elements', 'texts(parts)[3]', 0), ('at the end of a wrapped line', 'texts(wrap)[0]', 6)]:
        x, y = b.ask(f'place({where}, {i})'); b.click(x, y, 2); print(f'  {name}: {SHOW(b.ask("chosen()"))}'); time.sleep(.45)
    for el, y in [] if ONLY else [('ta', 142), ('ed', 212), ('line', 285)]:
        fill = lambda: b.ask(f"{{ const e = by = document.getElementById('{el}'); getSelection().removeAllRanges(); document.activeElement.blur(); e.nodeName === 'DIV' ? e.textContent = 'one two three' : e.value = 'one two three' }}")
        value = f"(e => e.nodeName === 'DIV' ? e.textContent + ' ' + getSelection().focusOffset : e.value.slice(0, e.selectionStart) + '|' + e.value.slice(e.selectionEnd))(document.getElementById('{el}'))"
        def second(): fill(); time.sleep(.45); b.click(560 + 48, y, 2)
        second(); print(f'  {el}: {SHOW(b.ask("chosen()"))}')
        for what, do in [('typed X', lambda: write('X')), ('Delete', lambda: g.key('del') if 'del' in g.NAMES else (g.press(0x2E, 1), g.press(0x2E, 0))), ('Ctrl+X', lambda: g.key('C-x')), ('Ctrl+X, then Ctrl+V at the end', lambda: (g.key('C-x'), time.sleep(.2), g.key('end'), g.key('C-v'))), ('Ctrl+C, then Ctrl+V over it', lambda: (g.key('C-c'), time.sleep(.2), g.key('C-v')))]: second(); do(); time.sleep(.35); print(f'    {what}: {SHOW(b.ask(value))}')
    # Twice, and then pulled or with Shift. Places are letters of 'one two three'.
    spot = lambda i: b.ask(f'place(rows.children[0].firstChild, {i})')
    def pulls(a, *ways):
        b.ask('getSelection().removeAllRanges()'); time.sleep(.45); x, y = spot(a); b.at(x, y); button(LEFT, 1); button(LEFT, 0); time.sleep(.05); button(LEFT, 1); time.sleep(.05); out = [b.ask('chosen()')]
        for to in ways:
            x2 = x + to[1] if isinstance(to, tuple) else spot(to)[0]; [b.at(x + (x2 - x) * n / 8, y) for n in range(1, 9)]; x = x2; time.sleep(.1); out.append(b.ask('chosen()'))
        button(LEFT, 0); time.sleep(.1); out.append('up ' + b.ask('chosen()')); return SHOW(' | '.join(x.split(' one')[0] for x in out))
    for name, a, ways in [('one, 5 px on', 1, [('px', 5)]), ('two, 2 px back and on', 5, [('px', -2), ('px', 2)]), ('one into two', 1, [5]), ('one over two into three', 1, [10]), ('one onto the space', 1, [3]), ('one into two and back', 1, [5, 1]), ('two into one', 5, [1]), ('two into one and back', 5, [1, 5]), ('three into two', 10, [5])]: print(f'  {name}: {pulls(a, *ways)}', flush=True)
    for name, a, then in [('two, then Shift and a click in three', 5, 10), ('two, then Shift and a click in one', 5, 1), ('one, then Shift and a click in two', 1, 5), ('one, then Shift and a click on the space', 1, 3)]:
        b.ask('getSelection().removeAllRanges()'); time.sleep(.45); b.click(*spot(a), 2); time.sleep(.45); g.press(0x10, 1); b.click(*spot(then)); g.press(0x10, 0); print(f'  {name}: {SHOW(b.ask("chosen()")).split(" one")[0]}')
    for name, keys in [('two, then Shift+Right', ['S-right']), ('two, then Shift+Left', ['S-left']), ('two, then Shift+Ctrl+Right', ['S-C-right'])]:
        b.ask('getSelection().removeAllRanges()'); time.sleep(.45); b.click(*spot(5), 2); [g.key(k) for k in keys]; time.sleep(.2); print(f'  {name}: {SHOW(b.ask("chosen()")).split(" one")[0]}', flush=True)
    r = b.frame; g.picture(*r, f'out/{who}.png')
