#!/bin/bash
. .github/mac-tools.sh; set +u; OLD=${OLD:-0.7.1}; A=~/Applications/Hemoglobin.app; L=/tmp/lab; P=.github/probe; H="$HOME/Library/Application Support/hemo"; U=http://127.0.0.1:8765; K="$U/keep.html"
[ -f /tmp/trial.zip ] || { echo 'no trial'; exit 1; }; swiftc -o /tmp/things .github/mac-things.swift 2>&1 | grep error; swiftc -o /tmp/axsays $P/axsays.swift 2>&1 | grep error; rm -rf $L $A "$H" ~/Library/Caches/hemo; mkdir -p $L/files $L/new ~/Applications; cp $P/keep.html $P/login.html site/; echo 'onfetch = () => {}' > site/worker.js
cat > site/draft.html <<'PAGE'
<!doctype html><title>Draft</title><body style="margin: 0"><textarea id=t name=letter aria-label=Letter style="position: absolute; left: 0; top: 0; width: 600px; height: 260px; font: 20px system-ui"></textarea><input id=i name=other aria-label=Other style="position: absolute; left: 0; top: 280px; width: 300px">
<script>const more = location.search, had = document.cookie.includes('until=quit') ? 'cookie there' : 'no cookie'; document.cookie = 'until=quit'; setInterval(() => { document.title = `Draft${more}: [${t.value}] [${i.value}] ${had}` }, 200)</script>
PAGE
ditto -xk /tmp/trial.zip $L/new; NEW=$($L/new/Hemoglobin.app/Contents/MacOS/hemo --version | cut -d' ' -f2); cp /tmp/trial.zip $L/files/Hemoglobin-macos-arm64.zip; { echo "# version $NEW"; (cd $L/files && shasum -a 256 Hemoglobin-macos-arm64.zip); } > $L/files/SHA256SUMS; cat $L/files/SHA256SUMS
cat > $L/sign.swift <<'S'
import CryptoKit
import Foundation
let key = Curve25519.Signing.PrivateKey(), file = CommandLine.arguments[1]
try key.signature(for: Data(contentsOf: URL(fileURLWithPath: file))).write(to: URL(fileURLWithPath: file + ".sig"))
print(key.publicKey.rawRepresentation.map { String(format: "%02x", $0) }.joined())
S
swiftc -o $L/sign $L/sign.swift 2>&1 | grep error; KEY=$($L/sign $L/files/SHA256SUMS); echo "a key of this Mac: ${#KEY} digits, its signature: $(stat -f %z $L/files/SHA256SUMS.sig) bytes"
cat > $L/feed.py <<'PY'
import http.server, os, socketserver, sys
new, base = sys.argv[1], '/only-on-this-mac/releases'
class Here(http.server.ThreadingHTTPServer):
    def server_bind(self):
        socketserver.TCPServer.server_bind(self); self.server_name, self.server_port = '127.0.0.1', 41267
