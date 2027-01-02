import Cocoa
setvbuf(stdout, nil, _IOLBF, 0)
let pid = pid_t(CommandLine.arguments[1])!, app = AXUIElementCreateApplication(pid); AXUIElementSetMessagingTimeout(app, 5)
func get(_ x: AXUIElement, _ n: String) -> CFTypeRef? { var out: CFTypeRef?; return AXUIElementCopyAttributeValue(x, n as CFString, &out) == .success ? out : nil }
func text(_ x: AXUIElement, _ n: String) -> String { get(x, n) as? String ?? "" }
func ask(_ x: AXUIElement, _ n: String, _ w: CFTypeRef) -> CFTypeRef? { var out: CFTypeRef?; return AXUIElementCopyParameterizedAttributeValue(x, n as CFString, w, &out) == .success ? out : nil }
func say(_ x: AXUIElement) -> String { "\(text(x, "AXRole")) “\([text(x, "AXTitle"), text(x, "AXDescription"), text(x, "AXValue")].filter { $0 != "" }.joined(separator: " / ").prefix(50))”" }
func value(_ v: Any) -> String {
    let c = v as CFTypeRef
    if CFGetTypeID(c) == AXUIElementGetTypeID() { return say(c as! AXUIElement) }
    if CFGetTypeID(c) == AXTextMarkerRangeGetTypeID() || CFGetTypeID(c) == AXTextMarkerGetTypeID() { return "a text marker" + (CFGetTypeID(c) == AXTextMarkerRangeGetTypeID() ? " range" : "") }
    return "\(v)".replacingOccurrences(of: "\n", with: " ").prefix(420).description
}
var webs: [AXUIElement] = []
func look(_ x: AXUIElement, _ d: Int) { if text(x, "AXRole") == "AXWebArea" { webs.append(x); return }; if d < 25 { for y in get(x, "AXChildren") as? [AXUIElement] ?? [] { look(y, d + 1) } } }
look(app, 0)
let from = Date(); var o: AXObserver?
AXObserverCreateWithInfoCallback(pid, { _, x, what, more, on in
    let all = (more as? [String: Any]) ?? [:]
    print("    \(Int(Date().timeIntervalSince(from) * 1000)) ms \(on == nil ? "" : "(asked at the page) ")\(what) of \(say(x))" + (all.isEmpty ? "" : " with " + all.map { "\($0.key): \(value($0.value))" }.sorted().joined(separator: ", ")))
}, &o)
let names = (try! String(contentsOfFile: "/tmp/names", encoding: .utf8)).split(separator: "\n").map(String.init)
var no: [String] = []
for n in names { if AXObserverAddNotification(o!, app, n as CFString, nil) != .success { no.append(n) }; for w in webs { AXObserverAddNotification(o!, w, n as CFString, UnsafeMutableRawPointer(bitPattern: 1)) } }
print("  began at \(Int(from.timeIntervalSince1970 * 1000)) ms"); print("  listens for \(names.count - no.count) of \(names.count) kinds at \(webs.count) pages and the app")
CFRunLoopAddSource(CFRunLoopGetCurrent(), AXObserverGetRunLoopSource(o!), .defaultMode)
let p = Process(); p.executableURL = URL(fileURLWithPath: "/bin/bash"); p.arguments = ["-c", CommandLine.arguments[3]]; try? p.run()
CFRunLoopRunInMode(.defaultMode, Double(CommandLine.arguments[2])!, false)
if let w = webs.first { print("  afterwards: the page's AXSelectedTextMarkerRange \(get(w, "AXSelectedTextMarkerRange").map { r in "\(value(r)) “\(ask(w, "AXStringForTextMarkerRange", r) as? String ?? "?")” at \(ask(w, "AXBoundsForTextMarkerRange", r).map { v in var q = CGRect.zero; AXValueGetValue(v as! AXValue, .cgRect, &q); return "\(q)" } ?? "?")" } ?? "nothing"), focus \(get(app, "AXFocusedUIElement").map { say($0 as! AXUIElement) } ?? "nowhere")") }
