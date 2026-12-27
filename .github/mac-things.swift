// What a program like VoiceOver sees of the window of hemo, for mac-home.sh: things STEP...
//   tree [DEPTH]   all ROLE TEXT   press ROLE TEXT   does ROLE TEXT ACTION   set ROLE TEXT ATTRIBUTE VALUE   select ROLE TEXT FROM LENGTH
//   find KEY   read ROLE TEXT   at X Y   focus   watch SECONDS COMMAND
// ROLE and TEXT find a thing: the first with this role whose title, description or value has the text in it.
import Cocoa

// The headers have it since macOS 26, and the system for longer.
@_silgen_name("AXTextMarkerRangeCopyStartMarker") func start(_ range: CFTypeRef) -> CFTypeRef

setvbuf(stdout, nil, _IOLBF, 0)
var words = Array(CommandLine.arguments.dropFirst())
let pid = NSWorkspace.shared.runningApplications.last { $0.executableURL?.lastPathComponent == "hemo" && $0.activationPolicy == .regular }?.processIdentifier ?? 0
let app = AXUIElementCreateApplication(pid)
AXUIElementSetMessagingTimeout(app, 5)

var why = 0
func get(_ x: AXUIElement, _ name: String) -> CFTypeRef? {
    var out: CFTypeRef?
    why = Int(AXUIElementCopyAttributeValue(x, name as CFString, &out).rawValue)
    return why == 0 ? out : nil
}
func ask(_ x: AXUIElement, _ name: String, _ with: CFTypeRef) -> CFTypeRef? {
    var out: CFTypeRef?
    let e = AXUIElementCopyParameterizedAttributeValue(x, name as CFString, with, &out)
    if e != .success { print("  \(name): error \(e.rawValue)") }
    return out
}
func thing(_ x: CFTypeRef?) -> AXUIElement? { x != nil && CFGetTypeID(x!) == AXUIElementGetTypeID() ? (x as! AXUIElement) : nil }
func things(_ x: AXUIElement, _ name: String = "AXChildren") -> [AXUIElement] { get(x, name) as? [AXUIElement] ?? [] }
func text(_ x: AXUIElement, _ name: String) -> String { get(x, name) as? String ?? "" }
func say(_ v: CFTypeRef?) -> String {
    guard let v = v else { return "nothing" }
    if let x = thing(v) { return "<\(text(x, "AXRole")) \(name(x))>" }
    if CFGetTypeID(v) == AXValueGetTypeID() {
        let a = v as! AXValue
        var p = CGPoint.zero, s = CGSize.zero, r = CGRect.zero, n = CFRange()
        if AXValueGetValue(a, .cgPoint, &p) { return "\(Int(p.x)),\(Int(p.y))" }
        if AXValueGetValue(a, .cgSize, &s) { return "\(Int(s.width))x\(Int(s.height))" }
        if AXValueGetValue(a, .cgRect, &r) { return "\(Int(r.minX)),\(Int(r.minY)) \(Int(r.width))x\(Int(r.height))" }
        if AXValueGetValue(a, .cfRange, &n) { return "\(n.location)+\(n.length)" }
    }
    if let list = v as? [CFTypeRef] { return "[" + list.prefix(12).map(say).joined(separator: ", ") + (list.count > 12 ? ", … \(list.count)" : "") + "]" }
    if let s = v as? NSAttributedString { return "“\(s.string)” with \(s.attributes(at: 0, effectiveRange: nil).count) attributes" }
    if let s = v as? String { return "“\(s.replacingOccurrences(of: "\n", with: "↩"))”" }
    return "\(v)".replacingOccurrences(of: "\n", with: " ")
}
func name(_ x: AXUIElement) -> String { [text(x, "AXTitle"), text(x, "AXDescription"), get(x, "AXValue").map(say) ?? ""].filter { $0 != "" }.joined(separator: " / ") }
func place(_ x: AXUIElement) -> String { say(get(x, "AXPosition")) + " " + say(get(x, "AXSize")) }
var seen = 0
func tree(_ x: AXUIElement, _ depth: Int, _ most: Int) {
    seen += 1
    let sub = text(x, "AXSubrole")
    print(String(repeating: "  ", count: depth) + text(x, "AXRole") + (sub == "" ? "" : ".\(sub)") + " (\(text(x, "AXRoleDescription"))) \(name(x)) at \(place(x))")
    if depth < most { for y in things(x) { tree(y, depth + 1, most) } }
}
func search(_ x: AXUIElement, _ role: String, _ what: String) -> AXUIElement? {
    if text(x, "AXRole") == role && (what == "" || name(x).contains(what)) { return x }
    for y in things(x) { if let found = search(y, role, what) { return found } }
    return nil
}
func window() -> AXUIElement { thing(get(app, "AXFocusedWindow")) ?? things(app, "AXWindows").first ?? app }
func found() -> AXUIElement {
    let role = words.removeFirst(), what = words.removeFirst()
    guard let x = search(window(), role, what) else { print("there is no \(role) “\(what)”"); return app }
    return x
}
func shell(_ command: String) {
    let p = Process()
    p.executableURL = URL(fileURLWithPath: "/bin/bash")
    p.arguments = ["-c", command]
    try? p.run()
}

