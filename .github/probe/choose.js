ObjC.import('Cocoa'); ObjC.import('Carbon')
ObjC.bindFunction('TISCreateInputSourceList', ['id', ['id', 'bool']]); ObjC.bindFunction('TISGetInputSourceProperty', ['id', ['id', 'id']]); ObjC.bindFunction('TISEnableInputSource', ['int', ['id']]); ObjC.bindFunction('TISSelectInputSource', ['int', ['id']])
function run([id]) {
  const all = $.TISCreateInputSourceList($(), true), name = s => ObjC.unwrap($.TISGetInputSourceProperty(s, $('TISPropertyInputSourceID'))) ?? ''
  let out = 'there is none'
  for (let i = 0; i < all.count; i++) if (id.startsWith(name(all.objectAtIndex(i)))) $.TISEnableInputSource(all.objectAtIndex(i))
  for (let i = 0; i < all.count; i++) if (name(all.objectAtIndex(i)) === id) out = $.TISSelectInputSource(all.objectAtIndex(i))
  return `${id}: ${out}`
}
