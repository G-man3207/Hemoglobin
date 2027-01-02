import Cocoa
setvbuf(stdout, nil, _IOLBF, 0)
let app = AXUIElementCreateApplication(pid_t(CommandLine.arguments[1])!); AXUIElementSetMessagingTimeout(app, 5)
var why = 0
func get(_ x: AXUIElement, _ n: String) -> CFTypeRef? { var out: CFTypeRef?; let e = AXUIElementCopyAttributeValue(x, n as CFString, &out); why = Int(e.rawValue); return e == .success ? out : nil }
func text(_ x: AXUIElement, _ n: String) -> String { get(x, n) as? String ?? "" }
func kids(_ x: AXUIElement) -> [AXUIElement] { get(x, "AXChildren") as? [AXUIElement] ?? [] }
func said(_ x: AXUIElement, _ d: Int = 0) -> String { let own = [text(x, "AXTitle"), text(x, "AXDescription"), text(x, "AXValue")].first { $0 != "" } ?? ""; return own != "" || d > 5 ? own : kids(x).map { said($0, d + 1) }.joined(separator: " ") }
func one(_ x: AXUIElement) -> String { "\(text(x, "AXRole"))\(text(x, "AXSubrole") == "" ? "" : "." + text(x, "AXSubrole")) “\(said(x).prefix(44))” id “\(text(x, "AXDOMIdentifier"))”" }
func walk(_ x: AXUIElement, _ d: Int) {
    if text(x, "AXRole") == "AXLink" { let v = get(x, "AXLinkedUIElements"), e = why; let all = v as? [AXUIElement] ?? []
        print("  \(said(x)): \(e == 0 ? "\(all.count)" : "error \(e)") " + all.map { y in "\(one(y)), in \(get(y, "AXParent").map { one($0 as! AXUIElement) } ?? "nothing"), \(kids(y).count) in it" }.joined(separator: " | ")) }
    if d < 40 { for y in kids(x) { walk(y, d + 1) } } }
func web(_ x: AXUIElement, _ d: Int) -> AXUIElement? { if text(x, "AXRole") == "AXWebArea" { return x }; if d < 30 { for y in kids(x) { if let w = web(y, d + 1) { return w } } }; return nil }
if let w = web(app, 0) { walk(w, 0) } else { print("  no page") }
