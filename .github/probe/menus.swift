import Cocoa
let how = CommandLine.arguments[1]
class Pick: NSObject, NSMenuItemValidation { @objc func pick(_ x: Any?) { print("  picked \((x as? NSMenuItem)?.title ?? "")") }; func validateMenuItem(_ i: NSMenuItem) -> Bool { true } }
class V: NSView, NSTextInputClient {
    override var acceptsFirstResponder: Bool { true }
    func insertText(_ s: Any, replacementRange: NSRange) { print("  text came: \(s)"); fflush(stdout) }
    func setMarkedText(_ s: Any, selectedRange: NSRange, replacementRange: NSRange) {}
    func unmarkText() {}
    func selectedRange() -> NSRange { NSRange(location: 0, length: 0) }
    func markedRange() -> NSRange { NSRange(location: NSNotFound, length: 0) }
    func hasMarkedText() -> Bool { false }
    func attributedSubstring(forProposedRange r: NSRange, actualRange: NSRangePointer?) -> NSAttributedString? { nil }
    func validAttributesForMarkedText() -> [NSAttributedString.Key] { [] }
    func firstRect(forCharacterRange r: NSRange, actualRange: NSRangePointer?) -> NSRect { window!.convertToScreen(NSRect(x: 20, y: 20, width: 1, height: 16)) }
    func characterIndex(for p: NSPoint) -> Int { 0 }
    @objc func copy(_ x: Any?) {}; @objc func cut(_ x: Any?) {}; @objc func paste(_ x: Any?) {}
}
let app = NSApplication.shared; app.setActivationPolicy(.regular)
let pick = Pick(), bar = NSMenu()
func menu(_ name: String, _ all: [(String, String, String)]) { let m = NSMenu(title: name), i = NSMenuItem(); i.submenu = m; bar.addItem(i); for (t, s, k) in all { if t == "" { m.addItem(.separator()); continue }; let x = NSMenuItem(title: t, action: how == "own" && s != "orderFrontCharacterPalette:" ? #selector(Pick.pick(_:)) : NSSelectorFromString(s), keyEquivalent: k); if how == "own" && s != "orderFrontCharacterPalette:" { x.target = pick }; m.addItem(x) } }
menu("Test", [("Quit", "terminate:", "q")])
menu("Edit", [("Undo", "undo:", "z"), ("", "", ""), ("Cut", "cut:", "x"), ("Copy", "copy:", "c"), ("Paste", "paste:", "v"), ("Select All", "selectAll:", "a")] + (how == "own" ? [("Emoji & Symbols", "orderFrontCharacterPalette:", " ")] : []))
app.mainMenu = bar
let w = NSWindow(contentRect: NSRect(x: 300, y: 300, width: 400, height: 200), styleMask: [.titled], backing: .buffered, defer: false)
w.contentView = how == "text" ? NSTextField(string: "") : V()
w.makeKeyAndOrderFront(nil); w.makeFirstResponder(w.contentView); app.activate(ignoringOtherApps: true)
func tell(_ m: NSMenu, _ deep: String) { for i in m.items { print("\(deep)\(i.isSeparatorItem ? "—" : i.title) \(i.action.map { NSStringFromSelector($0) } ?? "") \(i.target.map { String(describing: type(of: $0)) } ?? "") \(i.isEnabled ? "" : "grey")"); if let s = i.submenu { tell(s, deep + "    ") } } }
DispatchQueue.main.asyncAfter(deadline: .now() + 3) { let m = bar.items[1].submenu!; m.update(); print(" \(how):"); tell(m, "  "); fflush(stdout); exit(0) }
app.run()
