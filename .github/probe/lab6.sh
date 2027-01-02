#!/bin/bash
. .github/mac-tools.sh; set +u; L=/tmp/lab; P=.github/probe; H="$HOME/Library/Application Support/hemo"; U=http://127.0.0.1:8765; C=~/Library/Caches/hemo
[ -f /tmp/trial.zip ] && [ -f /tmp/old.zip ] || { echo 'no trial, or no old one'; exit 1; }
swiftc -o /tmp/things .github/mac-things.swift 2>&1 | grep error; swiftc -o /tmp/axsays $P/axsays.swift 2>&1 | grep error; pkill hemo; rm -rf $L "$H" $C; mkdir -p $L/files $L/new $L/c
cat > site/draft.html <<'PAGE'
<!doctype html><title>Draft</title><body style="margin: 0"><textarea id=t name=letter aria-label=Letter style="position: absolute; left: 0; top: 0; width: 600px; height: 260px; font: 20px system-ui"></textarea>
<script>const had = document.cookie.includes('until=quit') ? 'cookie there' : 'no cookie'; document.cookie = 'until=quit'; setInterval(() => { document.title = `Draft: [${t.value}] ${had}` }, 200)</script>
PAGE
ditto -xk /tmp/trial.zip $L/new; NEW=$($L/new/Hemoglobin.app/Contents/MacOS/hemo --version | cut -d' ' -f2); cp /tmp/trial.zip $L/files/Hemoglobin-macos-arm64.zip; { echo "# version $NEW"; (cd $L/files && shasum -a 256 Hemoglobin-macos-arm64.zip); } > $L/files/SHA256SUMS; cat $L/files/SHA256SUMS
cat > $L/sign.swift <<'S'
import CryptoKit
import Foundation
let key = Curve25519.Signing.PrivateKey(), file = CommandLine.arguments[1]
try key.signature(for: Data(contentsOf: URL(fileURLWithPath: file))).write(to: URL(fileURLWithPath: file + ".sig"))
print(key.publicKey.rawRepresentation.map { String(format: "%02x", $0) }.joined())
S
swiftc -o $L/sign $L/sign.swift 2>&1 | grep error; KEY=$($L/sign $L/files/SHA256SUMS)
cat > $L/feed.py <<'PY'
import http.server, os, socketserver, sys
new, base = sys.argv[1], '/only-on-this-mac/releases'
class Here(http.server.ThreadingHTTPServer):
    def server_bind(self):
        socketserver.TCPServer.server_bind(self); self.server_name, self.server_port = '127.0.0.1', 41267
