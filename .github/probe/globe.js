ObjC.import('Cocoa')
function run(words) {
  const fn = 1 << 23
  const flags = f => { const e = $.CGEventCreateKeyboardEvent($(), 63, f !== 0); $.CGEventSetType(e, 12); $.CGEventSetFlags(e, f); $.CGEventPost(0, e); delay(0.05) }
  for (const code of words) {
    flags(fn)
    for (const down of [true, false]) { const e = $.CGEventCreateKeyboardEvent($(), +code, down); $.CGEventSetFlags(e, fn); $.CGEventPost(0, e); delay(0.05) }
    flags(0)
    delay(1)
  }
}
