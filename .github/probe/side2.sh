#!/bin/bash
. .github/mac-tools.sh; set +u
P=.github/probe; swiftc -o /tmp/walk $P/walk.swift 2>&1 | grep error; swiftc -o /tmp/things .github/mac-things.swift 2>&1 | grep error
go() { hands key 37 cmd wait 300 type "$1" key 36 wait ${2:-1800}; }
sudo log config --mode "level:debug,persist:debug" --subsystem com.apple.AppKit 2>&1 | head -2
make_app; rm -rf "$HOME/Library/Application Support/hemo"; open out/Hemoglobin.app; sleep 5; events "set position of window 1 of $US to {25, 40}"; events "set size of window 1 of $US to {973, 653}"; sleep 1; go http://127.0.0.1:8765/second.html
/tmp/walk children; hands key 1 cmd shift wait 1200 key 1 cmd shift wait 1500; start=$(date '+%Y-%m-%d %H:%M:%S'); /tmp/walk children; pid=$(pgrep -f 'hemo --cocoa'); sleep 2
sudo log show --start "$start" --info --debug --style compact --predicate "processID == $pid" 2>/dev/null | grep -v 'CoreAnalytics\|SkyLight' | cut -c1-600 | grep -i 'exception\|accessib\|error\|fault\|\*\*\*\|AX' | head -40
echo '--- each attribute of the window'
cat > /tmp/attrs.swift <<'S'
import Cocoa
let pid = NSWorkspace.shared.runningApplications.last { $0.executableURL?.lastPathComponent == "hemo" && $0.activationPolicy == .regular }!.processIdentifier
let app = AXUIElementCreateApplication(pid)
var w: CFTypeRef?; print(AXUIElementCopyAttributeValue(app, "AXFocusedWindow" as CFString, &w).rawValue)
if w == nil { print("focused: none; main: \(AXUIElementCopyAttributeValue(app, "AXMainWindow" as CFString, &w).rawValue)") }
if w == nil { var all: CFTypeRef?; print("windows: \(AXUIElementCopyAttributeValue(app, "AXWindows" as CFString, &all).rawValue)"); w = (all as? [AXUIElement])?.first }
if let x = w { let win = x as! AXUIElement; var names: CFArray?; print("names: \(AXUIElementCopyAttributeNames(win, &names).rawValue)"); for n in names as? [String] ?? [] { var v: CFTypeRef?; let e = AXUIElementCopyAttributeValue(win, n as CFString, &v).rawValue; print("  \(n): \(e) \(String(describing: v).prefix(100))") } }
S
swiftc -o /tmp/attrs /tmp/attrs.swift 2>&1 | grep error; /tmp/attrs
hands key 12 cmd wait 2500; rm -rf out/Hemoglobin.app; true
