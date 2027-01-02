import Cocoa
class Field: NSView, NSDraggingSource, NSFilePromiseProviderDelegate {
    let queue = OperationQueue()
    override func draw(_ r: NSRect) { NSColor.systemOrange.setFill(); r.fill() }
    override func acceptsFirstMouse(for e: NSEvent?) -> Bool { true }
    override func mouseDown(with e: NSEvent) {}
    override func mouseDragged(with e: NSEvent) {
        let i = NSDraggingItem(pasteboardWriter: NSFilePromiseProvider(fileType: "public.png", delegate: self))
        i.setDraggingFrame(NSRect(x: 20, y: 20, width: 40, height: 40), contents: NSImage(systemSymbolName: "photo", accessibilityDescription: nil))
        beginDraggingSession(with: [i], event: e, source: self)
    }
    func draggingSession(_ s: NSDraggingSession, sourceOperationMaskFor c: NSDraggingContext) -> NSDragOperation { .copy }
    func draggingSession(_ s: NSDraggingSession, endedAt p: NSPoint, operation: NSDragOperation) { print("  the drag ended with \(operation.rawValue)"); fflush(stdout) }
    func filePromiseProvider(_ p: NSFilePromiseProvider, fileNameForType t: String) -> String { "holiday.png" }
    func filePromiseProvider(_ p: NSFilePromiseProvider, writePromiseTo url: URL, completionHandler done: @escaping (Error?) -> Void) {
        do { try Data(base64Encoded: "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==")!.write(to: url); print("  written to \(url.path)"); done(nil) } catch { print("  not written to \(url.path): \(error)"); done(error) }
        fflush(stdout)
    }
    func operationQueue(for p: NSFilePromiseProvider) -> OperationQueue { queue }
}
let app = NSApplication.shared; app.setActivationPolicy(.regular)
let w = NSWindow(contentRect: NSRect(x: 820, y: 90, width: 160, height: 110), styleMask: [.titled], backing: .buffered, defer: false)
w.title = "Album"; w.contentView = Field(); w.level = .floating; w.orderFrontRegardless(); app.run()
