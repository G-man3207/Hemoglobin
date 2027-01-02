import Cocoa
let words = Array(CommandLine.arguments.dropFirst())
func get(_ x: AXUIElement, _ name: String) -> CFTypeRef? { var out: CFTypeRef?; return AXUIElementCopyAttributeValue(x, name as CFString, &out) == .success ? out : nil }
func text(_ x: AXUIElement) -> String { ["AXTitle", "AXDescription", "AXFilename", "AXValue"].map { get(x, $0) as? String ?? "" }.joined(separator: "|") }
var left = 4000
func walk(_ x: AXUIElement, _ depth: Int) -> AXUIElement? {
    left -= 1
    if left < 0 || depth > 18 { return nil }
    if text(x).contains(words[1]) && (words.count < 3 || get(x, "AXRole") as? String == words[2]) { return x }
    for k in get(x, "AXChildren") as? [AXUIElement] ?? [] { if let found = walk(k, depth + 1) { return found } }
    return nil
}
for a in NSWorkspace.shared.runningApplications where a.localizedName == words[0] || a.executableURL?.lastPathComponent == words[0] {
    let app = AXUIElementCreateApplication(a.processIdentifier); AXUIElementSetMessagingTimeout(app, 2)
    guard let x = walk(app, 0) else { continue }
    var p = CGPoint.zero, s = CGSize.zero
    if let v = get(x, "AXPosition") { AXValueGetValue(v as! AXValue, .cgPoint, &p) }
    if let v = get(x, "AXSize") { AXValueGetValue(v as! AXValue, .cgSize, &s) }
    print("\(Int(p.x + s.width / 2)) \(Int(p.y + s.height / 2)) \(Int(s.width)) \(Int(s.height))"); exit(0)
}
print("0 0 0 0")
