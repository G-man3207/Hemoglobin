#!/bin/bash
. .github/mac-tools.sh
P=.github/probe
swiftc -o /tmp/things .github/mac-things.swift 2>&1 | grep error; swiftc -o /tmp/press-in $P/press-in.swift 2>&1 | grep error
go() { hands key 37 cmd wait 300 type "$1" key 36 wait 1200; }
press() { /tmp/things press AXButton "$1" | tail -1; sleep ${2:-1}; }
opens() { events "click menu bar item \"$1\" of menu bar 1 of $US" > /dev/null & sleep ${3:-1.5}; shot "$2"; }
offers() { echo "$1: $(events "tell $US to get {name, enabled} of every menu item of menu 1 of menu bar item \"$1\" of menu bar 1")"; }
pick() { events "click menu item \"$2\" of menu 1 of menu bar item \"$1\" of menu bar 1 of $US" | head -c 160; echo; }
count() { echo "$1: $(events "count windows of $US") windows, $(events "get name of every window of $US")"; }
make_app
profile="$HOME/Library/Application Support/hemo/default"; mkdir -p "$profile"
printf '%s\n' '[Pinned]' 'http://127.0.0.1:8765/second.html Pinned one' '[Bookmarks]' 'http://127.0.0.1:8765/ Tasks at home' '[Bookmarks/Work]' 'http://127.0.0.1:8765/second.html Second at work' '[Bookmarks/Work/Old]' 'http://127.0.0.1:8765/cookie.html A cookie' '[Bookmarks]' 'http://127.0.0.1:8765/words.html Grüße, 日本語 & a name that is much longer than others are, and goes on for a while, so that somebody has to cut it' > "$profile/bookmarks"
echo '<!doctype html><title>Cookie</title><h1>Cookie</h1>' > site/cookie.html
echo '<!doctype html><title>Words</title><body style="margin: 20px; font: 20px/30px system-ui"><p id=p>Some wonderful text about tea</p><script>onload = () => getSelection().selectAllChildren(p)</script>' > site/words.html
echo '--- The menu bar'
open out/Hemoglobin.app; sleep 5; go http://127.0.0.1:8765/second.html; hands key 17 cmd wait 500; go http://127.0.0.1:8765/cookie.html; hands key 17 cmd wait 500; go http://127.0.0.1:8765/; hands key 13 cmd wait 700 key 17 cmd wait 500; go http://127.0.0.1:8765/words.html; title 'three tabs, one closed'
for menu in Hemoglobin History Bookmarks Window; do offers $menu; opens $menu "menu-$menu"; hands key 53 wait 400; done
echo "the folder Work: $(events "tell $US to get name of every menu item of menu 1 of menu item \"Work\" of menu 1 of menu bar item \"Bookmarks\" of menu bar 1")"
opens Bookmarks bookmarks-open; hands key 125 key 125 key 125 key 125 key 125 key 125 wait 400 key 124 wait 700; shot 'a-folder'; hands key 53 wait 300 key 53 wait 300 key 53 wait 300
opens Hemoglobin menu-app-services; hands key 125 key 125 key 125 key 124 wait 1500; shot services; hands key 53 wait 300 key 53 wait 300 key 53
echo "Services for the text that is selected: $(events "tell $US to get name of every menu item of menu 1 of menu item \"Services\" of menu 1 of menu bar item \"Hemoglobin\" of menu bar 1" | head -c 600)"
pick Window Cookie; title 'the tab from the menu Window'; opens Window 'menu-Window-again'; hands key 53 wait 300
pick Bookmarks 'Tasks at home'; sleep 1.5; title 'the bookmark from the menu'; pick History Tasks; sleep 2; title 'the tab that was closed, or the page'
hands key 43 cmd wait 1500; title 'after Command+,'; shot settings; /tmp/things all AXCheckBox '' 2>/dev/null | head -8; /tmp/things press AXRadioButton 'At the side' | tail -1; sleep 1.5; shot 'settings-side'; /tmp/things press AXRadioButton 'Above the page' | tail -1; sleep 1; shot 'settings-back'; /tmp/things press AXRadioButton Google | tail -1; sleep 1; shot 'settings-search'; hands key 53 wait 500
hands key 13 cmd shift wait 1500; count 'without a window'; for menu in History Bookmarks Window; do offers $menu; done; opens History 'menu-History-alone'; hands key 53 wait 300; pick Bookmarks 'Tasks at home'; sleep 4; count 'and a bookmark brings one'; hands key 43 cmd wait 1500; shot 'settings-new-window'; hands key 53 wait 500
go http://127.0.0.1:8765/words.html; sleep 1; hands move $(at 110 116) wait 300 key 2 cmd ctrl wait 3000; shot 'look-up'; hands key 53 wait 500
hands right $(at 110 116) wait 800; shot 'menu-of-a-word'; hands key 53 wait 400; hands click $(at 948 58) wait 800; shot 'our-menu'; hands key 53 wait 400
echo '--- What plays'
python3 -c '
import math, struct, wave, zlib
with wave.open("site/song.wav", "wb") as w:
    w.setparams((1, 2, 22050, 0, "NONE", "")); w.writeframes(b"".join(struct.pack("<h", int(2000 * math.sin(i / 8))) for i in range(22050 * 100)))
