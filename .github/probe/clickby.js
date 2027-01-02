ObjC.import('Cocoa')
function run([x, y, button]) { for (const kind of [25, 26]) { $.CGEventPost(0, $.CGEventCreateMouseEvent($(), kind, { x: +x, y: +y }, +button)); delay(0.05) } }
