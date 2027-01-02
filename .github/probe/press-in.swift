import Cocoa
let exact = ProcessInfo.processInfo.environment["EXACT"] != nil
let words = Array(CommandLine.arguments.dropFirst())
let all = NSWorkspace.shared.runningApplications.filter { $0.localizedName == words[0] || $0.executableURL?.lastPathComponent == words[0] }
func get(_ x: AXUIElement, _ name: String) -> CFTypeRef? { var out: CFTypeRef?; return AXUIElementCopyAttributeValue(x, name as CFString, &out) == .success ? out : nil }
func said(_ x: AXUIElement) -> String { ["AXTitle", "AXDescription", "AXHelp", "AXIdentifier", "AXRoleDescription"].map { get(x, $0) as? String ?? "" }.filter { $0 != "" }.joined(separator: " / ") }
var seen: [String] = []
func find(_ x: AXUIElement, _ depth: Int) -> AXUIElement? {
    let role = get(x, "AXRole") as? String ?? "", name = said(x)
    if depth > 0 { seen.append("\(role) \(name)") }
    if role != "AXMenuBar" && role != "AXWindow" && role != "AXGroup", words.dropFirst().contains(where: { what in exact ? ["AXTitle", "AXDescription"].contains { get(x, $0) as? String == what } : name.localizedCaseInsensitiveContains(what) }) { return x }
    if depth > 14 { return nil }
    var kids = get(x, "AXChildren") as? [AXUIElement] ?? []
    if depth == 0 { kids += get(x, "AXWindows") as? [AXUIElement] ?? []; if let bar = get(x, "AXExtrasMenuBar") { kids.append(bar as! AXUIElement) } }
    for k in kids { if let y = find(k, depth + 1) { return y } }
    return nil
}
for a in all {
    if let x = find(AXUIElementCreateApplication(a.processIdentifier), 0) { print("press \(said(x)): \(AXUIElementPerformAction(x, "AXPress" as CFString).rawValue)"); exit(0) }
}
print("\(all.count) of \(words[0]) have none of \(words.dropFirst()): \(seen.prefix(60).joined(separator: "; "))")
