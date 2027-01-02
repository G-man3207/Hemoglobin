import Cocoa
let look = unsafeBitCast(dlsym(UnsafeMutableRawPointer(bitPattern: -2), "CGCursorIsVisible"), to: (@convention(c) () -> Int32).self)
setvbuf(stdout, nil, _IOLBF, 0)
let has = Set(CommandLine.arguments.dropFirst())
var keys = 0
class View: NSView {
    override var acceptsFirstResponder: Bool { true }
    override func keyDown(with e: NSEvent) { keys += 1; if has.contains("each") || has.contains("once") && keys == 1 { NSCursor.setHiddenUntilMouseMoves(true) }; print("key, visible: \(look())") }
    override func mouseMoved(with e: NSEvent) { if has.contains("set") { NSCursor.iBeam.set() }; print("moved, visible: \(look())") }
    override func quickLook(with e: NSEvent) { print("QUICKLOOK") }
}
let app = NSApplication.shared
app.setActivationPolicy(.regular)
let w = NSWindow(contentRect: NSRect(x: 100, y: 200, width: 500, height: 400), styleMask: [.titled], backing: .buffered, defer: false)
let v = View(frame: w.contentLayoutRect)
v.addTrackingArea(NSTrackingArea(rect: v.bounds, options: [.mouseEnteredAndExited, .mouseMoved, .activeAlways, .inVisibleRect], owner: v))
w.contentView = v; w.makeFirstResponder(v); w.makeKeyAndOrderFront(nil)
app.activate(ignoringOtherApps: true)
Timer.scheduledTimer(withTimeInterval: 0.4, repeats: true) { _ in print("  visible: \(look())") }
DispatchQueue.main.asyncAfter(deadline: .now() + 7) { exit(0) }
app.run()
