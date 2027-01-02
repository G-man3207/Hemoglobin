import Cocoa
class V: NSView {
    override var acceptsFirstResponder: Bool { true }
    override func swipe(with e: NSEvent) { print("  swipe \(e.deltaX) \(e.deltaY) phase \(e.phase.rawValue)"); fflush(stdout) }
    override func magnify(with e: NSEvent) { print("  magnify \(e.magnification)"); fflush(stdout) }
}
let app = NSApplication.shared; app.setActivationPolicy(.regular)
let w = NSWindow(contentRect: NSRect(x: 200, y: 200, width: 400, height: 300), styleMask: [.titled], backing: .buffered, defer: false)
w.contentView = V(); w.makeKeyAndOrderFront(nil); app.activate(ignoringOtherApps: true)
NSEvent.addLocalMonitorForEvents(matching: .any) { e in if [29, 30, 31, 18, 19, 20].contains(e.type.rawValue) { print("  event \(e.type.rawValue)"); fflush(stdout) }; return e }
app.run()
