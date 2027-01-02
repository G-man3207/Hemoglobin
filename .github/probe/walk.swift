import Cocoa
let words = Array(CommandLine.arguments.dropFirst())
let pid = NSWorkspace.shared.runningApplications.last { $0.executableURL?.lastPathComponent == "hemo" && $0.activationPolicy == .regular }!.processIdentifier
let app = AXUIElementCreateApplication(pid); AXUIElementSetMessagingTimeout(app, 6)
var why = 0
func get(_ x: AXUIElement, _ name: String) -> CFTypeRef? { var out: CFTypeRef?; why = Int(AXUIElementCopyAttributeValue(x, name as CFString, &out).rawValue); return why == 0 ? out : nil }
func ask(_ x: AXUIElement, _ name: String, _ with: CFTypeRef) -> CFTypeRef? { var out: CFTypeRef?; why = Int(AXUIElementCopyParameterizedAttributeValue(x, name as CFString, with, &out).rawValue); return why == 0 ? out : nil }
func text(_ x: AXUIElement, _ name: String) -> String { get(x, name) as? String ?? "" }
func kids(_ x: AXUIElement) -> [AXUIElement] { get(x, "AXChildren") as? [AXUIElement] ?? [] }
func said(_ x: AXUIElement) -> String { "\(text(x, "AXRole")) “\([text(x, "AXTitle"), text(x, "AXDescription"), text(x, "AXValue")].filter { $0 != "" }.joined(separator: "/").prefix(50))”" }
func ms(_ from: Date) -> String { String(format: "%.0f ms", Date().timeIntervalSince(from) * 1000) }
var seen = 0
func find(_ x: AXUIElement, _ role: String, _ depth: Int = 0) -> AXUIElement? { seen += 1; if text(x, "AXRole") == role { return x }; if depth > 6 { return nil }; for y in kids(x).reversed() { if let f = find(y, role, depth + 1) { return f } }; return nil }
let window = get(app, "AXFocusedWindow") ?? get(app, "AXMainWindow")
guard let w = window else { print("  no window: \(why)"); exit(0) }
let win = w as! AXUIElement
if words[0] == "children" {
    var t = Date(); let all = kids(win); print("  the window has \(all.count) (error \(why), \(ms(t))): \(all.prefix(6).map(said).joined(separator: ", "))")
    t = Date(); if let page = find(win, "AXWebArea") { let a = Date(); let k = kids(page); print("  the page has \(k.count) (error \(why), \(ms(a)), found in \(ms(t))): \(k.prefix(4).map(said).joined(separator: ", "))") } else { print("  no page in it, \(ms(t))") }
    exit(0)
}
guard let page = find(win, "AXWebArea") else { print("  no page: \(why)"); exit(0) }
var at: AXUIElement? = nil
for i in 1...Int(words[1])! {
    var with: [String: Any] = ["AXDirection": "AXDirectionNext", "AXSearchKey": words[0], "AXResultsLimit": 1, "AXImmediateDescendantsOnly": false, "AXVisibleOnly": false]
    if let x = at { with["AXStartElement"] = x }
    let t = Date(); let got = ask(page, "AXUIElementsForSearchPredicate", with as CFDictionary) as? [AXUIElement] ?? []; let took = ms(t), e = why
    let t2 = Date(); let what = got.first.map(said) ?? "nothing"
    print("  \(i): \(took), error \(e), \(got.count): \(what), which took \(ms(t2)), in \(got.first.flatMap { get($0, "AXParent") }.map { said($0 as! AXUIElement) } ?? "nothing")")
    if got.isEmpty { break }; at = got[0]
}
