#!/bin/bash
. .github/mac-tools.sh
OLD=${OLD:-0.4.0}; A=~/Applications/Hemoglobin.app
swiftc -o /tmp/things .github/mac-things.swift 2>&1 | grep error
cat > site/keep.html <<'PAGE'
<!doctype html><title>keep</title><body style="margin: 0; font: 40px/100px system-ui"><script>
const n = location.search.slice(1), had = `${document.cookie || 'no cookie'}, ${localStorage.kept ?? 'nothing'}`
document.cookie = `seen${n}=yes; max-age=999999`; localStorage.kept = (localStorage.kept ?? '') + n
for (let i = 0; i < 60; i++) document.write(`<div style="background: hsl(${i * 37 + n * 90} 60% 85%)">Page ${n}, part ${i}</div>`)
setInterval(() => document.title = `Page ${n}: ${had} at ${Math.round(scrollY)}`, 200)
</script>
PAGE
go() { hands key 37 cmd wait 300 type "$1" key 36 wait 1200; }
middle() { /tmp/things all AXButton "$1" | sed -n 's/.* at \([0-9]*\),\([0-9]*\) \([0-9]*\)x\([0-9]*\)$/\1 \2 \3 \4/p' | head -1 | awk '{ print int($1 + $3 / 2), int($2 + $4 / 2) }'; }
tabs() { echo "$1:"; for i in 18 19 20 21 23; do hands key $i cmd wait 900; echo "  $(title "tab $i")"; done; }
profile="$HOME/Library/Application Support/hemo/default"; rm -rf "$HOME/Library/Application Support/hemo" ~/Library/Caches/hemo; mkdir -p "$profile" ~/Applications
printf '%s\n' '[Favourites]' 'http://127.0.0.1:8765/keep.html?8 Favourite' '[Pinned]' 'http://127.0.0.1:8765/keep.html?9 Pinned one' '[Bookmarks]' 'http://127.0.0.1:8765/keep.html?7 A bookmark' > "$profile/bookmarks"
if [ -n "${TRIAL:-}" ]; then rm -rf $A; ditto -xk $TRIAL ~/Applications; $A/Contents/MacOS/hemo --version; elif [ -n "${OWN:-}" ]; then make_app; rm -rf $A; ditto out/Hemoglobin.app $A; $A/Contents/MacOS/hemo --version; else curl -fsSL -o /tmp/old.zip https://github.com/G-man3207/Hemoglobin/releases/download/v$OLD/Hemoglobin-macos-arm64.zip && rm -rf $A && ditto -xk /tmp/old.zip ~/Applications && $A/Contents/MacOS/hemo --version; fi
open $A; sleep 5; go 'http://127.0.0.1:8765/keep.html?1'; for i in 2 3 4; do hands key 17 cmd wait 500; go "http://127.0.0.1:8765/keep.html?$i"; done
hands key 1 cmd shift wait 1500 key 19 cmd wait 600 move 600 500 wheel 0 -400 wheel 0 -400 wheel 0 -400 wait 800; shot 'old'; tabs "with $OLD"
hands key 19 cmd wait 800; title 'the second one is in front'; events "click menu item \"About Hemoglobin\" of menu 1 of menu bar item \"Hemoglobin\" of menu bar 1 of $US" | head -c 100; echo; sleep 2; for i in $(seq 15); do m=$(middle 'Update to'); [ -n "$m" ] && break; sleep 2; done; echo "Update is at $m"; shot 'old-update'
[ -n "$m" ] || { ps -axo pid,command | grep '[h]emo' | cut -c1-150 | head; exit 1; }
hands click $m wait 6000; echo "what VoiceOver hears of the button now:"; osascript -l JavaScript -e 'ObjC.import("AppKit"); $.NSWorkspace.sharedWorkspace.runningApplications.js.filter(a => /hemo/i.test(ObjC.unwrap(a.executableURL ? a.executableURL.path : "") + ObjC.unwrap(a.localizedName))).map(a => a.processIdentifier + " " + a.activationPolicy + " " + a.active + " " + ObjC.unwrap(a.executableURL.path)).join("\n")'; ps -axo pid,ppid,command | grep "[h]emo" | cut -c1-130; /tmp/things tree 12 | grep AXButton | grep -i 'updat\|restart\|way\|0\.4' | head -5; /tmp/things all AXButton 'Restart' | head -3; /tmp/things tree 40 | grep -i -A9 'dialog' | head -14; shot 'old-restart'
hands click $m wait 7000
echo "now it is $($A/Contents/MacOS/hemo --version), and what runs: $(ps -axo command | grep -c '[h]emo --page') pages"; title 'in front'; shot 'new'; hands key 18 cmd wait 500; shot 'new-first-tab'; tabs 'with the new one'; shot 'new-after-tabs'
cat "$profile/bookmarks"; hands key 12 cmd wait 3000; open $A; sleep 5; title 'started once more'; shot 'new-again'; hands key 12 cmd wait 2500; echo "so many are left: $(pgrep hemo | wc -l)"
ls ~/Library/Logs/DiagnosticReports 2>/dev/null | grep -i hemo; rm -rf $A "$HOME/Library/Application Support/hemo" ~/Library/Caches/hemo
