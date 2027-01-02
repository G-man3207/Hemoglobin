import Cocoa
let app = AXUIElementCreateApplication(pid_t(CommandLine.arguments[1])!); AXUIElementSetMessagingTimeout(app, 4)
func get(_ x: AXUIElement, _ n: String) -> CFTypeRef? { var out: CFTypeRef?; return AXUIElementCopyAttributeValue(x, n as CFString, &out) == .success ? out : nil }
func text(_ x: AXUIElement, _ n: String) -> String { get(x, n) as? String ?? "" }
func say(_ v: CFTypeRef) -> String {
    if CFGetTypeID(v) == AXUIElementGetTypeID() { let x = v as! AXUIElement; return "<\(text(x, "AXRole")) \(text(x, "AXTitle"))\(text(x, "AXDescription"))>" }
    if let all = v as? [AnyObject] { return "[\(all.count)" + (all.count < 6 ? ": " + all.map { say($0 as CFTypeRef) }.joined(separator: ", ") : "") + "]" }
    if let d = v as? Data, let all = (try? PropertyListSerialization.propertyList(from: d, options: [], format: nil)) as? [String: Any], let o = all["$objects"] { return "\(o)".split(whereSeparator: { $0.isWhitespace }).joined(separator: " ").prefix(500).description }
    return "\(v)".replacingOccurrences(of: "\n", with: " ").prefix(70).description
}
let dull: Set = ["AXPosition", "AXSize", "AXFrame", "AXParent", "AXChildren", "AXWindow", "AXTopLevelUIElement", "AXVisibleChildren", "AXChildrenInNavigationOrder", "AXStartTextMarker", "AXEndTextMarker", "AXSelectedTextMarkerRange", "AXVisibleCharacterRange", "AXRoleDescription", "AXActivationPoint", "AXPreventKeyboardDOMEventDispatch", "AXCaretBrowsingEnabled", "AXRelativeFrame", "AXFocusableAncestor", "AXEditableAncestor", "AXHighestEditableAncestor", "AXDOMClassList", "AXAccessKey", "AXElementBusy", "AXVisited", "AXBlockQuoteLevel", "AXKeyShortcutsValue"]
guard let at = get(app, "AXFocusedUIElement") else { print("nothing has the focus"); exit(0) }
var x: AXUIElement? = (at as! AXUIElement), k = 0
while let y = x, k < 6 {
    var names: CFArray?; AXUIElementCopyAttributeNames(y, &names); let all = (names as? [String] ?? []).filter { !dull.contains($0) }.sorted()
    let said = all.compactMap { n in get(y, n).map { (n, say($0)) } }.filter { !["", "0", "[0]"].contains($0.1) || ["AXValue", "AXExpanded", "AXSelected", "AXDisclosing"].contains($0.0) }
    print((k == 0 ? "FOCUS " : String(repeating: "in ", count: k)) + said.map { "\($0.0.dropFirst(2))=\($0.1)" }.joined(separator: " | "))
    if text(y, "AXRole") == "AXWindow" { break }
    x = get(y, "AXParent").map { $0 as! AXUIElement }; k += 1
}
