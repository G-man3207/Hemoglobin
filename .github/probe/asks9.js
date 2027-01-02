function run(a) {
  const vo = Application('VoiceOver'), system = Application('System Events'), said = () => { try { return vo.lastPhrase().content().replace(/\s+/g, ' ') } catch (e) { return `(${e.message})` } }
  const all = { right: 0, old: 0, silent: 0 }, out = []
  for (let i = 1; i <= +a[0]; i++) {
    try { vo.output(`Word ${i}`) } catch (e) { if (i === 1) out.push(`  no word of ours: ${e.message}`) }
    delay(0.35)
    let was = said(); const from = Date.now(), heard = []
    system.keyCode(i === 1 ? 49 : 36)
    while (Date.now() - from < 1400) { const now = said(); if (now !== was) heard.push([now, Date.now() - from]); was = now; delay(0.02) }
    const asks = heard.map(([x]) => +(/Question (\d+)/.exec(x)?.[1] ?? 0)).filter(n => n), last = asks[asks.length - 1], how = last === i ? 'right' : last ? 'old' : 'silent'
    all[how]++
    if (how !== 'right' || asks.length > 1 || i < 3) out.push(`  ${i} ${how}, at ${from}: ${heard.map(([x, t]) => `“${x.slice(0, 70)}” (${t})`).join(' ') || 'nothing'}`)
  }
  return `${out.join('\n')}\n  of ${a[0]} questions: ${all.right} with their own words, ${all.old} with those of the one before, ${all.silent} silent`
}
