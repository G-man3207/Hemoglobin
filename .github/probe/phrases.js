function run(a) {
  const vo = Application('VoiceOver'), system = Application('System Events'), said = () => { try { return vo.lastPhrase().content().replace(/\s+/g, ' ') } catch (e) { return `(${e.message})` } }
  const names = { shift: 'shift down', alt: 'option down', cmd: 'command down', ctrl: 'control down' }, held = a.slice(2).map(n => names[n]), out = []
  let was = said(); const from = Date.now()
  if (+a[1] >= 0) system.keyCode(+a[1], { using: held })
  while (Date.now() - from < a[0] * 1000) { const now = said(); if (now !== was) out.push(`“${now.slice(0, 110)}” (${Date.now() - from})`); was = now; delay(0.02) }
  return out.join(' ') || `nothing new after “${was.slice(0, 40)}”`
}
