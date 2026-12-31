// types.mjs OURS OUT.json: which type a website hears for a chosen file, by its ending, on Windows: Chrome beside ours, asked as site/js/endings/uploads.mjs does it
import { spawn, execFileSync } from 'node:child_process'
import fs from 'node:fs'; import os from 'node:os'; import path from 'node:path'
const dir = fs.mkdtempSync(path.join(os.tmpdir(), 'types-')), sleep = t => new Promise(r => setTimeout(r, t)), known = JSON.parse(fs.readFileSync('.github/probe/uploads-chrome159.json')), names = known.map(x => x.n).filter(n => !/[<>:"|?*]/.test(n))
// Windows doesn't tell A.DOCX from a.docx.
const seen = new Set, mine = names.filter(n => !seen.has(n.toLowerCase()) && seen.add(n.toLowerCase())); for (const n of mine) fs.writeFileSync(path.join(dir, n), 'x')
fs.writeFileSync(path.join(dir, 'page.html'), '<input type=file id=f multiple>'); const files = mine.map(n => path.join(dir, n)), url = 'file:///' + path.join(dir, 'page.html').replaceAll('\\', '/')
const c = spawn('C:\\Program Files\\Google\\Chrome\\Application\\chrome.exe', ['--headless=new', '--no-first-run', '--remote-debugging-port=9333', '--user-data-dir=' + path.join(dir, 'p'), 'about:blank']); await sleep(5000)
const page = (await (await fetch('http://127.0.0.1:9333/json')).json()).find(x => x.type === 'page'), s = new WebSocket(page.webSocketDebuggerUrl); await new Promise(r => s.onopen = r)
let n = 0; const w = new Map; s.onmessage = e => { const m = JSON.parse(e.data); w.get(m.id)?.(m.result ?? m) }; const ask = (method, params = {}) => new Promise(r => { w.set(++n, r); s.send(JSON.stringify({ id: n, method, params })) })
await ask('Page.navigate', { url }); await sleep(1500); const { root } = await ask('DOM.getDocument'), { nodeId } = await ask('DOM.querySelector', { nodeId: root.nodeId, selector: '#f' }); await ask('DOM.setFileInputFiles', { nodeId, files }); await sleep(800)
const ASK = 'JSON.stringify([...document.getElementById("f").files].map(x => [x.name, x.type]))', theirs = Object.fromEntries(JSON.parse((await ask('Runtime.evaluate', { expression: ASK, returnByValue: true })).result.value)); c.kill()
const run = (...a) => execFileSync(process.argv[2], ['--session', 'types', ...a], { encoding: 'utf8', maxBuffer: 1 << 26 }); const own = {}
for (let i = 0; i < mine.length; i += 40) { run('open', url); run('upload', '#f', ...files.slice(i, i + 40)); const said = run('eval', ASK); const v = JSON.parse(said.trim()); for (const [a, b] of typeof v === 'string' ? JSON.parse(v) : v) own[a] = b }
try { run('quit') } catch { }
const linux = Object.fromEntries(known.map(x => [x.n, x.own])); let same = 0; const other = []; for (const x of mine) if (own[x] === theirs[x]) same++; else other.push(`${x.padEnd(14)} Chrome here ${(theirs[x] || '-').padEnd(48)} on Linux ${(linux[x] === theirs[x] ? '=' : linux[x] || '-').padEnd(48)} ours ${own[x] || '-'}`)
console.log(`${same} of ${mine.length} the same`); console.log(other.join('\n')); fs.writeFileSync(process.argv[3], JSON.stringify({ theirs, own }, null, 1)); process.exit()
