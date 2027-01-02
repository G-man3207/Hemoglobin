// selkeys.mjs PROGRAM|firefox|chrome: what keys do to a closed <select>, a list and a slider
import { createRequire } from 'node:module'
const puppeteer = createRequire(process.env.LIB ?? '/root/js-tool/libs/codeceptjs/package.json')('puppeteer'), who = process.argv[2], chrome = /chrome/.test(who)
const b = await puppeteer.launch({ browser: chrome ? 'chrome' : 'firefox', executablePath: who, headless: true, args: chrome ? ['--no-sandbox'] : [] }), p = await b.newPage()
const options = Array.from({ length: 40 }, (_, i) => `<option${i === 11 ? ' disabled' : ''}>${'abcdefghij'[i % 10]}${i}</option>`).join('')
await p.goto('data:text/html,<!doctype html>' + encodeURIComponent(`<select id=s>${options}</select><select id=l size=8>${options}</select><select id=m size=8 multiple>${options}</select><input id=r type=range value=50><input id=q type=range value=5 max=10 step=2.5>`))
for (const id of ['s', 'l', 'm', 'r', 'q']) for (const keys of ['PageDown', 'PageUp', 'Home', 'End', 'ArrowDown', 'ArrowUp', 'ArrowLeft', 'ArrowRight', 'Shift+ArrowDown', 'Control+ArrowDown', 'Control+End', 'Shift+End', 'Control+a', 'c', 'c c', 'c 2', 'Shift+C', 'Backspace', 'Delete', 'PageDown PageDown', 'Shift+PageDown', 'Alt+ArrowUp']) {
  const r = await p.evaluate(id => { const e = document.querySelector('#' + id); e.blur(); if (e.options) { for (const o of e.options) o.selected = false; e.selectedIndex = 10; e.scrollTop = 0 } else e.value = id === 'r' ? 50 : 5; window.h = []; e.oninput = e.onchange = x => h.push(x.type); e.focus() }, id)
  await new Promise(f => setTimeout(f, 40)); for (const k of keys.split(' ')) { const [a, c] = k.split('+'); if (c) { await p.keyboard.down(a); await p.keyboard.press(c); await p.keyboard.up(a) } else await p.keyboard.press(k) }
  await new Promise(f => setTimeout(f, 20)); console.log(id, keys, '|', await p.evaluate(id => { const e = document.querySelector('#' + id); return (e.options ? [...e.selectedOptions].map(o => o.index).join(',').replace(/^((\d+,){6}).*?((,\d+){2})$/, '$1..$3') : e.value) + ' ' + h }, id)); await p.keyboard.press('Escape'); if (id === 's') { await new Promise(f => setTimeout(f, 1100)) }
}
await Promise.race([b.close(), new Promise(f => setTimeout(f, 3000))]); process.exit()
