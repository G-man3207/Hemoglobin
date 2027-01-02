// [KEY=End|Home|Control+a CLICKS=2] shiftpress.mjs PROGRAM|firefox|chrome: with the caret in a field or an editor, Shift and a click on something else: what has the focus then, and what is selected
import { createRequire } from 'node:module'
const puppeteer = createRequire(process.env.LIB ?? '/root/js-tool/libs/codeceptjs/package.json')('puppeteer'), who = process.argv[2], chrome = /chrome/.test(who)
const b = await puppeteer.launch({ browser: chrome ? 'chrome' : 'firefox', executablePath: who, headless: true, args: chrome ? ['--no-sandbox'] : [] }), p = await b.newPage()
const html = `<!doctype html><style>body>*{display:block;margin:4px 0;font:16px/20px monospace;width:200px}</style>
<input id=above value="one two three"><p id=first>plain text here</p><input id=input value="one two three"><textarea id=area rows=2>one two three</textarea><div id=edit contenteditable>one two three</div>
<p id=par>plain text here</p><input id=other value="one two three"><input id=ro readonly value="one two three"><textarea id=area2 rows=2>one two three</textarea><div id=edit2 contenteditable>one two three</div>
<input id=num type=number value=12345><input id=check type=checkbox><select id=list size=3><option>aaa<option>bbb<option>ccc</select><button id=btn>button text</button><a id=link href="#x">link text here</a><div id=tab tabindex=0>focusable text</div><label id=lab for=other>label text here</label><div id=empty style="height:30px"></div>`
for (const from of ['input', 'edit']) for (const to of ['above', 'first', 'par', 'other', 'ro', 'area2', 'edit2', 'num', 'check', 'list', 'btn', 'link', 'tab', 'lab', 'empty']) {
  if (from === to) continue
  await p.goto('data:text/html,' + encodeURIComponent(html))
  const at = async (id, x) => { const r = await p.evaluate(id => { const r = document.getElementById(id).getBoundingClientRect(); return [r.x, r.y, r.width, r.height] }, id); return [r[0] + Math.min(x, r[2] / 2), r[1] + Math.min(12, r[3] / 2)] }
  await p.mouse.click(...await at(from, 46))
  if (process.env.KEY) { const all = process.env.KEY.split('+'), k = all.pop(); for (const m of all) await p.keyboard.down(m); await p.keyboard.press(k); for (const m of all) await p.keyboard.up(m) }
  await new Promise(f => setTimeout(f, 600))
  await p.evaluate(() => { window.h = []; for (const t of ['focus', 'blur']) addEventListener(t, e => h.push(t[0] + ':' + (e.target.id ?? 'w')), true) })
  await p.keyboard.down('Shift'); await p.mouse.click(...await at(to, 66), { count: +(process.env.CLICKS ?? 1) }); await p.keyboard.up('Shift')
  console.log(from, to, '|', await p.evaluate(() => {
    const a = document.activeElement, s = getSelection(), f = ['input', 'area', 'other', 'ro', 'area2'].map(i => document.getElementById(i)).filter(e => e.selectionStart !== e.selectionEnd).map(e => `${e.id} ${e.selectionStart}-${e.selectionEnd}`)
    return `${a.id || a.localName} [${h}] sel '${/INPUT|TEXTAREA/.test(a.tagName) ? '' : s}' ${f}`.replace(/\n+/g, '/')
  }))
}
await Promise.race([b.close(), new Promise(f => setTimeout(f, 3000))]); process.exit()
