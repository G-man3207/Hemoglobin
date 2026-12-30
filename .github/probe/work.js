let one, two
const sum = a => { let n = 0; for (let i = 0; i < a.length; i += 1021) n = (n * 31 + a[i]) | 0; return n }
onmessage = async e => { const m = e.data; let out
  if (m.do === 'hello') { one = m.one; out = 'here' }
  if (m.do === 'sum') out = sum(new Uint8Array(one, m.from, m.size))
  if (m.do === 'write') { const a = new Uint8Array(one, m.from, m.size); a.fill(77); a.set(new Uint8Array(100000).map((_, i) => i), 333333); out = sum(a) }
  if (m.do === 'turns') { two ||= new Worker('second.js'); two.postMessage({ one, at: m.at, n: m.n }); const t = new Int32Array(one, m.at, 4); for (let i = 0; i < m.n; i++) { while (Atomics.load(t, 0) !== 2 * i + 1) Atomics.wait(t, 0, 2 * i, 2000); Atomics.store(t, 0, 2 * i + 2); Atomics.notify(t, 0) } out = Atomics.load(t, 0) }
  if (m.do === 'program') { const { instance } = await WebAssembly.instantiate(m.code, { m: { mem: m.mem } }), n = new Int32Array(m.mem.buffer); let ok = true; for (let i = 0; i < 1024; i++) { ok &&= n[i * 16384 + 1] === i * 7 + 1; instance.exports.f(i * 65536 + 400, i) } for (let i = 0; i < 1024; i++) ok &&= n[i * 16384 + 100] === i; out = ok }
  postMessage(out) }
