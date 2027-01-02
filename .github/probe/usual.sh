#!/bin/bash
. .github/mac-tools.sh
swiftc -o /tmp/things .github/mac-things.swift 2>&1 | grep error
rm -rf "$HOME/Library/Application Support/hemo" ~/Applications/Hemoglobin.app; make_app; mkdir -p ~/Applications; ditto out/Hemoglobin.app ~/Applications/Hemoglobin.app; rm -rf out/Hemoglobin.app; A=~/Applications/Hemoglobin.app
R=/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister; $R -f $A
cat > /tmp/usual.swift <<'W'
import Cocoa
for u in ["http://a.example/", "https://a.example/", "file:///tmp/x.html"] { print("  \(u): \(NSWorkspace.shared.urlForApplication(toOpen: URL(string: u)!)?.path ?? "nobody")") }
W
swiftc -o /tmp/usual /tmp/usual.swift 2>&1 | grep error; touch /tmp/x.html; echo 'before:'; /tmp/usual
tap() { local p; p=$(/tmp/things tree 40 | grep -E "\) (\S+ )?$1( / .*)? at [0-9]" | tail -1 | sed 's/.* at \([-0-9]*\),\([-0-9]*\) \([0-9]*\)x\([0-9]*\)$/\1 \2 \3 \4/' | awk '{ print int($1 + $3 / 2), int($2 + $4 / 2) }'); if [ -n "$p" ]; then hands click $p wait ${2:-900}; else echo "THERE IS NO “$1”"; fi; }
open $A; sleep 5; hands key 43 cmd wait 2000; shot 'settings'; tap 'Open links of other programs here' 1500; shot 'macos-asks'
for p in CoreServicesUIAgent UserNotificationCenter; do t=$(events "tell process \"$p\" to get {name of every window, value of every static text of window 1, name of every button of window 1}"); case "$t" in *rror*) ;; *) echo "  $p: $t" | cut -c1-400;; esac; done
echo "yes: $(events 'tell process "CoreServicesUIAgent" to click (first button of window 1 whose name begins with "Use")' | cut -c1-200)"; sleep 3; shot 'after-yes'; echo 'after yes:'; /tmp/usual; /tmp/things tree 40 | grep -i 'links' | cut -c1-160 | head -4
hands key 53 wait 400 key 43 cmd wait 2000; shot 'settings-again'; echo "still offered: $(/tmp/things tree 40 | grep -c 'Open links of other programs here')"; hands key 53 wait 300
hands key 17 cmd wait 500; osascript -e 'tell application "Finder" to activate'; sleep 1; open http://127.0.0.1:8765/second.html; sleep 3; title 'a link from another program'; shot 'a-link'
events "click menu item \"About Hemoglobin\" of menu 1 of menu bar item \"Hemoglobin\" of menu bar 1 of $US" | head -c 60; sleep 2; shot 'about'; hands key 53
echo 'Safari again, and a no'; cat > /tmp/safari.swift <<'W'
import Cocoa
let d = DispatchSemaphore(value: 0)
NSWorkspace.shared.setDefaultApplication(at: URL(fileURLWithPath: "/Applications/Safari.app"), toOpenURLsWithScheme: "http") { e in print("  \(e.map { "\($0)" } ?? "done")"); d.signal() }
_ = d.wait(timeout: .now() + 6)
W
swiftc -o /tmp/safari /tmp/safari.swift 2>&1 | grep error; (sleep 2; events 'tell process "CoreServicesUIAgent" to click (first button of window 1 whose name begins with "Use")' > /dev/null) & /tmp/safari; /tmp/usual; events "set frontmost of $US to true"; sleep 1
hands key 43 cmd wait 2000; tap 'Open links of other programs here' 1500; echo "no: $(events 'tell process "CoreServicesUIAgent" to click (first button of window 1 whose name begins with "Keep")' | cut -c1-200)"; sleep 2.5; shot 'after-no'; /tmp/usual
echo '--- After a week an empty tab offers it'; hands key 12 cmd wait 2500; echo $(($(date +%s) - 700000)) > "$HOME/Library/Application Support/hemo/default/usual"; open $A; sleep 6; shot 'offered'; /tmp/things tree 40 | grep -i 'links' | cut -c1-160 | head -4
hands key 12 cmd wait 2500; echo "so many are left: $(pgrep hemo | wc -l)"; ls ~/Library/Logs/DiagnosticReports 2>/dev/null | grep -i hemo
sudo log show --last 3m --style compact --predicate 'eventMessage CONTAINS "deny" AND eventMessage CONTAINS "hemo("' 2>/dev/null | sed 's/.*hemo([0-9]*) //' | sort | uniq -c | sort -rn | grep deny | cut -c1-200 | head -12; rm -rf $A; true
