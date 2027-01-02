import AppKit
let dark = CommandLine.arguments.contains("dark")
let words = ["Home Recent Starred Network Trash Documents Reports Letters New Folder Properties Open in Terminal Select All Paste", "General Appearance Wi-Fi Bluetooth About Software Update Storage Applications Desktop Downloads AirDrop Recents New Finder Window Get Info", "System Display Sound Notifications Bluetooth & devices Network & internet This PC Gallery Pictures Sort by View Refresh Cut Copy Rename"]
final class Lines: NSView { override var isFlipped: Bool { true } }
let app = NSApplication.shared; app.setActivationPolicy(.regular)
app.appearance = NSAppearance(named: dark ? .darkAqua : .aqua)
let high = NSScreen.screens[0].frame.height
let window = NSWindow(contentRect: NSRect(x: 100, y: high - 60 - 700, width: 1200, height: 700), styleMask: .borderless, backing: .buffered, defer: false)
window.backgroundColor = dark ? NSColor(srgbRed: 34 / 255, green: 34 / 255, blue: 34 / 255, alpha: 1) : .white
let view = Lines(frame: NSRect(x: 0, y: 0, width: 1200, height: 700)); window.contentView = view
var y: CGFloat = 10
for size in ["11", "12", "13", "14", "14.6667", "15", "16"] { for bold in [false, true] { for (i, text) in words.enumerated() where !bold || i == 0 {
    let label = NSTextField(labelWithString: "\(size)px \(text)")
    label.font = .systemFont(ofSize: CGFloat(Double(size)!), weight: bold ? .semibold : .regular); label.textColor = dark ? .white : .black
    label.sizeToFit(); label.setFrameOrigin(NSPoint(x: 8, y: y)); view.addSubview(label); y += 22 // a label has 2 points of room before its text
} } }
window.makeKeyAndOrderFront(nil); app.activate(ignoringOtherApps: true); app.run()
