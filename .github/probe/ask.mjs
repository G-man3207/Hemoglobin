// ask.mjs SCRIPT SECONDS: asks the first page of the browser at port 9333 until SCRIPT has an answer that isn't null.
const [script, seconds] = process.argv.slice(2), wait = ms => new Promise(r => setTimeout(r, ms)), until = Date.now() + seconds * 1000
let page; while (!page && Date.now() < until) { try { page = (await (await fetch('http://127.0.0.1:9333/json')).json()).find(x => x.type === 'page' && x.url.startsWith('http')) } catch { } if (!page) await wait(500) }
const s = new WebSocket(page.webSocketDebuggerUrl); await new Promise(r => { s.onopen = r })
let n = 0; const ask = () => new Promise(r => { const id = ++n; s.onmessage = m => { const x = JSON.parse(m.data); if (x.id === id) r(x.result?.result?.value) }; s.send(JSON.stringify({ id, method: 'Runtime.evaluate', params: { expression: script, returnByValue: true } })) })
let said; while (said == null && Date.now() < until) { said = await ask(); if (said == null) await wait(1000) }
console.log(said ?? 'no answer'); process.exit(0)
