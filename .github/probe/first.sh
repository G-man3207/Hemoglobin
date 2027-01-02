#!/bin/bash
. .github/mac-tools.sh; set +u
P=.github/probe; swiftc -o /tmp/things .github/mac-things.swift 2>&1 | grep error; swiftc -o /tmp/wins $P/wins.swift 2>&1 | grep error
cp $P/first.html site/; make_app; A=$PWD/out/Hemoglobin.app; rm -rf "$HOME/Library/Application Support/hemo"
go() { hands key 37 cmd wait 300 type "$1" key 36 wait ${2:-1500}; }
now() { sleep 0.35; events "get name of window 1 of $US" | sed 's/ — Hemoglobin//'; }
good=0; all=0
says() { local n; n=$(now); all=$((all + 1)); if grep -qE -- "$2" <<< "$n"; then good=$((good + 1)); echo "  ok    $1"; else echo "  WRONG $1: “${n}”, without $2"; fi; }
open $A; sleep 5; events "set position of window 1 of $US to {25, 40}"; events "set size of window 1 of $US to {973, 653}"; sleep 1; go http://127.0.0.1:8765/first.html
echo '--- Keys on a page'
hands click $(at 800 400) wait 300 key 49 wait 500; says 'Space goes down by a page' 'at [45][0-9][0-9] '; hands key 49 shift wait 500; says 'Shift+Space goes back' 'at 0 '
hands key 125 cmd wait 500; says 'Command+Down goes to the end' 'at 5[0-9][0-9][0-9] '; hands key 126 cmd wait 500; says 'Command+Up goes to the top' 'at 0 '; hands key 119 wait 500; says 'End (fn+Right) goes to the end' 'at 5[0-9][0-9][0-9] '; hands key 115 wait 500; says 'Home (fn+Left) goes to the top' 'at 0 '
hands key 121 wait 500; says 'Page Down' 'at [45][0-9][0-9] '; hands key 116 wait 500; says 'Page Up' 'at 0 '; hands key 125 alt wait 500; says 'Option+Down goes down by a page' 'at [3-5][0-9][0-9] '; hands key 126 alt wait 500; says 'Option+Up goes back' 'at 0 '
echo '--- Keys in a text'
hands click $(at 300 140) wait 200 key 126 cmd wait 200; says 'Command+Up goes to the beginning of the text' ' t 0-0( |$)'; hands key 124 alt wait 150; says 'Option+Right goes behind a word' ' t 5-5( |$)'; hands key 124 alt shift wait 150; says 'with Shift it selects' ' t 5-10( |$)'; hands key 124 cmd wait 150; says 'Command+Right goes to the end of the line' ' t 19-19( |$)'
hands key 123 cmd shift wait 150; says 'Command+Shift+Left selects to its beginning' ' t 0-19( |$)'; hands key 125 cmd wait 150; says 'Command+Down goes to the end of the text' ' t 51-51( |$)'; hands key 125 alt wait 150 key 126 alt wait 150; says 'Option+Up goes to the beginning of the paragraph' ' t 41-41( |$)'; hands key 126 alt wait 200; says 'and then to the one before' ' t 20-20( |$)'; hands key 125 alt wait 200; says 'Option+Down goes to its end' ' t 40-40( |$)'; hands key 125 alt wait 200; says 'and then to the end of the next one' ' t 51-51( |$)'; hands key 125 cmd wait 100 key 126 wait 100 key 125 wait 150
hands key 14 ctrl wait 150; says 'Control+E: end of the line' ' t 51-51( |$)'; hands key 0 ctrl wait 150; says 'Control+A: its beginning' ' t 41-41( |$)'; hands key 3 ctrl wait 150; says 'Control+F: one on' ' t 42-42( |$)'; hands key 11 ctrl wait 150; says 'Control+B: one back' ' t 41-41( |$)'; hands key 35 ctrl wait 150; says 'Control+P: a line up' ' t 20-20( |$)'; hands key 45 ctrl wait 150; says 'Control+N: a line down' ' t 41-41( |$)'
hands key 40 ctrl wait 200; says 'Control+K: takes the rest of the line away' '\[first line of words↩second line of words↩\]'; hands key 16 ctrl wait 200; says 'Control+Y: and brings it back' '↩third line\]'; hands key 0 ctrl wait 150 key 2 ctrl wait 200; says 'Control+D: deletes the next letter' '↩hird line\]'; hands key 4 ctrl wait 200; says 'Control+H: deletes the one before' 'words' ; hands key 6 cmd wait 200 key 6 cmd wait 300; says 'Command+Z twice' '↩third line\]'
hands key 126 cmd wait 100 key 3 ctrl wait 100 key 17 ctrl wait 200; says 'Control+T: changes two letters' '\[ifrst line'; hands key 6 cmd wait 300; says 'and back' '\[first line'; hands key 126 cmd wait 100 key 3 ctrl wait 100 key 31 ctrl wait 200; says 'Control+O: a new line behind the caret' '\[f↩irst line.* t 1-1( |$)'; hands key 6 cmd wait 300
hands key 125 cmd wait 100 key 51 alt wait 200; says 'Option+Backspace deletes a word' '↩third \]'; hands key 51 cmd wait 200; says 'Command+Backspace deletes to the beginning of the line' 'words↩\]'; hands key 6 cmd wait 200 key 6 cmd wait 300; says 'and back' 'third line\]'; hands key 126 cmd wait 100 key 117 alt wait 200; says 'Option+Delete deletes the next word' '\[ line of words'; hands key 6 cmd wait 300 key 6 cmd shift wait 300; says 'Command+Shift+Z does it again' '\[ line of words'; hands key 6 cmd wait 200
echo '--- The mouse in a text'
hands click $(at 55 116) 2 wait 300; says 'two clicks select a word' ' t 0-5( |$)'; hands click $(at 55 116) 3 wait 300; says 'three the paragraph' ' t 0-(19|20)( |$)'; hands click $(at 55 116) wait 200 press $(at 150 116) shift wait 300; says 'a click with Shift selects up to there' ' t [0-9]+-1[0-9]( |$)'
hands click $(at 55 116) 2 wait 300; hands down $(at 50 116) wait 300 drag $(at 60 116) wait 100 drag $(at 300 164) wait 300 up $(at 300 164) wait 600; says 'what is selected goes elsewhere with the mouse' '\[ line of words↩.*first'; hands key 6 cmd wait 400
echo '--- The address bar, tabs and links'
tabs() { events "tell $US to get name of every menu item of menu 1 of menu bar item \"Window\" of menu bar 1" | tr ',' '\n' | sed -n '/New Window/,/Bring All/p' | grep -c 'Second\|^ at \|Hemoglobin\|New tab'; }
echo "  tabs: $(tabs)"; hands key 37 cmd wait 300 type '127.0.0.1:8765/second.html' key 36 cmd wait 1500; echo "  Command+Enter in the address bar: $(tabs) tabs, in front $(now | cut -c1-30)"; hands key 13 cmd wait 700
hands press $(at 80 390) cmd wait 900; t=$(now); echo "  a link with Command: ${t:0:30}, $(tabs) tabs"; hands press $(at 80 390) cmd shift wait 1200; says 'a link with Command and Shift comes to the front' '^Second'; hands key 13 cmd wait 600; hands press $(at 80 390) shift wait 2500; echo "  a link with Shift: $(events "count windows of $US") windows, $(tabs) tabs, in front $(now | cut -c1-30)"; shot 'shift-click'; [ "$(events "count windows of $US")" = 2 ] && hands key 13 cmd shift wait 900; go http://127.0.0.1:8765/first.html; echo "  the window is at $(place)"; hands press $(at 80 390) alt wait 1500; ls ~/Downloads | tr '\n' ' '; echo ' in Downloads after a link with Option'
echo '--- Find'
printf 'second' | pbcopy -pboard find; hands key 3 cmd wait 700; shot 'find-from-others'; hands key 53 wait 300; hands click $(at 300 116) 2 wait 200 key 14 cmd wait 400; echo "  Command+E puts “$(pbpaste -pboard find)” among what all programs look for"
echo '--- Saving and printing'
hands key 1 cmd wait 2500; shot 'save'; wins=$(/tmp/wins); echo "$wins" | cut -c1-200; hands key 53 wait 800; hands key 35 cmd wait 3500; shot 'print'; hands key 53 wait 500; now | cut -c1-80
echo '--- Files and links from elsewhere'
printf '<?xml version="1.0" encoding="UTF-8"?><!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd"><plist version="1.0"><dict><key>URL</key><string>http://127.0.0.1:8765/second.html</string></dict></plist>' > /tmp/place.webloc
for f in "$PWD/site/second.html" /tmp/place.webloc; do hands key 17 cmd wait 500; open -a $A "$f"; sleep 2.5; echo "  open -a with $(basename $f): $(now)"; done; shot 'webloc'
cp /usr/share/cups/data/*.pdf /tmp/one.pdf 2>/dev/null || cupsfilter site/second.html > /tmp/one.pdf 2>/dev/null; ls -la /tmp/one.pdf; open -a $A /tmp/one.pdf; sleep 3; echo "  a PDF: $(now)"; shot 'pdf'
echo '--- The password field'; go http://127.0.0.1:8765/first.html; hands click $(at 100 350) wait 500; ioreg -l -w 0 | grep -o 'kCGSSessionSecureInputPID"=[0-9]*' | head -1 | sed 's/^/  the system says: /'; echo "  that is $(ps -p $(ioreg -l -w 0 | grep -o 'kCGSSessionSecureInputPID"=[0-9]*' | head -1 | cut -d= -f2) -o command= 2>/dev/null || echo nobody)"
echo '--- The proxy of the system'
python3 - > /tmp/proxy.txt 2>&1 <<'PY' &
import http.server, socketserver
class P(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        body = b'<!doctype html><title>By the proxy</title><h1>By the proxy</h1>'
        self.send_response(200); self.send_header('content-type', 'text/html'); self.send_header('content-length', str(len(body))); self.end_headers(); self.wfile.write(body)
    def do_CONNECT(self): self.send_error(502)
socketserver.ThreadingTCPServer.allow_reuse_address = True
socketserver.ThreadingTCPServer(('127.0.0.1', 8899), P).serve_forever()
PY
proxy=$!; sleep 1; net=$(networksetup -listallnetworkservices | sed -n 2p); sudo networksetup -setwebproxy "$net" 127.0.0.1 8899; sleep 2; scutil --proxy | tr '\n' ' '; echo; go http://neverssl.example/ 2500; says 'a website goes through the proxy that is set in System Settings' 'By the proxy'
hands key 12 cmd wait 2500; open $A; sleep 5; go http://neverssl.example/ 2500; says 'and after a new start' 'By the proxy'; sudo networksetup -setwebproxystate "$net" off; kill $proxy
echo '--- The usual browser'; hands key 43 cmd wait 1500; shot 'settings'; hands key 53 wait 300
echo '--- Hidden for two minutes, while something plays'
python3 -c '
import math, struct, wave
with wave.open("site/song.wav", "wb") as w:
    w.setparams((1, 2, 8000, 0, "NONE", "")); w.writeframes(b"".join(struct.pack("<h", int(2000 * math.sin(i / 8))) for i in range(8000 * 300)))'
echo '<!doctype html><title>Song</title><button onclick="a.play()">Play</button><audio id=a src=song.wav></audio><script>const from = Date.now(); let n = 0; setInterval(() => { n++; document.title = `${a.currentTime.toFixed(0)} s of it, ${Math.round((Date.now() - from) / 1000)} s here, ${n} turns` }, 1000)</script>' > site/song.html
go http://127.0.0.1:8765/song.html; /tmp/things press AXButton Play | tail -1; hands key 4 cmd wait 1000; sleep 100; events "get name of window 1 of $US" | cut -c1-100; events "set visible of $US to true"; events "set frontmost of $US to true"; sleep 1.5; echo "  after it: $(now)"
echo "IN ALL $good of $all are right"; hands key 12 cmd wait 2500; echo "so many are left: $(pgrep hemo | wc -l)"; ls ~/Library/Logs/DiagnosticReports 2>/dev/null | grep -i hemo; rm -rf out/Hemoglobin.app; true