print("process \(pid), may ask: \(AXIsProcessTrusted())")
while !words.isEmpty {
    let step = words.removeFirst(), from = Date()
    switch step {
    case "tree":
        let most = words.first.flatMap(Int.init) ?? 30
        if words.first.flatMap(Int.init) != nil { words.removeFirst() }
        seen = 0
        tree(window(), 0, most)
        print("\(seen) things in \(Int(Date().timeIntervalSince(from) * 1000)) ms")
    case "all":
        let x = found()
        print(say(x) + " at \(place(x))")
        var names: CFArray?, more: CFArray?, does: CFArray?
        AXUIElementCopyAttributeNames(x, &names); AXUIElementCopyParameterizedAttributeNames(x, &more); AXUIElementCopyActionNames(x, &does)
        for n in (names as? [String] ?? []).sorted() where !["AXPosition", "AXSize", "AXTopLevelUIElement"].contains(n) {
            var can: DarwinBoolean = false
            AXUIElementIsAttributeSettable(x, n as CFString, &can)
            let v = get(x, n)
            print("  \(n)\(can.boolValue ? " (can be set)" : ""): \(v == nil ? "error \(why)" : say(v))")
        }
        print("  does \(does as? [String] ?? []), asks \((more as? [String] ?? []).count) more")
    case "press": print("press: \(AXUIElementPerformAction(found(), "AXPress" as CFString).rawValue)"); usleep(500_000)
    case "does": let x = found(); print("does: \(AXUIElementPerformAction(x, words.removeFirst() as CFString).rawValue)"); usleep(500_000)
    case "set":
        let x = found(), n = words.removeFirst(), v = words.removeFirst()
        let value: CFTypeRef = v == "true" ? kCFBooleanTrue : Double(v).map { $0 as CFNumber } ?? v as CFString
        print("set \(n): \(AXUIElementSetAttributeValue(x, n as CFString, value).rawValue)"); usleep(500_000)
        print("  now \(say(get(x, n)))")
    case "select":
        let x = found()
        var r = CFRange(location: Int(words.removeFirst())!, length: Int(words.removeFirst())!)
        print("select: \(AXUIElementSetAttributeValue(x, "AXSelectedTextRange" as CFString, AXValueCreate(.cfRange, &r)!).rawValue)"); usleep(300_000)
        print("  now \(say(get(x, "AXSelectedTextRange"))) \(say(get(x, "AXSelectedText"))) at \(say(ask(x, "AXBoundsForRange", AXValueCreate(.cfRange, &r)!)))")
    case "find":
        guard let web = search(window(), "AXWebArea", "") else { print("no page"); break }
        let key = words.removeFirst()
        print("\(key): \(say(ask(web, "AXUIElementsForSearchPredicate", ["AXSearchKey": key, "AXDirection": "AXDirectionNext", "AXResultsLimit": 50, "AXImmediateDescendantsOnly": false] as CFDictionary)))")
    case "read":
        // From the start of a thing word by word, and then its line and its sentence.
        let x = found()
        guard let web = search(window(), "AXWebArea", ""), let range = ask(web, "AXTextMarkerRangeForUIElement", x) else { break }
        print("all of it: \(say(ask(web, "AXStringForTextMarkerRange", range))), \(say(ask(web, "AXLengthForTextMarkerRange", range))) long at \(say(ask(web, "AXBoundsForTextMarkerRange", range)))")
        var mark = start(range), list: [String] = []
        for _ in 0..<12 {
            guard let word = ask(web, "AXRightWordTextMarkerRangeForTextMarker", mark), let next = ask(web, "AXNextWordEndTextMarkerForTextMarker", mark) else { break }
            list.append(say(ask(web, "AXStringForTextMarkerRange", word)))
            mark = next
        }
        print("word by word: \(list.joined(separator: " "))")
        for n in ["AXLineTextMarkerRangeForTextMarker", "AXSentenceTextMarkerRangeForTextMarker", "AXParagraphTextMarkerRangeForTextMarker"] { if let r = ask(web, n, mark) { print("\(n): \(say(ask(web, "AXStringForTextMarkerRange", r)))") } }
        print("there: \(say(ask(web, "AXUIElementForTextMarker", mark))), selected \(say(get(web, "AXSelectedTextMarkerRange").flatMap { ask(web, "AXStringForTextMarkerRange", $0) }))")
    case "at":
        var x: AXUIElement?
        let e = AXUIElementCopyElementAtPosition(app, Float(words.removeFirst())!, Float(words.removeFirst())!, &x)
        print("at: \(x.map { say($0) + " at \(place($0))" } ?? "error \(e.rawValue)")")
    case "focus": print("focus: \(say(get(app, "AXFocusedUIElement"))) in \(say(get(app, "AXFocusedWindow")))")
    case "watch":
        let seconds = Double(words.removeFirst())!, command = words.removeFirst()
        var o: AXObserver?
        AXObserverCreateWithInfoCallback(pid, { _, x, what, more, _ in print("  heard \(what) of \(say(x))\((more as? [String: Any])?["AXAnnouncementKey"].map { ": “\($0)”" } ?? "")") }, &o)
        for n in ["AXFocusedUIElementChanged", "AXValueChanged", "AXSelectedTextChanged", "AXLiveRegionChanged", "AXLiveRegionCreated", "AXLoadComplete", "AXAnnouncementRequested", "AXExpandedChanged", "AXTitleChanged", "AXUIElementDestroyed", "AXRowExpanded", "AXSelectedChildrenChanged", "AXLayoutComplete"] {
            let e = AXObserverAddNotification(o!, app, n as CFString, nil)
            if e != .success { print("  can't listen for \(n): \(e.rawValue)") }
        }
        CFRunLoopAddSource(CFRunLoopGetCurrent(), AXObserverGetRunLoopSource(o!), .defaultMode)
        shell(command)
        CFRunLoopRunInMode(.defaultMode, seconds, false)
    default: print("What is \(step)?")
    }
}