class Feed(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        p, f = self.path, '/tmp/lab/files/' + os.path.basename(self.path); print(p, 'COOKIE' if self.headers.get('cookie') else '', flush=True)
        if p == base + '/latest':
            self.send_response(302); self.send_header('location', f'{base}/tag/v{new}'); self.send_header('content-length', '0'); return self.end_headers()
        if p == f'{base}/tag/v{new}': d = b'<!doctype html><title>The newest</title>'
        elif p.startswith((f'{base}/download/v{new}/', f'{base}/latest/download/')) and os.path.isfile(f): d = open(f, 'rb').read()
        else: return self.send_error(404)
        self.send_response(200); self.send_header('content-length', str(len(d))); self.end_headers(); self.wfile.write(d)
    def log_message(self, *a): pass
Here(('127.0.0.1', 41267), Feed).serve_forever()
PY
python3 $L/feed.py "$NEW" > $L/asked.txt 2>&1 & feed=$!; trap 'kill $feed $server 2>/dev/null; pkill hemo; cp ~/Library/Logs/DiagnosticReports/*hemo* out/ 2>/dev/null' EXIT; sleep 1
hush() { for i in 1 2 3; do events 'tell process "UserNotificationCenter" to get value of static text 1 of window 1' | grep -q 'local networks' || return; events 'tell process "UserNotificationCenter" to click (first button of window 1 whose name starts with "Don")' > /dev/null; sleep 0.6; done; }
go() { hands key 37 cmd wait 300 type "$1" key 36 wait ${2:-1500}; }
middle() { /tmp/things all AXButton "$1" | sed -n 's/.* at \([0-9]*\),\([0-9]*\) \([0-9]*\)x\([0-9]*\)$/\1 \2 \3 \4/p' | head -1 | awk '{ print int($1 + $3 / 2), int($2 + $4 / 2) }'; }
tabs() { echo "$1:"; for i in 18 19 20 21 23 22 26 28; do hands key $i cmd wait 1100; echo "  $(title "tab $i")"; done; }
asks() { for p in SecurityAgent UserNotificationCenter CoreServicesUIAgent; do events "tell process \"$p\" to get {value of every static text of window 1, name of every button of window 1}" | grep -v 'rror' | cut -c1-240 | sed "s/^/  macOS asks ($p): /"; done; }
echo '--- By the line of the README'
curl -fsSL https://raw.githubusercontent.com/G-man3207/Hemoglobin/main/install.sh | sed 's#https://github.com/G-man3207/Hemoglobin/releases#http://127.0.0.1:41267/only-on-this-mac/releases#g' > $L/install.sh; echo "  the lines that lead here: $(grep -c 41267 $L/install.sh)"; sh $L/install.sh 2>&1 | grep -v '^ *$\|[#%]' | tail -3
$A/Contents/MacOS/hemo --version; echo "  marks: [$(xattr $A | tr '\n' ' ')]"; codesign --verify --strict --deep $A && echo '  the signature is whole'; (open $A; echo "  open: $?") & sleep 6; asks; go $U/second.html; title '  its first page'; shot 'readme'; hands key 12 cmd wait 2500; pkill hemo; rm -rf $A "$H" ~/Library/Caches/hemo ~/.local/bin/hemo
echo "--- $OLD, whose address and keys are of this Mac"
curl -fsSL -o /tmp/old.zip https://github.com/G-man3207/Hemoglobin/releases/download/v$OLD/Hemoglobin-macos-arm64.zip && ditto -xk /tmp/old.zip ~/Applications
W=$("$A/Contents/MacOS/hemo" --version); [ "$W" = "hemo $OLD" ] || { echo "THE SENDER IS NOT $OLD: $W"; exit 1; }
python3 - "$KEY" <<'PY' || exit 1
import os, sys
f = os.path.expanduser('~/Applications/Hemoglobin.app/Contents/MacOS/hemo'); b = open(f, 'rb').read(); key = sys.argv[1].encode()
for old, new in [(b'\0https://github.com/G-man3207/Hemoglobin/releases/latest\0', b'\0http://127.0.0.1:41267/only-on-this-mac/releases/latest\0'), (b'e777f92189ca2bf4105df9f7f54ee6bc679e471f9dd6d43e39a849bc637b1527', key), (b'f0a830cee661fb2d6f9aca296b227bd38766bad453ad5191835ddcf8ef6e7fc5', key)]:
    if len(old) != len(new) or b.count(old) != 1: sys.exit(f'{old} is there {b.count(old)} times, {len(old)} and {len(new)} bytes')
    b = b.replace(old, new)
open(f, 'wb').write(b)
PY
codesign -d --entitlements /tmp/rights.plist --xml $A 2>/dev/null; codesign --force --sign - --options runtime --entitlements /tmp/rights.plist $A 2>&1 | grep -v replacing; $A/Contents/MacOS/hemo --version
security delete-generic-password -s 'Hemoglobin: the key for saved passwords' > /dev/null 2>&1; mkdir -p "$H/default"; printf '%s\n' '[Favourites]' "$K?8 Favourite" '[Pinned]' "$K?9 Pinned one" '[Bookmarks]' "$K?7 A bookmark" > "$H/default/bookmarks"; [ -z "$PLACE" ] || echo "$PLACE 240" > "$H/default/side"
open $A; sleep 6; events "set position of window 1 of $US to {25, 40}" > /dev/null; events "set size of window 1 of $US to {973, 653}" > /dev/null; sleep 1; go "$K?1"; for i in 2 3; do hands key 17 cmd wait 500; go "$K?$i"; done
hands key 17 cmd wait 500; go $U/login.html 2000; hands click $(at 100 156) wait 300 type ada key 48 type secret99 key 36 wait 2500; title 'signed in'; /tmp/things press AXButton Save | tail -1; sleep 2; asks
hands key 17 cmd wait 500; go "$U/draft.html?one" 1800; hands click $(at 300 200) wait 300 type 'words that nobody has sent' wait 700; title 'one draft'; hands key 17 cmd wait 500; go "$U/draft.html?two" 1800; hands click $(at 300 200) wait 300 type 'and a second letter' wait 200 key 48 type 'here too' wait 700; title 'another draft'; shot 'before'
hands key 19 cmd wait 800 move 600 500 wheel 0 -400 wheel 0 -400 wheel 0 -400 wait 900; tabs "with $OLD"; hands key 22 cmd wait 900; title 'in front'
events "click menu item \"About Hemoglobin\" of menu 1 of menu bar item \"Hemoglobin\" of menu bar 1 of $US" | head -c 100; echo; sleep 2; for i in $(seq 15); do m=$(middle 'Update to'); [ -n "$m" ] && break; sleep 2; done; echo "Update is at $m"; shot 'update'
[ -n "$m" ] || { /tmp/things all AXStaticText '' | cut -c1-200 | head; cat $L/asked.txt; exit 1; }
t=$(date +%s); hands click $m wait 1500; for i in $(seq 40); do [ "$($A/Contents/MacOS/hemo --version 2>/dev/null)" = "hemo $NEW" ] && break; sleep 0.5; done; echo "the app there says $($A/Contents/MacOS/hemo --version) after $(($(date +%s) - t)) s"; sleep 2; r=$(middle Restart); echo "VoiceOver hears of Restart: [$r]"; /tmp/axsays $(pgrep -f -- '^hemo --cocoa' | head -1) | tail -1; r=${r:-$m}; hush; asks; shot 'restart'
[ -n "$r" ] || { /tmp/things tree 40 | grep -i 'updat\|came' | cut -c1-240; cat $L/asked.txt; exit 1; }
hands click $r wait 8000; asks; echo "after Restart: $($A/Contents/MacOS/hemo --version), pages: $(ps -axo command | grep -c '[h]emo --page'), is it the very one of the zip: $(cmp $A/Contents/MacOS/hemo $L/new/Hemoglobin.app/Contents/MacOS/hemo && echo yes)"; codesign --verify --strict --deep $A && echo '  its signature is whole'; title 'in front'; shot 'after'; tabs "with $NEW"; shot 'after-tabs'
cat "$H/default/bookmarks"; echo "the tabs are: $(cat "$H/default/side" 2>&1 | tr '\n' ' ')"; hands key 17 cmd wait 600; go $U/login.html 2000; title 'the page to sign in'; hands click $(at 100 156) wait 1500; shot 'offered'; hands key 125 wait 400 key 36 wait 1200; title 'after Down and Enter'; asks
echo '--- Quit, and once more'; hands key 12 cmd wait 3500; echo "left: $(pgrep hemo | wc -l | tr -d ' ')"; open $A; sleep 6; asks; title 'in front'; shot 'again'; m=$(/tmp/things tree 40 | grep 'Reopen the last' | sed -n 's/.* at \([0-9]*\),\([0-9]*\) \([0-9]*\)x\([0-9]*\)$/\1 \2 \3 \4/p' | head -1 | awk '{ print int($1 + $3 / 2), int($2 + $4 / 2) }'); echo "Reopen the last tabs is at $m"; [ -n "$m" ] && hands click $m wait 4000; tabs 'after a new start'; hands key 12 cmd wait 3000
echo "left: $(pgrep hemo | wc -l | tr -d ' '); in Applications: $(ls ~/Applications | tr '\n' ' ')"; echo 'what the server was asked:'; sort $L/asked.txt | uniq -c; ls ~/Library/Logs/DiagnosticReports 2>/dev/null | grep -i hemo
rm -rf $A "$H" ~/Library/Caches/hemo $L; security delete-generic-password -s 'Hemoglobin: the key for saved passwords' > /dev/null 2>&1; true
