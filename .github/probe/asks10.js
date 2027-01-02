function run(a) {
  const vo = Application('VoiceOver'), system = Application('System Events'), said = () => { try { return vo.lastPhrase().content().replace(/\s+/g, ' ') } catch (e) { return `(${e.message})` } }
  const names = { shift: 'shift down', cmd: 'command down', ctrl: 'control down', alt: 'option down' }, out = []
  a.slice(1).forEach((step, i) => {
    const [label, keys] = step.split('='), [code, ...held] = keys.split('+')
    try { vo.output(`Word ${i + 1}`) } catch (e) {}
    delay(0.4)
    let was = said(); const from = Date.now(), heard = []
    system.keyCode(+code, { using: held.map(n => names[n]) })
    while (Date.now() - from < a[0] * 1000) { const now = said(); if (now !== was) heard.push(`“${now.slice(0, 130)}” (${Date.now() - from})`); was = now; delay(0.02) }
    out.push(`  ${label} | ${heard.join(' ') || 'nothing'}`)
  })
  return out.join('\n')
}
