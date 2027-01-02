ObjC.import('Cocoa')
ObjC.bindFunction('kill', ['int', ['int', 'int']])
function run([pid, why, seconds]) {
  const code = s => [...s].reduce((n, c) => n * 256 + c.charCodeAt(0), 0), kind = $.NSAppleEventDescriptor, wrong = Ref()
  const e = kind.appleEventWithEventClassEventIDTargetDescriptorReturnIDTransactionID(code('aevt'), code('quit'), kind.descriptorWithProcessIdentifier(+pid), -1, 0)
  e.setAttributeDescriptorForKeyword(kind.descriptorWithEnumCode(code(why)), code('why?'))
  const from = Date.now(), r = e.sendEventWithOptionsTimeoutError(3, 45, wrong), heard = Date.now() - from
  const n = r.isNil() ? null : r.paramDescriptorForKeyword(code('errn')), no = n && !n.isNil() ? n.int32Value : 0
  const said = r.isNil() ? `it ended without a word after ${heard} ms (${wrong[0].code})` : no ? `IT SAID NO (${no}) after ${heard} ms` : `it said yes after ${heard} ms`
  const until = Date.now() + (+seconds || 8) * 1000, there = () => $.kill(+pid, 0) === 0
  while (there() && Date.now() < until) delay(0.01)
  return `${said}, ${there() ? 'STILL THERE' : `gone ${Date.now() - from} ms after the question`}`
}