row = lambda y: b"\0" + b"".join(bytes((255 - y // 3, x // 3, 90)) for x in range(640))
part = lambda kind, data: struct.pack(">I", len(data)) + kind + data + struct.pack(">I", zlib.crc32(kind + data))
open("site/cover.png", "wb").write(b"\x89PNG\r\n\x1a\n" + part(b"IHDR", struct.pack(">2I5B", 640, 640, 8, 2, 0, 0, 0)) + part(b"IDAT", zlib.compress(b"".join(row(y) for y in range(640)))) + part(b"IEND", b""))'
cat > site/song.html <<'PAGE'
<!doctype html><title>Song</title><button onclick="a.play()">Play</button><audio id=a src=song.wav></audio>
<script>
const m = navigator.mediaSession
m.metadata = new MediaMetadata({ title: 'A long tone', artist: 'Ada', album: 'Tones', artwork: [{ src: 'cover.png', sizes: '640x640', type: 'image/png' }] })
setInterval(() => document.title = `${a.paused ? 'stands' : 'plays'} at ${a.currentTime.toFixed(1)} of ${a.duration.toFixed(0)}`, 200)
</script>
PAGE
go http://127.0.0.1:8765/song.html; press Play 3; title 'it plays'
old=; [ "$(sw_vers -productVersion | cut -d. -f1)" -lt 26 ] && old=1
/tmp/press-in ControlCenter 'now playing' nowplaying | grep -q ': 0' || hands click 778 14; sleep 2; shot 'now-playing'
cat > /tmp/slide.swift <<'S'
import Cocoa
let to = CommandLine.arguments.count > 1 ? Double(CommandLine.arguments[1]) : nil
func get(_ x: AXUIElement, _ name: String) -> CFTypeRef? { var out: CFTypeRef?; return AXUIElementCopyAttributeValue(x, name as CFString, &out) == .success ? out : nil }
func walk(_ x: AXUIElement, _ depth: Int) {
    let role = get(x, "AXRole") as? String ?? ""
    let said = ["AXTitle", "AXDescription", "AXIdentifier", "AXValueDescription"].map { get(x, $0) as? String ?? "" }.joined(separator: "|")
    if ["AXSlider", "AXImage", "AXStaticText", "AXButton"].contains(role) {
        var p = CGPoint.zero, s = CGSize.zero
        if let v = get(x, "AXPosition") { AXValueGetValue(v as! AXValue, .cgPoint, &p) }
        if let v = get(x, "AXSize") { AXValueGetValue(v as! AXValue, .cgSize, &s) }
        print("  \(role) \(said) = \(get(x, "AXValue").map { "\($0)".prefix(60) } ?? "") at \(Int(p.x)),\(Int(p.y)) \(Int(s.width))x\(Int(s.height))")
    }
    if depth < 14 { for k in get(x, "AXChildren") as? [AXUIElement] ?? [] { walk(k, depth + 1) } }
}
for a in NSWorkspace.shared.runningApplications where (a.bundleIdentifier ?? "").hasPrefix("com.apple.") && !["com.apple.finder", "com.apple.dock"].contains(a.bundleIdentifier) {
    let x = AXUIElementCreateApplication(a.processIdentifier); AXUIElementSetMessagingTimeout(x, 1)
    for w in get(x, "AXWindows") as? [AXUIElement] ?? [] { print(" \(a.bundleIdentifier ?? "")"); walk(w, 0) }
}
S
swiftc -o /tmp/slide /tmp/slide.swift 2>&1 | grep error; /tmp/slide | head -60 | tee /tmp/slides.txt
s=$(grep -E 'AXStaticText .*[0-9]:[0-9][0-9] at ' /tmp/slides.txt | sed 's/.* at \([0-9]*\),\([0-9]*\) \([0-9]*\)x\([0-9]*\)$/\1 \2 \3/' | sort -n | awk 'NR == 1 { x = $1; y = $2 } { e = $1 + $3 } END { if (NR > 1) print x, y - 5, e - x }'); echo "the line for the time: $s"
if [ -n "$s" ]; then read -r x y w <<< "$s"; hands move $((x + w / 5)) $y wait 200 down $((x + w / 5)) $y drag $((x + w / 2)) $y wait 200 drag $((x + w * 7 / 10)) $y wait 200 up $((x + w * 7 / 10)) $y wait 1500; shot 'moved'; fi
hands key 53 wait 500 key 53 wait 300; title 'after its slider went to seven tenths'
hands media 16 wait 1200; title 'after the key to pause'; hands media 16 wait 800; title 'and again'
echo '--- A whole screen'
hands key 13 cmd wait 600 key 12 cmd wait 2500
whole() {
  open out/Hemoglobin.app; sleep 4; go http://127.0.0.1:8765/second.html; hands key 17 cmd wait 500; go http://127.0.0.1:8765/cookie.html
  hands key 3 cmd ctrl wait 2500; title "$1: the second tab"; shot "$1"; hands move 500 60 move 500 6 move 500 1 move 500 0 wait 1500; shot "$1-bars"
  hands click 120 $2 wait 700; title 'the first tab, clicked where it is now'; shot "$1-clicked"; hands click 500 $(($2 + 40)) wait 700; shot "$1-address"; hands key 53
  hands move 500 400 wait 1500; shot "$1-after"; hands click 330 $3 wait 700; title 'the second tab, without them'; hands click 120 $3 wait 700; title 'and the first one again'
  hands key 3 cmd ctrl wait 2500; title 'back'; shot "$1-back"; place; hands key 12 cmd wait 2500
}
whole full $((old ? 42 : 48)) 18
defaults write NSGlobalDomain AppleMenuBarVisibleInFullscreen -bool true; whole always $((old ? 42 : 48)) $((old ? 42 : 48)); defaults delete NSGlobalDomain AppleMenuBarVisibleInFullscreen
ls ~/Library/Logs/DiagnosticReports 2>/dev/null | grep -i hemo; echo "so many are left: $(pgrep hemo | wc -l)"
rm -r out/Hemoglobin.app
