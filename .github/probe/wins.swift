import Cocoa
let words = Array(CommandLine.arguments.dropFirst())
func get(_ x: AXUIElement, _ name: String) -> CFTypeRef? { var out: CFTypeRef?; return AXUIElementCopyAttributeValue(x, name as CFString, &out) == .success ? out : nil }
let all = (CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements], kCGNullWindowID) as? [[String: Any]] ?? []).filter { !["Window Server", "Dock", "Control Center", "SystemUIServer", "Notification Center", "Spotlight"].contains($0["kCGWindowOwnerName"] as? String ?? "") }
func line(_ w: [String: Any]) -> String {
    let b = w["kCGWindowBounds"] as? [String: Double] ?? [:]
    return "\(w["kCGWindowOwnerName"] ?? "?")/\(w["kCGWindowName"] ?? "")@\(w["kCGWindowLayer"] ?? "?") \(Int(b["X"] ?? 0)),\(Int(b["Y"] ?? 0)) \(Int(b["Width"] ?? 0))x\(Int(b["Height"] ?? 0))"
}
func axWindows(_ name: String) -> [AXUIElement] {
    NSWorkspace.shared.runningApplications.filter { $0.localizedName == name || $0.executableURL?.lastPathComponent == name }.flatMap { get(AXUIElementCreateApplication($0.processIdentifier), "AXWindows") as? [AXUIElement] ?? [] }
}
if words.first == "full" {
    for w in axWindows(words[1]).prefix(1) { print("full: \(AXUIElementSetAttributeValue(w, "AXFullScreen" as CFString, (words.count > 2 ? kCFBooleanFalse : kCFBooleanTrue)).rawValue)") }
} else if words.first == "of" {
    for w in axWindows("hemo") where (get(w, "AXTitle") as? String ?? "").contains(words[1]) {
        var p = CGPoint.zero, s = CGSize.zero
        if let v = get(w, "AXPosition") { AXValueGetValue(v as! AXValue, .cgPoint, &p) }
        if let v = get(w, "AXSize") { AXValueGetValue(v as! AXValue, .cgSize, &s) }
        print("\(Int(p.x)) \(Int(p.y)) \(Int(s.width)) \(Int(s.height))"); break
    }
} else {
    let front = NSWorkspace.shared.frontmostApplication
    let key = front.flatMap { get(AXUIElementCreateApplication($0.processIdentifier), "AXFocusedWindow") }.map { get($0 as! AXUIElement, "AXTitle") as? String ?? "?" } ?? "none"
    print("  front to back: " + all.map(line).joined(separator: "; ") + ". In front: \(front?.localizedName ?? "nobody") with “\(key)”")
}
