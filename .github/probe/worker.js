let program, memory
onmessage = e => {
  const m = e.data
  if (m.module) { program = new WebAssembly.Instance(m.module, { env: { memory: m.memory } }).exports; memory = m.memory; program.stack(m.stack); self.at = m.at; return postMessage('ready') }
  if (m.ping !== undefined) return postMessage(m.ping)
  if (m.pong) {
    // Two threads hand a number on, each waits until it is its turn.
    const a = new Int32Array(memory.buffer, m.pong, 2), me = m.first ? 0 : 1, t = performance.now()
    for (let i = 0; i < m.times; i++) {
      for (let v; (v = Atomics.load(a, 0)) % 2 != me;) Atomics.wait(a, 0, v)
      Atomics.add(a, 0, 1); Atomics.notify(a, 0)
    }
    return postMessage((performance.now() - t) / m.times / 2)
  }
  postMessage(program[m.k](self.at, m.n, m.rounds))
}
