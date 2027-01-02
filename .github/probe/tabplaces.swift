import Cocoa
let name = CommandLine.arguments[1], pid = NSWorkspace.shared.runningApplications.last { ($0.localizedName == name || $0.executableURL?.lastPathComponent == name) && $0.activationPolicy == .regular }?.processIdentifier ?? 0
let app = AXUIElementCreateApplication(pid); AXUIElementSetMessagingTimeout(app, 5)
func get(_ x: AXUIElement, _ n: String) -> CFTypeRef? { var o: CFTypeRef?; return AXUIElementCopyAttributeValue(x, n as CFString, &o) == .success ? o : nil }
func text(_ x: AXUIElement, _ n: String) -> String { get(x, n) as? String ?? "" }
func walk(_ x: AXUIElement, _ depth: Int, _ inside: Bool) {
    let role = text(x, "AXRole")
    if role == "AXWebArea", CommandLine.arguments.count > 2, let p = get(x, "AXPosition"), let s = get(x, "AXSize") {
        var at = CGPoint.zero, size = CGSize.zero; AXValueGetValue(p as! AXValue, .cgPoint, &at); AXValueGetValue(s as! AXValue, .cgSize, &size); print(Int(at.x), Int(at.y), Int(size.width), Int(size.height), text(x, "AXTitle"), text(x, "AXDescription")) }
    if role == "AXWebArea" || depth > 25 { return }
    if role == "AXRadioButton" || text(x, "AXSubrole") == "AXTabButton", inside || text(x, "AXSubrole") == "AXTabButton", let p = get(x, "AXPosition"), let s = get(x, "AXSize") {
        var at = CGPoint.zero, size = CGSize.zero; AXValueGetValue(p as! AXValue, .cgPoint, &at); AXValueGetValue(s as! AXValue, .cgSize, &size)
        print(Int(at.x + size.width / 2), Int(at.y + size.height / 2), [text(x, "AXTitle"), text(x, "AXDescription"), text(x, "AXHelp")].first { $0 != "" } ?? "") }
    for y in get(x, "AXChildren") as? [AXUIElement] ?? [] { walk(y, depth + 1, inside || role == "AXTabGroup") }
}
if let w = get(app, "AXFocusedWindow") ?? (get(app, "AXWindows") as? [AXUIElement])?.first { walk(w as! AXUIElement, 0, false) }
