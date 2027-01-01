// fonts.mjs CHROME POINTS OUT FAMILY WEIGHT LANG: which installed font Chrome takes for each of these characters, by CSS.getPlatformFontsForNode, 1,500 in a page
import { spawn } from 'node:child_process'; import fs from 'node:fs'; import net from 'node:net'; import os from 'node:os'; import path from 'node:path'
const [chrome, points, out, family, weight, lang] = process.argv.slice(2), sleep = ms => new Promise(r => setTimeout(r, ms)), d = fs.mkdtempSync(path.join(os.tmpdir(), 'signfonts-'))
const all = fs.readFileSync(points, 'utf8').trim().split(/\s+/), port = await new Promise(r => { const s = net.createServer().listen(0, '127.0.0.1', () => { const p = s.address().port; s.close(() => r(p)) }) })
const kid = spawn(chrome, ['--headless=new', `--user-data-dir=${path.join(d, 'profile')}`, `--remote-debugging-port=${port}`, '--no-first-run', 'about:blank'], { stdio: 'ignore' })
let t; for (let i = 0; i < 100 && !t; i++) { try { t = (await (await fetch(`http://127.0.0.1:${port}/json`)).json()).find(x => x.type === 'page') } catch {} await sleep(150) }
const ws = new WebSocket(t.webSocketDebuggerUrl), waits = new Map; let n = 0; await new Promise(r => { ws.onopen = r }); ws.onmessage = e => { const m = JSON.parse(e.data); waits.get(m.id)?.(m.result ?? m); waits.delete(m.id) }
const ask = (method, params = {}) => new Promise(r => { const id = ++n; waits.set(id, r); ws.send(JSON.stringify({ id, method, params })) })
await ask('DOM.enable'); await ask('CSS.enable'); const said = []
for (let from = 0; from < all.length; from += 1500) {
  const some = all.slice(from, from + 1500), f = path.join(d, `p${from}.html`); fs.writeFileSync(f, `<!doctype html><html lang=${lang}><meta charset=utf-8><style>body { font: ${weight} 16px ${family} } p { margin: 0 }</style>` + some.map(x => `<p>&#x${x};</p>`).join(''))
  await ask('Page.navigate', { url: 'file:///' + f.replaceAll('\\', '/') }); let ids = []; for (let i = 0; i < 40 && ids.length < some.length; i++) { await sleep(250); const { root } = await ask('DOM.getDocument', { depth: 0 }); ids = (await ask('DOM.querySelectorAll', { nodeId: root.nodeId, selector: 'p' })).nodeIds ?? [] }
  await sleep(300); const fonts = await Promise.all(ids.map(nodeId => ask('CSS.getPlatformFontsForNode', { nodeId }))); some.forEach((x, i) => said.push(x + ' ' + (fonts[i]?.fonts ?? []).map(f => f.familyName + '|' + f.postScriptName).join(', ')))
}
fs.writeFileSync(out, said.join('\n') + '\n'); console.log(out, said.length, 'of', all.length); kid.kill(); setTimeout(() => process.exit(), 500)
