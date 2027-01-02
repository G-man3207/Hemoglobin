ObjC.import('Cocoa')
function run([pid, why]) {
  const code = s => [...s].reduce((n, c) => n * 256 + c.charCodeAt(0), 0), kind = $.NSAppleEventDescriptor
  const e = kind.appleEventWithEventClassEventIDTargetDescriptorReturnIDTransactionID(code('aevt'), code('quit'), kind.descriptorWithProcessIdentifier(+pid), -1, 0)
  if (why) e.setAttributeDescriptorForKeyword(kind.descriptorWithEnumCode(code(why)), code('why?'))
  const wrong = Ref(), r = e.sendEventWithOptionsTimeoutError(1, 8, wrong)
  return r.isNil() ? 'not sent: ' + ObjC.unwrap(wrong[0].localizedDescription) : 'sent'
}
