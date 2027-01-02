// numtype.mjs PROGRAM|firefox|chrome: what a number field's value is after each of these is typed
import { createRequire } from 'node:module'
const puppeteer = createRequire(process.env.LIB ?? '/root/js-tool/libs/codeceptjs/package.json')('puppeteer'), who = process.argv[2], chrome = /chrome/.test(who)
const b = await puppeteer.launch({ browser: chrome ? 'chrome' : 'firefox', executablePath: who, headless: true, args: chrome ? ['--no-sandbox'] : [] }), p = await b.newPage()
await p.goto('data:text/html,<input id=n type=number step=any>')
for (const x of ['7', '7.', '7.e5', '7.E5', '7.e', '7.e-2', '.e5', '-7.e5', '-.5', '-.', '+7.e1', '.5e1', '7e5', '7E5', '7e+5', '007', '7.50', '-0', '1e400', '7e5.', '7e.5']) {
  await p.evaluate(() => { const n = document.querySelector('#n'); n.value = ''; n.focus() }); await p.keyboard.type(x)
  console.log(x, '|', JSON.stringify(await p.evaluate(() => { const n = document.querySelector('#n'); return [n.value, n.valueAsNumber, n.validity.badInput] })))
}
await Promise.race([b.close(), new Promise(f => setTimeout(f, 3000))]); process.exit()