class Feed(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        p, f = self.path, '/tmp/lab/files/' + os.path.basename(self.path)
        if p == base + '/latest':
            self.send_response(302); self.send_header('location', f'{base}/tag/v{new}'); self.send_header('content-length', '0'); return self.end_headers()
        if p == f'{base}/tag/v{new}': d = b'<!doctype html><title>The newest</title>'
        elif p.startswith((f'{base}/download/v{new}/', f'{base}/latest/download/')) and os.path.isfile(f): d = open(f, 'rb').read()
        else: return self.send_error(404)
        self.send_response(200); self.send_header('content-length', str(len(d))); self.end_headers(); self.wfile.write(d)
    def log_message(self, *a): pass
Here(('127.0.0.1', 41267), Feed).serve_forever()
PY
python3 $L/feed.py "$NEW" > /dev/null 2>&1 & feed=$!
trap 'kill $feed $server 2>/dev/null; pkill hemo; for v in Small Older Stick; do hdiutil detach -quiet -force /Volumes/$v 2>/dev/null; done; cp ~/Library/Logs/DiagnosticReports/*hemo* out/ 2>/dev/null' EXIT
ditto -xk /tmp/old.zip $L/c
python3 - "$KEY" <<'PY' || exit 1
import sys
f = '/tmp/lab/c/Hemoglobin.app/Contents/MacOS/hemo'; b = open(f, 'rb').read(); key = sys.argv[1].encode()
for old, new in [(b'\0https://github.com/G-man3207/Hemoglobin/releases/latest\0', b'\0http://127.0.0.1:41267/only-on-this-mac/releases/latest\0'), (b'e777f92189ca2bf4105df9f7f54ee6bc679e471f9dd6d43e39a849bc637b1527', key), (b'f0a830cee661fb2d6f9aca296b227bd38766bad453ad5191835ddcf8ef6e7fc5', key)]:
    if len(old) != len(new) or b.count(old) != 1: sys.exit(f'{old} is there {b.count(old)} times, {len(old)} and {len(new)} bytes')
    b = b.replace(old, new)
open(f, 'wb').write(b)
PY
codesign -d --entitlements /tmp/rights.plist --xml $L/c/Hemoglobin.app 2>/dev/null; codesign --force --sign - --options runtime --entitlements /tmp/rights.plist $L/c/Hemoglobin.app 2>&1 | grep -v replacing; WAS=$($L/c/Hemoglobin.app/Contents/MacOS/hemo --version | cut -d' ' -f2); echo "the sender: $WAS, the next: $NEW, unpacked $(du -sm $L/c/Hemoglobin.app | cut -f1) MB, the zip $(du -sm /tmp/trial.zip | cut -f1) MB"
asks() { local p q; for p in UserNotificationCenter CoreServicesUIAgent SecurityAgent NotificationCenter; do q=$(events "tell process \"$p\" to get {value of every static text of window 1, name of every button of window 1}" | grep -v 'rror' | cut -c1-260); [ -n "$q" ] && echo "    macOS asks ($p): $q"; done; }
middle() { /tmp/things all AXButton "$1" | sed -n 's/.* at \([0-9]*\),\([0-9]*\) \([0-9]*\)x\([0-9]*\)$/\1 \2 \3 \4/p' | head -1 | awk '{ print int($1 + $3 / 2), int($2 + $4 / 2) }'; }
begin() { pkill -x hemo; sleep 1; rm -rf "$H" $C "$1/Hemoglobin.app" "$1/Hemoglobin.app.new"; ditto $L/c/Hemoglobin.app "$1/Hemoglobin.app"; A="$1/Hemoglobin.app"; enter; hands key 37 cmd wait 300 type "$U/draft.html" key 36 wait 1800 click $(at 300 200) wait 300 type 'words that nobody has sent' wait 700; title '    a letter'; }
enter() { open "$A"; echo "    open: $?"; sleep 6; asks; events "set position of window 1 of $US to {25, 40}" > /dev/null; events "set size of window 1 of $US to {973, 653}" > /dev/null; sleep 1; }
update() { events "click menu item \"About Hemoglobin\" of menu 1 of menu bar item \"Hemoglobin\" of menu bar 1 of $US" > /dev/null; local i m p=x; M=; sleep 1; for i in $(seq 14); do m=$(middle 'Update to'); [ -n "$m" ] && [ "$m" = "$p" ] && { M=$m; break; }; p=$m; sleep 0.7; done; [ -n "$M" ] || { echo '    nobody offers the update'; shot "$1-no-offer"; return 1; }; t=$(perl -MTime::HiRes=time -e 'print time'); hands click $M; }
took() { perl -MTime::HiRes=time -e 'printf "%.1f s", time - $ARGV[0]' "$t"; }
came() { local i; for i in $(seq ${2:-120}); do [ "$("$A/Contents/MacOS/hemo" --version 2>/dev/null)" = "hemo $NEW" ] && { echo "    the new one is there after $(took)"; break; }; sleep 0.25; done; sleep 2; asks; state "$1"; }
state() { echo "    the app: $("$A/Contents/MacOS/hemo" --version 2>&1 | cut -c1-80), $(codesign --verify --strict --deep "$A" 2>&1 && echo whole), beside it: [$(ls "$(dirname "$A")" | grep -i hemoglobin | tr '\n' ' ')], kept: [$(ls $C/running/*/ 2>/dev/null | tr '\n' ' ')]"; echo "    the window says: [$(/tmp/things tree 40 | grep -i "didn.t come\|disk is\|0\.[0-9]\.[0-9]" | sed 's/^ *//; s/ at [0-9].*//' | cut -c1-160 | sort -u | tr '\n' '|')]"; echo "    a screen reader: $(/tmp/axsays $(pgrep -f -- '^hemo --cocoa' | head -1) | tail -1 | sed 's/^ *//')"; shot "$1"; }
again() { local r; r=$(middle Restart); [ -n "$r" ] || { echo '    nobody hears of Restart: pressed where Update was'; r=$M; }; hands click $r wait 7000; asks; echo "    after Restart: $("$A/Contents/MacOS/hemo" --version), beside it: [$(ls "$(dirname "$A")" | grep -i hemoglobin | tr '\n' ' ')], kept: [$(ls $C/running/*/ 2>/dev/null | tr '\n' ' ')], pages: $(ps -axo command | grep -c '[h]emo --page')"; hands key 18 cmd wait 900; title '    the letter'; shot "$1-again"; }
