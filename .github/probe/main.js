// Each kernel in memory of its own, in shared memory that no other thread has yet, in the same once a Worker has it, and in several Workers at once.
const N = 1 << 20, PAGES = 512
const scale = +(new URLSearchParams(location.search).get('scale') ?? 1)
const rounds = { mandel: 100, sum32: 30, copy8: 12, mix64: 20, axpy: 30, sieve: 3, quick: 1, blur: 60, move: 1500, lock: 200000 }
const say = x => { document.getElementById('o').textContent += '\n' + x }
const [own, shared] = await Promise.all(['own.wasm', 'shared.wasm'].map(async f => WebAssembly.compile(await (await fetch(f)).arrayBuffer())))
const memories = { own: new WebAssembly.Memory({ initial: PAGES, maximum: PAGES }), shared: new WebAssembly.Memory({ initial: PAGES, maximum: PAGES, shared: true }) }
const at = t => (2 << 20) + t * N
const programs = { own: (await WebAssembly.instantiate(own, { env: { memory: memories.own } })).exports, shared: (await WebAssembly.instantiate(shared, { env: { memory: memories.shared } })).exports }
programs.shared.stack(1 << 20); programs.own.stack(1 << 20)
const all = { agent: new URLSearchParams(location.search).get('name') ?? navigator.userAgent }
const answers = {}
function here(kind, column) {
  for (const k in rounds) {
    if (!programs[kind][k]) continue
    new Uint8Array(memories[kind].buffer, at(0), N).fill(0x5A)
    const n = Math.max(1, Math.round(rounds[k] * scale)), t = performance.now(), x = programs[kind][k](at(0), N, n)
    ;(all[k] ??= {})[column] = +(performance.now() - t).toFixed(1)
    if (k != 'lock') { answers[k] ??= x; if (answers[k] != x) all[k].wrong = column }
  }
  say(column + ' done')
}
here('own', 'own')
here('shared', 'alone')
const workers = []
const ready = w => new Promise(f => { w.onmessage = e => f(e.data) })
async function more(n) {
  while (workers.length < n) {
    const w = new Worker('worker.js'), t = workers.length
    w.postMessage({ module: shared, memory: memories.shared, stack: 65536 * (t + 17), at: at(t + 1) })
    await ready(w)
    workers.push(w)
  }
}
let t = performance.now()
await more(1)
all.start = +(performance.now() - t).toFixed(1)
here('shared', 'common')
for (const n of [1, 2, 4, 8]) {
  await more(n)
  for (const k in rounds) {
    new Int32Array(memories.shared.buffer, 64, 2).fill(0)
    new Uint8Array(memories.shared.buffer, at(1), n * N).fill(0x5A)
    const t = performance.now()
    const r = workers.slice(0, n).map(w => { const p = ready(w); w.postMessage({ k, n: N, rounds: Math.max(1, Math.round(rounds[k] * scale)) }); return p })
    const xs = await Promise.all(r)
    all[k][n] = +(performance.now() - t).toFixed(1)
    if (k == 'lock') { const c = new Int32Array(memories.shared.buffer, 64, 2)[1]; if (c != n * Math.max(1, Math.round(rounds[k] * scale))) all[k].wrong = n + ': ' + c }
    else if (xs.some(x => x != answers[k])) all[k].wrong = n
  }
  say(n + ' done')
}
// A message there and back, and a wait that another thread ends.
t = performance.now()
for (let i = 0; i < 200; i++) { const p = ready(workers[0]); workers[0].postMessage({ ping: i }); await p }
all.ping = +((performance.now() - t) / 200).toFixed(3)
const flags = new Int32Array(memories.shared.buffer, 128, 2)
const p = ready(workers[0]); workers[0].postMessage({ pong: 128, times: 2000 })
await new Promise(f => setTimeout(f, 50))
const other = ready(workers[1]); workers[1].postMessage({ pong: 128, times: 2000, first: true })
all.wake = +((await other)).toFixed(4)
await p
await fetch('/result', { method: 'POST', body: JSON.stringify(all) })
say(JSON.stringify(all))
