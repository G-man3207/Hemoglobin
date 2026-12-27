// The hands of somebody at a Mac, for mac-window.sh: osascript -l JavaScript .github/mac-hands.js STEP...
//   move X Y   by DX DY   click X Y [TIMES]   press X Y [cmd] [shift] [alt] [ctrl]   down X Y   drag X Y   up X Y   right X Y   wheel DX DY
//   fingers DX DY TIMES   off   pinch BY TIMES   taps   key CODE [cmd] [shift] [alt] [ctrl]   hold CODE MS   type TEXT   writes SOURCE   wait MS
//   media CODE
// Places count from the top left of the screen, in points. CODE is the number of a key on Apple's keyboards. `fingers` scroll on a touchpad until
// they are `off`, and `taps` are two of them twice. SOURCE is the beginning of what the system calls an input method. The keys for what plays have
// numbers of their own: 16 to play and to pause, 17 for the next and 18 for the one before.
ObjC.import('Cocoa')
ObjC.import('Carbon')
ObjC.bindFunction('TISCreateInputSourceList', ['id', ['id', 'bool']])
ObjC.bindFunction('TISGetInputSourceProperty', ['id', ['id', 'id']])
ObjC.bindFunction('TISEnableInputSource', ['int', ['id']])
ObjC.bindFunction('TISSelectInputSource', ['int', ['id']])
const FLAGS = { shift: 1 << 17, ctrl: 1 << 18, alt: 1 << 19, cmd: 1 << 20 }
const [DOWN, UP, RIGHT_DOWN, RIGHT_UP, MOVE, DRAG] = [1, 2, 3, 4, 5, 6]
// The keys of an American keyboard, and which of them need shift for that.
const CODES = { ' ': [49], '.': [47], '/': [44], '<': [43, 1], '>': [47, 1], '(': [25, 1], ')': [29, 1], _: [27, 1], '-': [27], ',': [43], ':': [41, 1], '?': [44, 1], '=': [24] }
;[29, 18, 19, 20, 21, 23, 22, 26, 28, 25].forEach((code, i) => { CODES[i] = [code] })
;[...'asdfhgzxcv bqweryt'].forEach((c, i) => { if (c !== ' ') CODES[c] = [i] })
Object.assign(CODES, { o: [31], u: [32], i: [34], p: [35], l: [37], j: [38], k: [40], n: [45], m: [46] })
const post = e => { $.CGEventPost(0, e); delay(0.02) }
const flags = names => names.reduce((all, name) => all | FLAGS[name], 0)
const mouse = (kind, x, y, times = 1, names = []) => {
  const e = $.CGEventCreateMouseEvent($(), kind, { x, y }, kind === RIGHT_DOWN || kind === RIGHT_UP ? 1 : 0)
  $.CGEventSetIntegerValueField(e, 1, times)
  $.CGEventSetFlags(e, flags(names))
  post(e)
}
const key = (code, names, text, times = 1) => {
  for (let i = 0; i <= times; i++) {
    const e = $.CGEventCreateKeyboardEvent($(), code, i < times)
    $.CGEventSetFlags(e, flags(names))
    if (i > 0 && i < times) $.CGEventSetIntegerValueField(e, 8, 1), delay(0.06)
    if (text) $.CGEventKeyboardSetUnicodeString(e, text.length, text)
    post(e)
  }
}
const scroll = (dx, dy, phase = 0) => {
  const e = $.CGEventCreateScrollWheelEvent2($(), 0, 2, dy, dx, 0)
  if (phase) $.CGEventSetIntegerValueField(e, 99, phase)
  $.CGEventSetFlags(e, 0)
  post(e)
}
const pinch = (by, phase) => {
  const e = $.CGEventCreate($()), gesture = 29, magnify = 8
  $.CGEventSetType(e, gesture)
  $.CGEventSetIntegerValueField(e, 110, magnify)
  $.CGEventSetDoubleValueField(e, 113, by)
  $.CGEventSetIntegerValueField(e, 132, phase)
  post(e)
}
// Two fingers that tap twice.
const taps = () => {
  const e = $.CGEventCreate($()), gesture = 29, zoom = 22
  $.CGEventSetType(e, gesture)
  $.CGEventSetIntegerValueField(e, 110, zoom)
  post(e)
}
const media = code => {
  const system = 14, keys = 8
  for (const state of [10, 11]) {
    post($.NSEvent.otherEventWithTypeLocationModifierFlagsTimestampWindowNumberContextSubtypeData1Data2(system, { x: 0, y: 0 }, state << 8, 0, 0, $(), keys, code << 16 | state << 8, -1).CGEvent)
  }
}
const writes = source => {
  const all = $.TISCreateInputSourceList($(), true), name = s => ObjC.unwrap($.TISGetInputSourceProperty(s, $('TISPropertyInputSourceID'))) ?? ''
  const found = []
  for (let i = 0; i < all.count; i++) { const s = all.objectAtIndex(i); if (name(s).startsWith(source)) found.push(s), $.TISEnableInputSource(s) }
  console.log(`${source}: ${found.map(name).join(' ') || 'there is none'}: ${found.map(s => $.TISSelectInputSource(s)).join(' ')}`)
}
function run(words) {
  // Where the mouse is.
  const now = $.NSEvent.mouseLocation
  let x = now.x, y = $.NSScreen.screens.objectAtIndex(0).frame.size.height - now.y
  const number = () => +words.shift()
  const place = () => { x = number(); y = number() }
  const names = () => { const all = []; while (words[0] in FLAGS) all.push(words.shift()); return all }
  while (words.length) {
    const step = words.shift()
    if (step === 'move') place(), mouse(MOVE, x, y)
    else if (step === 'by') {
      const e = $.CGEventCreateMouseEvent($(), MOVE, { x, y }, 0)
      for (const field of [4, 5]) $.CGEventSetIntegerValueField(e, field, number())
      post(e)
    }
    else if (step === 'click') {
      place()
      mouse(MOVE, x, y)
      const times = /^\d+$/.test(words[0]) ? number() : 1
      for (let i = 1; i <= times; i++) mouse(DOWN, x, y, i), mouse(UP, x, y, i)
    } else if (step === 'down') place(), mouse(MOVE, x, y), mouse(DOWN, x, y)
    else if (step === 'drag') {
      const [from_x, from_y] = [x, y]
      place()
      for (let i = 1; i <= 20; i++) mouse(DRAG, from_x + (x - from_x) * i / 20, from_y + (y - from_y) * i / 20)
    } else if (step === 'up') place(), mouse(UP, x, y)
    else if (step === 'right') place(), mouse(MOVE, x, y), mouse(RIGHT_DOWN, x, y), mouse(RIGHT_UP, x, y)
    else if (step === 'wheel') scroll(number(), number())
    else if (step === 'fingers') { const dx = number(), dy = number(); scroll(0, 0, 1); for (let i = number(); i > 0; i--) scroll(dx, dy, 2) }
    else if (step === 'off') scroll(0, 0, 4)
    else if (step === 'pinch') { const by = number(); pinch(0, 1); for (let i = number(); i > 0; i--) pinch(by, 2); pinch(0, 4) }
    else if (step === 'taps') taps()
    else if (step === 'media') media(number())
    else if (step === 'writes') writes(words.shift())
    else if (step === 'press') { place(); const held = names(); mouse(MOVE, x, y, 1, held); mouse(DOWN, x, y, 1, held); mouse(UP, x, y, 1, held) }
    else if (step === 'key') { const code = number(); key(code, names()) }
    else if (step === 'hold') { const code = number(); key(code, [], undefined, number() / 80) }
    else if (step === 'type') for (const c of words.shift()) key(...CODES[c.toLowerCase()] ? [CODES[c.toLowerCase()][0], c !== c.toLowerCase() || CODES[c.toLowerCase()][1] ? ['shift'] : []] : [0, [], c])
    else if (step === 'wait') delay(number() / 1000)
    else throw new Error(`What is ${step}?`)
  }
}
