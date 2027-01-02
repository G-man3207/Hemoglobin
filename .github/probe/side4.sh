#!/bin/bash
. .github/mac-tools.sh; set +u
P=.github/probe; swiftc -o /tmp/walk $P/walk.swift 2>&1 | grep error
go() { hands key 37 cmd wait 300 type "$1" key 36 wait ${2:-1800}; }
make_app; rm -rf "$HOME/Library/Application Support/hemo"; open out/Hemoglobin.app; sleep 5; events "set position of window 1 of $US to {25, 40}"; events "set size of window 1 of $US to {973, 653}"; sleep 1; go http://127.0.0.1:8765/second.html
/tmp/walk children; pid=$(pgrep -f 'hemo --cocoa' | head -1)
cat > /tmp/look.lldb <<'L'
expr -l objc -O -- (id)[(id)[(id)[(id)[(Class)NSClassFromString(@"NSApplication") sharedApplication] mainWindow] contentView] accessibilityChildren]
expr -l objc -O -- (id)[(id)[(id)[(id)[(id)[(id)[(Class)NSClassFromString(@"NSApplication") sharedApplication] mainWindow] contentView] accessibilityChildren] firstObject] accessibilityAttributeValue:@"AXRole"]
expr -l objc -O -- (id)[(id)[(id)[(id)[(id)[(id)[(Class)NSClassFromString(@"NSApplication") sharedApplication] mainWindow] contentView] accessibilityChildren] lastObject] accessibilityAttributeValue:@"AXRole"]
expr -l objc -O -- (id)[(id)[(id)[(id)[(id)[(id)[(Class)NSClassFromString(@"NSApplication") sharedApplication] mainWindow] contentView] accessibilityChildren] lastObject] accessibilityAttributeValue:@"AXParent"]
expr -l objc -O -- (id)[(id)[(id)[(id)[(id)[(id)[(Class)NSClassFromString(@"NSApplication") sharedApplication] mainWindow] contentView] accessibilityChildren] lastObject] accessibilityAttributeValue:@"AXPosition"]
expr -l objc -O -- (id)[(id)[(id)[(id)[(id)[(id)[(Class)NSClassFromString(@"NSApplication") sharedApplication] mainWindow] contentView] accessibilityChildren] lastObject] accessibilityAttributeValue:@"AXSize"]
expr -l objc -O -- (id)[(id)[(id)[(id)[(id)[(id)[(Class)NSClassFromString(@"NSApplication") sharedApplication] mainWindow] contentView] accessibilityChildren] lastObject] accessibilityAttributeNames]
expr -l objc -O -- (id)[(id)[(id)[(Class)NSClassFromString(@"NSApplication") sharedApplication] mainWindow] accessibilityChildren]
expr -l objc -O -- (id)[(id)[(id)[(Class)NSClassFromString(@"NSApplication") sharedApplication] mainWindow] accessibilityAttributeValue:@"AXChildren"]
expr -l objc -O -- (id)[(id)[(id)[(id)[(id)[(id)[(id)[(Class)NSClassFromString(@"NSApplication") sharedApplication] mainWindow] standardWindowButton:0] superview] superview] superview] subviews]
expr -l objc -O -- (id)[(id)[(id)[(Class)NSClassFromString(@"NSApplication") sharedApplication] mainWindow] toolbar]
detach
quit
L
look() { echo "--- $1"; sudo lldb -p $pid --batch -s /tmp/look.lldb 2>&1 | sed -n '/Executing commands/,$p' | cut -c1-900 | grep -v '^$\|^(lldb) expr'; }
look 'on top'; /tmp/walk children; hands key 1 cmd shift wait 1200 key 1 cmd shift wait 1500; /tmp/walk children; look 'away'
hands key 12 cmd wait 2500; rm -rf out/Hemoglobin.app; true
