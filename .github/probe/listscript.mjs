// listscript.mjs PROGRAM|firefox|chrome: where the keys go on in a list after a script changed what is chosen. First a key or a click goes to option 20, then the script, then a key
import { createRequire } from 'node:module'
const puppeteer = createRequire(process.env.LIB ?? '/root/js-tool/libs/codeceptjs/package.json')('puppeteer'), who = process.argv[2], chrome = /chrome/.test(who)
const b = await puppeteer.launch({ browser: chrome ? 'chrome' : 'firefox', executablePath: who, headless: true, args: chrome ? ['--no-sandbox'] : [] }), p = await b.newPage()
const scripts = { 'nothing': '', 'selectedIndex = 5': 'e.selectedIndex = 5', 'selectedIndex = 20': 'e.selectedIndex = 20', 'selectedIndex = -1': 'e.selectedIndex = -1', 'value = 5': "e.value = '5'", '5 as well': 'e.options[5].selected = true', '5 and 9 as well': 'e.options[5].selected = true; e.options[9].selected = true', '30 as well': 'e.options[30].selected = true', '20 no more': 'e.options[20].selected = false', '5 as well, 20 no more': 'e.options[5].selected = true; e.options[20].selected = false',
  'one more option in front': "e.prepend(new Option('new'))", 'the third taken out': 'e.options[3].remove()', 'all new': "e.innerHTML = Array.from({ length: 30 }, (_, i) => '<option>n' + i).join('')" }
for (const many of ['', ' multiple']) for (const [name, script] of Object.entries(scripts)) for (const key of ['ArrowDown', 'Shift+ArrowDown', 'PageUp']) {
  await p.goto('data:text/html,<!doctype html><script>onerror=0</script>' + encodeURIComponent(`<select id=s size=8${many}>${Array.from({ length: 40 }, (_, i) => `<option value=${i}>o${i}`).join('')}</select>`))
  await p.focus('#s'); await p.evaluate(() => { document.querySelector('#s').selectedIndex = 19 }); await p.keyboard.press('ArrowDown')
  await p.evaluate(x => { const e = document.querySelector('#s'); new Function('e', x)(e) }, script)
  const [a, c] = key.split('+'); if (c) { await p.keyboard.down(a); await p.keyboard.press(c); await p.keyboard.up(a) } else await p.keyboard.press(key)
  console.log((many ? 'many ' : 'one ') + name, key, '|', await p.evaluate(() => [...document.querySelector('#s').selectedOptions].map(o => o.index).join().replace(/^((\d+,){4}).*?((,\d+){2})$/, '$1..$3')))
}
await Promise.race([b.close(), new Promise(f => setTimeout(f, 3000))]); process.exit()
