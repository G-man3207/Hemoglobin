// listout.mjs PROGRAM|firefox|chrome: a press in a list that is pulled out of it to each side, and where the button comes up: what is chosen, and what the page hears; and a right button whose press moves something away
import { createRequire } from 'node:module'
const puppeteer = createRequire(process.env.LIB ?? '/root/js-tool/libs/codeceptjs/package.json')('puppeteer'), who = process.argv[2], chrome = /chrome/.test(who)
const b = await puppeteer.launch({ browser: chrome ? 'chrome' : 'firefox', executablePath: who, headless: true, args: chrome ? ['--no-sandbox'] : [] }), p = await b.newPage()
for (const kind of ['', 'multiple']) for (const [n, dx, dy] of [['in', 0, 40], ['above', 0, -150], ['below', 0, 200], ['left', -150, 0], ['right', 200, 0], ['aboveleft', -150, -150], ['belowright', 200, 200]]) for (const steps of [1, 12]) {
  await p.goto('data:text/html,<!doctype html>' + encodeURIComponent(`<body style="margin:0;height:600px"><select id=s size=5 ${kind} style="position:absolute;left:200px;top:200px;width:100px;height:100px;font:14px/20px sans-serif">${Array.from({ length: 9 }, (_, i) => `<option id=o${i}>o${i}`).join('')}</select>`))
  await p.evaluate(() => { window.h = []; for (const t of ['mouseup', 'input', 'change', 'click']) addEventListener(t, e => h.push(t + '>' + (e.target.id || e.target.localName)), true) })
  await p.mouse.move(230, 240); await p.mouse.down(); await p.mouse.move(230 + dx, 240 + dy, { steps }); await new Promise(f => setTimeout(f, 250))
  const during = await p.evaluate(() => [...s.selectedOptions].map(o => o.index).join()); await p.mouse.up()
  console.log(kind || 'one', n, steps, '|', during, 'then', await p.evaluate(() => [...s.selectedOptions].map(o => o.index).join() + ' ' + h.join(' ')))
}
await p.goto('data:text/html,<!doctype html>' + encodeURIComponent('<body style="height:600px"><div id=a style="position:absolute;left:0;top:0;width:100px;height:100px" onmousedown="this.style.left=\'300px\'">a</div><div id=b style="position:absolute;left:0;top:200px;width:100px;height:100px" onmousedown="this.remove()">b</div>'))
await p.evaluate(() => { window.h = []; for (const t of ['mousedown', 'mouseup', 'contextmenu', 'auxclick']) addEventListener(t, e => h.push(t + '>' + (e.target.id || e.target.localName)), true) })
for (const y of [50, 250]) { await p.mouse.click(50, y, { button: 'right' }); console.log('right', y, '|', await p.evaluate(() => h.splice(0).join(' '))) }
await Promise.race([b.close(), new Promise(f => setTimeout(f, 3000))]); process.exit()
