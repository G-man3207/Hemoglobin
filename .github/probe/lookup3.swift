import Cocoa
setvbuf(stdout, nil, _IOLBF, 0)
let has = Set(CommandLine.arguments.dropFirst())
class Thing: NSObject { override func isAccessibilityElement() -> Bool { true } }
let thing = Thing()
class View: NSView, NSTextInputClient {
    override var acceptsFirstResponder: Bool { true }
    override var mouseDownCanMoveWindow: Bool { !has.contains("stays") }
    override var isOpaque: Bool { has.contains("opaque") }
    override func acceptsFirstMouse(for e: NSEvent?) -> Bool { has.contains("first") }
    override func performKeyEquivalent(with e: NSEvent) -> Bool { has.contains("keys") }
    override func isAccessibilityElement() -> Bool { has.contains("ax") ? false : super.isAccessibilityElement() }
    override func accessibilityChildren() -> [Any]? { has.contains("ax") ? [thing] : super.accessibilityChildren() }
    override func accessibilityHitTest(_ p: NSPoint) -> Any? { has.contains("ax") ? thing : super.accessibilityHitTest(p) }
    override var accessibilityFocusedUIElement: Any? { has.contains("ax") ? thing : super.accessibilityFocusedUIElement }
    override func keyDown(with e: NSEvent) { if has.contains("interpret") { interpretKeyEvents([e]) } else { _ = inputContext?.handleEvent(e) } }
    override func quickLook(with e: NSEvent) { print("QUICKLOOK") }
    func insertText(_ s: Any, replacementRange r: NSRange) {}
    override func doCommand(by s: Selector) {}
    func setMarkedText(_ s: Any, selectedRange: NSRange, replacementRange: NSRange) {}
    func unmarkText() {}
    func selectedRange() -> NSRange { print("selectedRange"); return NSRange(location: 1000, length: 0) }
    func markedRange() -> NSRange { NSRange(location: NSNotFound, length: 0) }
    func hasMarkedText() -> Bool { false }
    func attributedSubstring(forProposedRange r: NSRange, actualRange a: NSRangePointer?) -> NSAttributedString? { nil }
    func validAttributesForMarkedText() -> [NSAttributedString.Key] { [] }
    func firstRect(forCharacterRange r: NSRange, actualRange a: NSRangePointer?) -> NSRect { window!.convertToScreen(NSRect(x: 20, y: 200, width: 10, height: 24)) }
    func characterIndex(for p: NSPoint) -> Int { NSNotFound }
}
let app = NSApplication.shared
app.setActivationPolicy(.regular)
var style: NSWindow.StyleMask = [.titled]
if has.contains("full") { style = [.titled, .closable, .miniaturizable, .resizable, .fullSizeContentView] }
let w = NSWindow(contentRect: NSRect(x: 100, y: 200, width: 500, height: 400), styleMask: style, backing: .buffered, defer: false)
if has.contains("full") { w.titleVisibility = .hidden; w.titlebarAppearsTransparent = true; w.titlebarSeparatorStyle = .none }
if has.contains("toolbar") { w.toolbar = NSToolbar(identifier: "x"); w.toolbarStyle = .unifiedCompact }
var type: NSView.Type = View.self
if has.contains("class") {
    let c: AnyClass = objc_allocateClassPair(NSView.self, "Made", 0)!
    class_addProtocol(c, objc_getProtocol("NSTextInputClient")!)
    let look: @convention(block) (AnyObject, NSEvent) -> Void = { _, _ in print("QUICKLOOK") }
    class_addMethod(c, NSSelectorFromString("quickLookWithEvent:"), imp_implementationWithBlock(look), "v@:@")
    let yes: @convention(block) (AnyObject) -> Bool = { _ in true }
    class_addMethod(c, NSSelectorFromString("acceptsFirstResponder"), imp_implementationWithBlock(yes), "B@:")
    objc_registerClassPair(c); type = c as! NSView.Type
}
let v = type.init(frame: w.contentLayoutRect)
if has.contains("layer") { let l = CALayer(); l.isOpaque = true; v.layer = l; v.wantsLayer = true; v.layerContentsRedrawPolicy = .never }
if has.contains("area") { v.addTrackingArea(NSTrackingArea(rect: v.bounds, options: [.mouseEnteredAndExited, .mouseMoved, .activeAlways, .inVisibleRect], owner: v)) }
w.contentView = v; w.makeFirstResponder(v); w.makeKeyAndOrderFront(nil)
app.activate(ignoringOtherApps: true)
DispatchQueue.main.asyncAfter(deadline: .now() + 4) { exit(0) }
app.run()
