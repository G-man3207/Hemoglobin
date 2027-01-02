import Cocoa
func ms(_ from: Date) -> String { "\(Int(Date().timeIntervalSince(from) * 1000)) ms" }
func ask(_ x: AXUIElement, _ name: String) -> (Int, CFTypeRef?, String) { var out: CFTypeRef?; let t = Date(); let e = AXUIElementCopyAttributeValue(x, name as CFString, &out); return (Int(e.rawValue), out, ms(t)) }
func role(_ x: AXUIElement) -> String { (ask(x, "AXRole").1 as? String ?? "?") + " “" + String((ask(x, "AXTitle").1 as? String ?? "").prefix(40)) + "”" }
var seen = 0, wrong = [Int: Int]()
func walk(_ x: AXUIElement, _ depth: Int) { seen += 1; let (e, kids, _) = ask(x, "AXChildren"); if e != 0 && e != -25212 && e != -25205 { wrong[e, default: 0] += 1 }; if depth < 40, let all = kids as? [AXUIElement] { for k in all { walk(k, depth + 1) } } }
print("  may ask: \(AXIsProcessTrusted())")
for word in CommandLine.arguments.dropFirst() {
    let app = AXUIElementCreateApplication(pid_t(word)!); AXUIElementSetMessagingTimeout(app, 5)
    var said: [String] = []
    for name in ["AXRole", "AXTitle", "AXWindows", "AXFocusedWindow", "AXMenuBar", "AXFocusedUIElement"] { let (e, v, t) = ask(app, name); said.append("\(name) \(e) \(t)" + (e == 0 && name == "AXWindows" ? " \((v as? [AXUIElement])?.count ?? 0)" : "")) }
    print("  \(word): " + said.joined(separator: ", "))
    if let all = ask(app, "AXWindows").1 as? [AXUIElement] { for w in all { let (e, v, t) = ask(w, "AXChildren"); let kids = v as? [AXUIElement] ?? []; print("    window \(role(w)): children \(e) \(t): \(kids.count): \(kids.prefix(12).map(role).joined(separator: ", "))") } }
    seen = 0; wrong = [:]; let t = Date(); walk(app, 0); print("    all together \(seen) things in \(ms(t)), errors \(wrong)")
}
