// numpaste.mjs PROGRAM|firefox|chrome: what a number field makes of texts that are pasted (Control+C in a text area, Control+V in the field), typed and dropped in by a script. One line of JSON each
import { createRequire } from 'node:module'
const puppeteer = createRequire(process.env.LIB ?? '/root/js-tool/libs/codeceptjs/package.json')('puppeteer'), who = process.argv[2], chrome = /chrome/.test(who)
const b = await puppeteer.launch({ browser: chrome ? 'chrome' : 'firefox', executablePath: who, headless: true, args: chrome ? ['--no-sandbox', '--headless=new'] : [] }), p = await b.newPage()
await p.goto('data:text/html,<textarea id=t></textarea><input id=n type=number step=any>')
const texts = ['12', '1.5', '1,5', '1 234,50 kr', '$1,234.56', '1.2.3', '1.1.', 'abc', 'abc12', '12abc', ' 12 ', '12\n', '12\n13', '-5', '5-', '--5', '1-2', '+5', '1e5', '1e5e5', '1E-5', 'e', '.', '-', '.5', '5.', '٣', '１２', '−5', '1 000', "1'000", '0x10', '1_000', '50%', '12:30', '(12)', '1,234', '1.234,56', 'Infinity', '007', '1e+', 'e5', '2026-01-02']
const key = async k => { await p.keyboard.down('Control'); await p.keyboard.press(k); await p.keyboard.up('Control') }
for (const [before, at] of [['', 0], ['7.5', 9], ['7.5', 0], ['1e5', 9], ['-5', 0]]) for (const x of texts) {
  if (before && !process.env.ALL && !['12', '1.5', '-5', 'abc12', '1e5', '.', ' 12 ', '5-', '1,5'].includes(x)) continue
  await p.evaluate((x, before) => { window.heard = []; const t = document.querySelector('#t'), n = document.querySelector('#n'); t.value = x; n.value = before; n.oninput = e => heard.push(e.inputType + ' ' + e.data + ' ' + n.value); t.focus(); t.select() }, x, before)
  await key('c'); await p.focus('#n'); await p.keyboard.press(at ? 'End' : 'Home'); await key('v'); await new Promise(f => setTimeout(f, 30))
  // What the field shows: copied back out of it.
  const r = await p.evaluate(() => { const n = document.querySelector('#n'); return [n.value, n.validity.badInput, heard.join(';')] })
  await p.evaluate(() => { const t = document.querySelector('#t'); t.value = '' }); await key('a'); await key('c'); await p.focus('#t'); await key('v'); await new Promise(f => setTimeout(f, 30))
  console.log(JSON.stringify([before, at, x, ...r, await p.evaluate(() => document.querySelector('#t').value)]))
}
// The same over the last sign of a number, or over all of it, typed and pasted.
for (const before of ['7.5', '1e5', '-5']) for (const keys of ['ShiftLeft', 'all']) for (const how of ['type', 'paste']) for (const x of how === 'type' ? ['a', '.', '-', 'e', ' ', '3'] : ['abc', '.', '-', '1.5', 'e5', '3']) {
  await p.evaluate((x, before) => { const t = document.querySelector('#t'), n = document.querySelector('#n'); window.heard = []; t.value = x; n.value = before; t.focus(); t.select() }, x, before)
  await key('c'); await p.focus('#n'); await p.keyboard.press('End')
  if (keys === 'all') await key('a'); else { await p.keyboard.down('Shift'); await p.keyboard.press('ArrowLeft'); await p.keyboard.up('Shift') }
  how === 'type' ? await p.keyboard.type(x) : await key('v'); await new Promise(f => setTimeout(f, 30))
  const r = await p.evaluate(() => { const n = document.querySelector('#n'); return [n.value, n.validity.badInput, heard.join(';')] })
  await p.evaluate(() => { document.querySelector('#t').value = '' }); await key('a'); await key('c'); await p.focus('#t'); await key('v'); await new Promise(f => setTimeout(f, 30))
  console.log(JSON.stringify([before, keys + ' ' + how, x, ...r, await p.evaluate(() => document.querySelector('#t').value)]))
}
await Promise.race([b.close(), new Promise(f => setTimeout(f, 3000))]); process.exit()
