#!/bin/bash
. .github/mac-tools.sh; set +u
P=.github/probe; swiftc -o /tmp/things .github/mac-things.swift 2>&1 | grep error; make_app; A=$PWD/out/Hemoglobin.app; profile="$HOME/Library/Application Support/hemo/default"; rm -rf "$HOME/Library/Application Support/hemo"; F=~/Library/Safari/Bookmarks.plist
go() { hands key 37 cmd wait 300 type "$1" key 36 wait ${2:-1500}; }
now() { sleep 0.5; events "get name of window 1 of $US" | sed 's/ — Hemoglobin//'; }
on() { /tmp/things tree 60 > /tmp/tree.txt; read -r x y w h <<< "$(grep -F "$1" /tmp/tree.txt | tail -1 | sed 's/.* at \([0-9-]*\),\([0-9-]*\) \([0-9]*\)x\([0-9]*\)$/\1 \2 \3 \4/')"; [ -n "$h" ] && hands click $((x + w / 2)) $((y + h / 2)) wait ${2:-800} || { echo "nothing is called $1"; false; }; }
kept() { grep -c http "$profile/bookmarks" 2>/dev/null; cut -c1-110 "$profile/bookmarks" 2>/dev/null | sed 's/^/    /' | head -${1:-30}; }
echo '--- Safari has some'
for n in One Two Three; do echo "<title>Page $n & \"quoted\"</title><h1>$n" > site/$n.html; done
open -a Safari; sleep 8; hands key 53 wait 300; open -a Safari http://127.0.0.1:8765/One.html; sleep 4; events 'keystroke "d" using command down' > /dev/null; sleep 2; hands key 36 wait 1500
open -a Safari http://127.0.0.1:8765/Two.html; sleep 3; events 'keystroke "d" using {command down, shift down}' > /dev/null; sleep 1.5; osascript -e 'quit app "Safari"'; sleep 3
ls -la $F | cut -c1-120; echo "    in there: $(plutil -p $F | grep -c URLString)"
echo '--- an empty tab of somebody new, and the door is shut'
chmod 000 $F; head -c 6 $F 2>&1 | tail -1; open $A; sleep 6; shot 'offers'; grep -c . "$profile/bookmarks" 2>/dev/null; on 'from Safari' 2500; shot 'panel'; events "get name of every button of sheet 1 of window 1 of $US"
chmod 644 $F; hands key 36 wait 2500; shot 'brought'; now; kept
echo '--- once more, from the list, and nobody has to open anything now'
shot 'list'; on 'Import' 1000; shot 'menu'; on 'From Safari' 2500; shot 'again'; kept 0
echo '--- somebody changes their mind'
chmod 000 $F; on 'Import' 1000; on 'From Safari' 2500; hands key 53 wait 1500; shot 'cancelled'; events "count of sheets of window 1 of $US"; chmod 644 $F; hands key 53 wait 500
echo '--- the Dock'
cat > /tmp/slow.py <<'W'
import http.server, socketserver, time
class Slow(http.server.BaseHTTPRequestHandler):
    def log_message(self, *a): pass
    def do_GET(self):
        self.send_response(200); self.send_header('Content-Type', 'application/octet-stream'); self.send_header('Content-Disposition', 'attachment; filename="%s.bin"' % self.path.strip('/'))
        if 'known' == self.path.strip('/'): self.send_header('Content-Length', str(30 << 20))
        self.end_headers()
        try:
            for i in range(300 if 'known' == self.path.strip('/') else 80): self.wfile.write(b'x' * ((30 << 20) // 300)); time.sleep(0.1)
        except OSError: pass
class Here(http.server.ThreadingHTTPServer):
    def server_bind(self): socketserver.TCPServer.server_bind(self); self.server_name, self.server_port = '127.0.0.1', 8766
Here(('127.0.0.1', 8766), Slow).serve_forever()
W
python3 /tmp/slow.py & slow=$!
defaults write com.apple.dock persistent-apps -array; defaults write com.apple.dock tilesize -int 96; killall Dock; sleep 4
W=$(pgrep -f 'hemo --cocoa' | head -1); D=$(pgrep -x Dock); times() { ps -o time= -p $W,$D | tr '\n' ' '; }; hands key 17 cmd wait 500; shot 'dock-before'
go http://127.0.0.1:8766/known 8000; echo "  the window and the Dock: $(times)"; shot 'dock-third'; sleep 10; echo "  ten seconds later: $(times)"; shot 'dock-two-thirds'
hands key 13 cmd shift wait 1500; shot 'dock-no-window'; echo "  windows: $(events "count of windows of $US")"; open $A; sleep 3; shot 'dock-window-again'; sleep 12; shot 'dock-done'
hands key 17 cmd wait 500; go http://127.0.0.1:8766/unknown 3000; shot 'dock-unknown'; sleep 14; shot 'dock-unknown-done'; ls -la ~/Downloads | grep bin
hands key 12 cmd wait 2500; kill $slow; echo "so many are left: $(pgrep hemo | wc -l)"; ls ~/Library/Logs/DiagnosticReports 2>/dev/null | grep -i hemo; rm -rf out/Hemoglobin.app; true
