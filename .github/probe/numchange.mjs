// numchange.mjs PROGRAM|firefox|chrome: when a number field says `change` on Tab, after what was typed behind what stood there
import { createRequire } from 'node:module'
const puppeteer = createRequire(process.env.LIB ?? '/root/js-tool/libs/codeceptjs/package.json')('puppeteer'), who = process.argv[2], chrome = /chrome/.test(who)
const b = await puppeteer.launch({ browser: chrome ? 'chrome' : 'firefox', executablePath: who, headless: true, args: chrome ? ['--no-sandbox', '--headless=new'] : [] }), p = await b.newPage()
await p.goto('data:text/html,<input id=n type=number step=any><input id=m>')
for (const [before, keys] of [['', '-'], ['', '1'], ['', '1-'], ['', '1 B'], ['', '. B'], ['1', '.'], ['1', '.0'], ['1', '. B'], ['1', 'e'], ['1', 'e0'], ['1', '-'], ['1', 'B'], ['1', 'B -'], ['1.5', '0'], ['5', 'B 5'], ['1', '. T .'], ['1', 'e T B'], ['1', '- T 2']]) {
  await p.evaluate(v => { const n = document.querySelector('#n'); document.querySelector('#m').focus(); n.value = v; window.heard = []; n.onchange = e => heard.push(JSON.stringify(n.value)) }, before)
  await p.focus('#n'); await p.keyboard.press('End')
  for (const k of keys.split(' ')) { if (k === 'B') await p.keyboard.press('Backspace'); else if (k === 'T') { await p.keyboard.press('Tab'); await p.evaluate(() => heard.push('|')); await p.focus('#n'); await p.keyboard.press('End') } else await p.keyboard.type(k) }
  await p.keyboard.press('Tab'); console.log(JSON.stringify(before), keys.padEnd(8), await p.evaluate(() => heard.join(' ')))
}
await Promise.race([b.close(), new Promise(f => setTimeout(f, 3000))]); process.exit()
