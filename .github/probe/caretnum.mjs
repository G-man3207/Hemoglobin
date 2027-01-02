// caretnum.mjs PROGRAM|firefox|chrome: keys in number, e-mail, date and other fields after focus by Tab, by script and by a click: value after typing 7, and after Home/End/Left/Backspace
import { createRequire } from 'node:module'
const puppeteer = createRequire(process.env.LIB ?? '/root/js-tool/libs/codeceptjs/package.json')('puppeteer'), who = process.argv[2], chrome = /chrome/.test(who)
const b = await puppeteer.launch({ browser: chrome ? 'chrome' : 'firefox', executablePath: who, headless: true, args: chrome ? ['--no-sandbox'] : [] }), p = await b.newPage()
const V = { text: 'abcd', number: '1234', email: 'a@b.c', url: 'http://a/', tel: '123', search: 'abcd', password: 'abcd' }
for (const [t, v] of Object.entries(V)) for (const how of ['tab', 'script', 'click', 'label', 'select', 'script after typing', 'value while focused']) for (const keys of ['', 'Home', 'End', 'ArrowLeft', 'ArrowRight', 'Backspace', 'Delete', 'ArrowUp', 'Shift+ArrowLeft', 'Control+a', 'Control+ArrowLeft']) {
  if (keys && /typing|while|label/.test(how)) continue
  await p.goto('data:text/html,<!doctype html>' + encodeURIComponent(`<body style="margin:0"><button id=b>b</button><label id=l for=i>label</label><br><input id=i type=${t} value="${v}" style="width:200px;font:16px monospace">`))
  if (how === 'tab') { await p.focus('#b'); await p.keyboard.press('Tab') }
  else if (how === 'script') await p.focus('#i')
  else if (how === 'select') await p.evaluate(() => { i.focus(); i.select() })
  else if (how === 'label') await p.click('#l')
  else if (how === 'script after typing') { await p.focus('#i'); await p.keyboard.press('End'); await p.keyboard.type('5'); await p.evaluate(() => { i.blur(); i.focus() }) }
  else if (how === 'value while focused') { await p.focus('#i'); await p.keyboard.press('End'); await p.evaluate(v => { i.value = v + v.slice(-1) }, v) }
  else { const r = await p.evaluate(() => { const r = i.getBoundingClientRect(); return [r.x, r.y, r.height] }); await p.mouse.click(r[0] + 3 + 19, r[1] + r[2] / 2) }
  if (keys) { const all = keys.split('+'), k = all.pop(); for (const m of all) await p.keyboard.down(m); await p.keyboard.press(k); for (const m of all) await p.keyboard.up(m) }
  await p.keyboard.type('7')
  console.log(t, how, keys, '|', await p.evaluate(() => i.value + ' ' + document.activeElement.id))
}
await Promise.race([b.close(), new Promise(f => setTimeout(f, 3000))]); process.exit()
