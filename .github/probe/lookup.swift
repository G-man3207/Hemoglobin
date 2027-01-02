import Cocoa
setvbuf(stdout, nil, _IOLBF, 0)
class View: NSView, NSTextInputClient {
    let words = "Some wonderful text about tea" as NSString
    override var acceptsFirstResponder: Bool { true }
    override func performKeyEquivalent(with e: NSEvent) -> Bool { print("performKeyEquivalent \(e.charactersIgnoringModifiers ?? "")"); return false }
    override func keyDown(with e: NSEvent) { print("keyDown \(e.charactersIgnoringModifiers ?? "")") }
    override func quickLook(with e: NSEvent) { print("quickLook at \(e.locationInWindow)") }
    func insertText(_ s: Any, replacementRange r: NSRange) {}
    override func doCommand(by s: Selector) {}
    func setMarkedText(_ s: Any, selectedRange: NSRange, replacementRange: NSRange) {}
    func unmarkText() {}
    func selectedRange() -> NSRange { print("selectedRange"); return NSRange(location: 0, length: 0) }
    func markedRange() -> NSRange { print("markedRange"); return NSRange(location: NSNotFound, length: 0) }
    func hasMarkedText() -> Bool { false }
    func attributedSubstring(forProposedRange r: NSRange, actualRange a: NSRangePointer?) -> NSAttributedString? {
        print("attributedSubstring \(r)")
        let all = NSIntersectionRange(r, NSRange(location: 0, length: words.length)); a?.pointee = all
        return NSAttributedString(string: words.substring(with: all), attributes: [.font: NSFont.systemFont(ofSize: 20)])
    }
    func validAttributesForMarkedText() -> [NSAttributedString.Key] { [] }
    func firstRect(forCharacterRange r: NSRange, actualRange a: NSRangePointer?) -> NSRect { print("firstRect \(r)"); return window!.convertToScreen(NSRect(x: 20 + r.location * 10, y: 200, width: r.length * 10, height: 24)) }
    func characterIndex(for p: NSPoint) -> Int { print("characterIndex \(p)"); return CommandLine.arguments.count > 1 ? NSNotFound : 7 }
}
let app = NSApplication.shared
app.setActivationPolicy(.regular)
let w = NSWindow(contentRect: NSRect(x: 100, y: 200, width: 500, height: 400), styleMask: [.titled], backing: .buffered, defer: false)
let v = View(frame: w.contentLayoutRect); w.contentView = v; w.makeFirstResponder(v); w.makeKeyAndOrderFront(nil)
app.activate(ignoringOtherApps: true)
DispatchQueue.main.asyncAfter(deadline: .now() + 12) { exit(0) }
app.run()
