// selhit.mjs PROGRAM|firefox|chrome, with three.sh: does a right press in the middle of each selected letter keep the selection, in words that run from right to left and beside them
import { createRequire } from 'node:module'
const puppeteer = createRequire(process.env.LIB ?? '/root/js-tool/libs/codeceptjs/package.json')('puppeteer'), who = process.argv[2], chrome = /chrome/.test(who)
const b = await puppeteer.launch({ browser: chrome ? 'chrome' : 'firefox', executablePath: who, headless: true, args: chrome ? ['--no-sandbox'] : [] }), p = await b.newPage(), say = (a, b) => console.log(a + '|' + b)
{
  const lines = ['don’t العربية don’t', 'العربية', 'של 12 שלום a', 'a العربية', 'one two']
  await p.setContent('<!doctype html><meta charset=utf-8><body style="margin:20px;font:24px/40px sans-serif">' + lines.map((l, i) => `<p id=p${i}>${l}</p>`).join('') + lines.map((l, i) => `<p dir=rtl id=r${i}>${l}</p>`).join(''))
  for (const d of ['p', 'r']) for (let i = 0; i < lines.length; i++) {
    const out = []
    for (let n = 1; n <= 2; n++) for (let x = 0; x + n <= lines[i].length; x++) for (let k = x; k < x + n; k++) {
      const at = await p.evaluate((id, x, n, k) => {
        const t = document.getElementById(id).firstChild, q = new Range; q.setStart(t, k); q.setEnd(t, k + 1); const r = q.getBoundingClientRect()
        getSelection().setBaseAndExtent(t, x, t, x + n); return [r.x + r.width / 2, r.y + r.height / 2, r.width]
      }, d + i, x, n, k)
      if (!at[2]) continue
      await p.mouse.click(at[0], at[1], { button: 'right' })
      const now = await p.evaluate(() => { const s = getSelection(); return [s.anchorOffset, s.focusOffset].join('-') })
      await p.keyboard.press('Escape')
      if (now !== `${x}-${x + n}`) out.push(`${x}-${x + n}@${k}:${now}`)
    }
    say(`${d}${i}`, out.join(' ') || 'all kept')
  }
}
await b.close()
