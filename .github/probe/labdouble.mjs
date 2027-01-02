// labdouble.mjs PROGRAM|firefox|chrome: two clicks on a label, on its text and beside that: what has the focus then, and what is selected
import { createRequire } from 'node:module'
const puppeteer = createRequire(process.env.LIB ?? '/root/js-tool/libs/codeceptjs/package.json')('puppeteer'), who = process.argv[2], chrome = /chrome/.test(who)
const b = await puppeteer.launch({ browser: chrome ? 'chrome' : 'firefox', executablePath: who, headless: true, args: chrome ? ['--no-sandbox'] : [] }), p = await b.newPage()
const box = { block: 'display:block;width:150px;height:30px', inline: '', abs: 'position:absolute;top:100px;width:150px;height:30px', none: 'display:block;width:150px;user-select:none' }
for (const [name, style] of Object.entries(box)) for (const x of [10, 75]) for (const count of [1, 2, 3]) {
  if (name === 'inline' && x > 50) continue
  await p.goto('data:text/html,<!doctype html>' + encodeURIComponent(`<input id=i type=checkbox><p>before</p><label id=l for=i style="font:14px sans-serif;${style}">label</label><p>after</p>`))
  const r = await p.evaluate(() => { window.h = []; for (const t of ['focus', 'blur', 'click', 'dblclick']) addEventListener(t, e => h.push(t + '>' + (e.target.id || 'w')), true); const r = l.getBoundingClientRect(); return [r.x, r.y] })
  await p.mouse.click(r[0] + x, r[1] + 8, { count })
  console.log(name, x, count, '|', await p.evaluate(() => `${document.activeElement.id || 'body'} '${getSelection()}' ${i.checked} ${h.filter(t => !/>w/.test(t)).join(' ')}`.replace(/\n/g, '/')))
}
await Promise.race([b.close(), new Promise(f => setTimeout(f, 3000))]); process.exit()
