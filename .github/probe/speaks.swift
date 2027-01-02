import Cocoa
setvbuf(stdout, nil, _IOLBF, 0)
let pid = NSWorkspace.shared.runningApplications.last { $0.executableURL?.lastPathComponent == "hemo" && $0.activationPolicy == .regular }?.processIdentifier ?? 0
let app = AXUIElementCreateApplication(pid); AXUIElementSetMessagingTimeout(app, 10)
func get(_ x: AXUIElement, _ name: String) -> CFTypeRef? { var out: CFTypeRef?; return AXUIElementCopyAttributeValue(x, name as CFString, &out) == .success ? out : nil }
func inside(_ x: AXUIElement) -> [AXUIElement] { get(x, "AXChildren") as? [AXUIElement] ?? [] }
func find(_ x: AXUIElement, _ title: String, _ deep: Int) -> AXUIElement? { for y in inside(x) { if get(y, "AXTitle") as? String == title { return y }; if deep > 0, let z = find(y, title, deep - 1) { return z } }; return nil }
guard let bar = get(app, "AXMenuBar"), let edit = find(bar as! AXUIElement, "Edit", 0), let speech = find(edit, "Speech", 1), let start = find(speech, CommandLine.arguments[1], 1), let stop = find(speech, "Stop Speaking", 1) else { print("  no such entry"); exit(1) }
let t = Date(); func ms() -> Int { Int(Date().timeIntervalSince(t) * 1000) }
func speaks() -> Bool { get(stop, "AXEnabled") as? Bool ?? false }
let e = AXUIElementPerformAction(start, "AXPress" as CFString); let pressed = ms(); var began = -1, ended = -1
while ms() < Int((CommandLine.arguments.count > 2 ? Double(CommandLine.arguments[2])! : 20) * 1000) { let on = speaks(); if on && began < 0 { began = ms() }; if !on && began >= 0 { ended = ms(); break }; usleep(20_000) }
print("  pressed (\(e.rawValue)) for \(pressed) ms, speaks from \(began) ms on, until \(ended)")
