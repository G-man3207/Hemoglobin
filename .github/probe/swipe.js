ObjC.import('Cocoa')
function run(words) {
  const gesture = 29, swipe = 16
  const post = (phase, way) => { const e = $.CGEventCreate($()); $.CGEventSetType(e, gesture); $.CGEventSetIntegerValueField(e, 110, swipe); $.CGEventSetIntegerValueField(e, 132, phase); if (way) $.CGEventSetIntegerValueField(e, 115, way); $.CGEventPost(0, e); delay(0.05) }
  for (const way of words) { post(1, 0); post(4, way === 'left' ? 4 : 8); delay(1.2) }
}
