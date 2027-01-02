import Cocoa
setvbuf(stdout, nil, _IOLBF, 0)
let pid = pid_t(CommandLine.arguments[1])!, app = AXUIElementCreateApplication(pid); AXUIElementSetMessagingTimeout(app, 3)
var asked = 0, pages = 0, things = 0, broken = 0, stays = 0, chains = 0, badChains = 0; let from = Date()
func ms() -> Int { Int(Date().timeIntervalSince1970 * 1000) }
func get(_ x: AXUIElement, _ n: String) -> (CFTypeRef?, Int) { var out: CFTypeRef?; asked += 1; let e = AXUIElementCopyAttributeValue(x, n as CFString, &out); return (out, Int(e.rawValue)) }
func text(_ x: AXUIElement, _ n: String) -> String { get(x, n).0 as? String ?? "" }
func say(_ x: AXUIElement) -> String { "\(text(x, "AXRole")) “\([text(x, "AXTitle"), text(x, "AXDescription"), text(x, "AXValue")].first { $0 != "" }?.prefix(30) ?? "")”" }
func number(_ x: AXUIElement) -> String { String(describing: CFCopyDescription(x)!).replacingOccurrences(of: "\n", with: " ").suffix(90).description }
func up(_ x: AXUIElement, _ why: String) {
    chains += 1; var y = x, path: [String] = []
    for _ in 0..<40 { let (r, e) = get(y, "AXRole")
        if e != 0 { badChains += 1; print("  \(ms()) after \(why): \(path.joined(separator: " in ")) in SOMETHING THAT DOESN'T ANSWER, error \(e), \(number(y))"); return }
        path.append(say(y)); if (r as? String) == "AXWindow" { return }
        let (p, e2) = get(y, "AXParent"); guard let p, e2 == 0 else { badChains += 1; print("  \(ms()) after \(why): \(path.joined(separator: " in ")) has no parent, error \(e2), \(number(y))"); return }
        y = p as! AXUIElement } }
func walk(_ x: AXUIElement, _ d: Int, _ bad: inout [String]) {
    things += 1; let (r, e) = get(x, "AXRole"); if e != 0 || r == nil { bad.append("error \(e) at depth \(d), \(number(x))"); return }
    let (p, e2) = get(x, "AXParent"); if p == nil { bad.append("\(say(x)) has no parent, error \(e2), \(number(x))") }
    let (kids, e3) = get(x, "AXChildren"); if e3 != 0 && e3 != -25205 && e3 != -25212 { bad.append("\(say(x)) has no children, error \(e3), \(number(x))") }
    if d < 30 { for y in kids as? [AXUIElement] ?? [] { walk(y, d + 1, &bad) } } }
func through(_ web: AXUIElement, _ when: String) { var bad: [String] = []; walk(web, 0, &bad); if !bad.isEmpty { if when == "at once" { broken += bad.count } else { stays += bad.count }; print("  \(ms()) in \(say(web)) \(when): \(bad.count) don't answer: \(bad.prefix(4).joined(separator: " | "))") } }
var o: AXObserver?
AXObserverCreate(pid, { _, x, what, _ in let w = what as String
    if w == "AXUIElementDestroyed" { return }
    up(x, w); if w == "AXFocusedUIElementChanged", let f = get(app, "AXFocusedUIElement").0 { up(f as! AXUIElement, "what has the focus") }
    if w == "AXLoadComplete" { pages += 1; through(x, "at once"); DispatchQueue.main.asyncAfter(deadline: .now() + 0.9) { if get(x, "AXRole").1 == 0 { through(x, "a second later") } } }
}, &o)
for n in ["AXFocusedUIElementChanged", "AXLoadComplete", "AXElementBusyChanged", "AXUIElementDestroyed", "AXSelectedTextChanged", "AXValueChanged", "AXSelectedChildrenChanged", "AXExpandedChanged", "AXTitleChanged", "AXLayoutChanged"] { AXObserverAddNotification(o!, app, n as CFString, nil) }
CFRunLoopAddSource(CFRunLoopGetCurrent(), AXObserverGetRunLoopSource(o!), .defaultMode)
DispatchQueue.main.asyncAfter(deadline: .now() + Double(CommandLine.arguments[2])!) { print("  \(pages) pages, \(things) things, \(asked) questions: \(broken) things didn't answer at once, \(stays) a second later; of \(chains) ways up to the window \(badChains) broke off"); exit(0) }
signal(SIGTERM, SIG_IGN); let end = DispatchSource.makeSignalSource(signal: SIGTERM, queue: .main); end.setEventHandler { print("  \(pages) pages, \(things) things, \(asked) questions: \(broken) things didn't answer at once, \(stays) a second later; of \(chains) ways up to the window \(badChains) broke off"); exit(0) }; end.resume()
CFRunLoopRun()
