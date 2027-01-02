import Cocoa
setvbuf(stdout, nil, _IOLBF, 0)
let app = AXUIElementCreateApplication(pid_t(CommandLine.arguments[1])!); AXUIElementSetMessagingTimeout(app, 3)
func get(_ x: AXUIElement, _ n: String) -> CFTypeRef? { var out: CFTypeRef?; return AXUIElementCopyAttributeValue(x, n as CFString, &out) == .success ? out : nil }
func say(_ x: AXUIElement) -> String { "\(get(x, "AXRole") as? String ?? "nobody") “\([get(x, "AXTitle"), get(x, "AXDescription")].compactMap { $0 as? String }.first { $0 != "" } ?? "")”" }
func about(_ x: AXUIElement) -> String { let d = get(x, "AXCustomContent") as? Data ?? Data(), s = String(decoding: d, as: UTF8.self); return s.range(of: "Question [0-9]+", options: .regularExpression).map { String(s[$0]) } ?? "no question" }
func ms() -> Int { Int(Date().timeIntervalSince1970 * 1000) }
var o: AXObserver?
AXObserverCreate(pid_t(CommandLine.arguments[1])!, { _, x, _, _ in
    let t = ms(); guard let f = get(app, "AXFocusedUIElement") else { print("  \(t) the focus is nowhere"); return }
    print("  \(t) told of \(say(x)), the focus is at \(say(f as! AXUIElement)): \(about(f as! AXUIElement)) (\(ms() - t) ms)")
}, &o)
AXObserverAddNotification(o!, app, "AXFocusedUIElementChanged" as CFString, nil)
CFRunLoopAddSource(CFRunLoopGetCurrent(), AXObserverGetRunLoopSource(o!), .defaultMode)
CFRunLoopRun()
