// textland.mjs PROGRAM|firefox|chrome, with three.sh: where a link to a text (#:~:text=) or to an element lands while the page still arrives: the middle of what it names, from the top of a view of 600
import { createRequire } from 'node:module'
import { createServer } from 'node:http'
const puppeteer = createRequire(process.env.LIB ?? '/root/js-tool/libs/codeceptjs/package.json')('puppeteer'), who = process.argv[2], chrome = /chrome/.test(who), wait = ms => new Promise(f => setTimeout(f, ms))
const para = (n, id = '') => `<p ${id} style="height:80px;margin:0 0 10px">number ${n} ${n === 9 ? '<span>harbour lantern</span>' : 'nothing'}</p>`
// kind: pieces that come after so many ms, and what happens then
const kinds = {
  'short at once': () => [[0, Array.from({ length: 12 }, (_, i) => para(i + 1)).join('')]],
  'short in pieces': () => [[0, Array.from({ length: 9 }, (_, i) => para(i + 1)).join('')], [400, para(10) + para(11)], [400, para(12)]],
  'long in pieces': () => [[0, Array.from({ length: 9 }, (_, i) => para(i + 1)).join('')], [400, Array.from({ length: 60 }, (_, i) => para(i + 10)).join('')]],
  'above grows before load': () => [[0, '<div id=a></div>' + Array.from({ length: 60 }, (_, i) => para(i + 1)).join('') + '<img src=/late.png><script>setTimeout(() => { a.style.height = "300px" }, 300)</script>']],
  'above shrinks before load': () => [[0, '<div id=a style="height:900px"></div>' + Array.from({ length: 60 }, (_, i) => para(i + 1)).join('') + '<img src=/late.png><script>setTimeout(() => { a.style.height = "300px" }, 300)</script>']],
  'the same without anchoring': () => [[0, '<style>*{overflow-anchor:none}</style><div id=a style="height:900px"></div>' + Array.from({ length: 60 }, (_, i) => para(i + 1)).join('') + '<img src=/late.png><script>setTimeout(() => { a.style.height = "300px" }, 300)</script>']],
  'after load': () => [[0, '<style>*{overflow-anchor:none}</style><div id=a style="height:900px"></div>' + Array.from({ length: 60 }, (_, i) => para(i + 1)).join('') + '<script>onload = () => setTimeout(() => { a.style.height = "300px" }, 300)</script>']],
  'scrolled before': () => [[0, '<style>*{overflow-anchor:none}</style><div id=a style="height:900px"></div>' + Array.from({ length: 60 }, (_, i) => para(i + 1)).join('') + '<img src=/late.png><script>setTimeout(() => scrollBy(0, 50), 200); setTimeout(() => { a.style.height = "300px" }, 400)</script>']],
}
const server = createServer(async (q, a) => {
  if (q.url === '/late.png') return setTimeout(() => a.writeHead(404).end(), 1200)
  a.setHeader('content-type', 'text/html; charset=utf-8'); a.write('<!doctype html><title>t</title><body style="margin:0">' + ' '.repeat(2000))
  for (const [ms, text] of kinds[decodeURIComponent(q.url.slice(1))]?.() ?? []) { await wait(ms); a.write(text.replace('<p  style="height:80px;margin:0 0 10px">number 9 ', '<p id=nine style="height:80px;margin:0 0 10px">number 9 ')) }
  a.end()
}).listen(0), port = (await new Promise(f => server.on('listening', f)), server.address().port)
const b = await puppeteer.launch({ browser: chrome ? 'chrome' : 'firefox', executablePath: who, headless: true, args: chrome ? ['--no-sandbox'] : [] })
for (const k of Object.keys(kinds)) for (const [how, hash] of [['text', ':~:text=harbour%20lantern'], ['element', 'nine']]) {
  const p = await b.newPage(); await p.setViewport({ width: 800, height: 600 })
  await p.goto(`http://localhost:${port}/${encodeURIComponent(k)}#${hash}`); await wait(700)
  console.log(`${k}, ${how}|` + await p.evaluate(() => { const r = (document.querySelector('span') ?? document.body).getBoundingClientRect(); return `middle ${Math.round(r.y + r.height / 2)} scrolled ${Math.round(scrollY)} of ${document.documentElement.scrollHeight - innerHeight}` }))
  await p.close()
}
await b.close(); process.exit()
