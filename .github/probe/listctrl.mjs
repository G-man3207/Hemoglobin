// listctrl.mjs PROGRAM|firefox|chrome: Control (and Shift) with Home, End, PageUp, PageDown in lists and closed selects: what is chosen then, and what the page heard
import { createRequire } from 'node:module'
const puppeteer = createRequire(process.env.LIB ?? '/root/js-tool/libs/codeceptjs/package.json')('puppeteer'), who = process.argv[2], chrome = /chrome/.test(who)
const b = await puppeteer.launch({ browser: chrome ? 'chrome' : 'firefox', executablePath: who, headless: true, args: chrome ? ['--no-sandbox'] : [] }), p = await b.newPage()
for (const kind of ['size=5', 'size=5 multiple', '']) for (const mods of ['Control', 'Control+Shift', 'Shift', ...process.env.KEYS ? [''] : []]) for (const key of (process.env.KEYS ?? 'Home,End,PageUp,PageDown').split(',')) {
  await p.goto('data:text/html,<!doctype html>' + encodeURIComponent(`<select id=s ${kind}>${Array.from({ length: 30 }, (_, i) => `<option value=${i}>o${i}`).join('')}</select><div style="height:3000px">`))
  await p.focus('#s'); await p.evaluate(() => { const e = document.querySelector('#s'); window.h = []; for (const t of ['input', 'change']) e.addEventListener(t, () => h.push(t)); e.selectedIndex = 14 }); await p.keyboard.press('ArrowDown'); await p.evaluate(() => { h.length = 0 })
  const all = mods ? mods.split('+') : []; for (const m of all) await p.keyboard.down(m); await p.keyboard.press(key); for (const m of all.reverse()) await p.keyboard.up(m); await new Promise(f => setTimeout(f, 60))
  const seen = await p.evaluate(() => [[...document.querySelector('#s').selectedOptions].map(o => o.index).join().replace(/^(\d+),.*,(\d+)$/, '$1..$2'), h.join('+'), scrollY > 0 ? 'scrolled' : ''].join(' '))
  await p.keyboard.press(kind.includes('multi') ? 'Shift+ArrowDown'.split('+')[1] : 'ArrowDown')
  console.log(kind || 'closed', mods + '+' + key, '|', seen, 'then', await p.evaluate(() => [...document.querySelector('#s').selectedOptions].map(o => o.index).join().replace(/^(\d+),.*,(\d+)$/, '$1..$2')))
}
await Promise.race([b.close(), new Promise(f => setTimeout(f, 3000))]); process.exit()
