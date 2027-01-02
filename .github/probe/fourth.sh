#!/bin/bash
. .github/mac-tools.sh; set +u
P=.github/probe; for x in wins; do swiftc -o /tmp/$x $P/$x.swift 2>&1 | grep error; done; swiftc -o /tmp/things .github/mac-things.swift 2>&1 | grep error
cp $P/in.html site/; make_app; A=$PWD/out/Hemoglobin.app; rm -rf "$HOME/Library/Application Support/hemo"
go() { hands key 37 cmd wait 300 type "$1" key 36 wait ${2:-1500}; }
now() { sleep 0.5; events "get name of window 1 of $US" | sed 's/ — Hemoglobin//'; }
front() { events "set frontmost of $US to true" > /dev/null; sleep 0.8; }
back() { events 'set frontmost of process "Finder" to true' > /dev/null; sleep 1; front; hands key 15 cmd wait 5000; }
says() { local s; s=$(now); if grep -qE -- "$2" <<< "$s"; then echo "  ok    $1"; else echo "  WRONG $1: “${s}”, without $2"; fi; }
mkdir -p /tmp/ca; cd /tmp/ca
cat > ca.cnf <<'CNF'
[req]
distinguished_name = dn
prompt = no
[dn]
CN = Our company
O = Our company
[ca]
basicConstraints = critical,CA:TRUE
keyUsage = critical,keyCertSign,cRLSign
subjectKeyIdentifier = hash
[site]
basicConstraints = CA:FALSE
keyUsage = critical,digitalSignature,keyEncipherment
extendedKeyUsage = serverAuth
subjectAltName = DNS:intra.example,DNS:localhost
CNF
openssl req -x509 -newkey rsa:2048 -nodes -keyout root.key -out root.pem -days 300 -config ca.cnf -extensions ca 2>/dev/null
openssl req -newkey rsa:2048 -nodes -keyout site.key -out site.csr -config ca.cnf 2>/dev/null
openssl x509 -req -in site.csr -CA root.pem -CAkey root.key -CAcreateserial -days 200 -extfile ca.cnf -extensions site -out site.pem 2>/dev/null; ls -la site.pem root.pem | cut -c20-; cd - > /dev/null
python3 - <<'PY' &
import http.server, ssl
class H(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        body = b'<!doctype html><title>Intranet</title><h1>Intranet</h1>'; self.send_response(200); self.send_header('content-type', 'text/html'); self.send_header('content-length', str(len(body))); self.end_headers(); self.wfile.write(body)
    def log_message(self, *a): pass
class S(http.server.ThreadingHTTPServer):
    def server_bind(self):
        import socketserver; socketserver.TCPServer.server_bind(self); self.server_name, self.server_port = 'x', 8443
s = S(('127.0.0.1', 8443), H); c = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER); c.load_cert_chain('/tmp/ca/site.pem', '/tmp/ca/site.key'); s.socket = c.wrap_socket(s.socket, server_side=True); s.serve_forever()
PY
tls=$!; echo '127.0.0.1 intra.example' | sudo tee -a /etc/hosts > /dev/null; sudo dscacheutil -flushcache; sudo killall -HUP mDNSResponder; sleep 1
open $A; sleep 5; events "set position of window 1 of $US to {25, 40}"; events "set size of window 1 of $US to {973, 653}"; sleep 1
echo '--- Names'; go http://intra.example:8765/second.html 2500; says 'a name of the hosts file' '^Second'; me=$(scutil --get LocalHostName 2>/dev/null); go http://127.0.0.1:8765/in.html; (cd site && exec python3 -m http.server 8766 --bind 0.0.0.0 > /dev/null 2>&1) & lan=$!; sleep 2; curl -s -m 5 -o /dev/null -w '  curl gets %{http_code} there\n' "http://$me.local:8766/second.html"; go "http://$me.local:8766/second.html" 2500; allow > /dev/null; hands key 15 cmd wait 3500; echo "  its own name in the network: $(now)"
echo '--- A certificate that nobody trusts'; go https://intra.example:8443/ 5000; now; shot 'not-trusted'
echo '--- The same with the certificate of the company in the Keychain'; sudo security add-trusted-cert -d -r trustRoot -k /Library/Keychains/System.keychain /tmp/ca/root.pem; echo "  added: $?"; curl -s -o /dev/null -w '  curl: %{http_code} %{ssl_verify_result}\n' https://intra.example:8443/; security verify-cert -c /tmp/ca/site.pem -s intra.example 2>&1 | tail -1
back; says 'as soon as somebody is back in the window' '^Intranet'; shot 'trusted-now'; hands key 12 cmd wait 2500; open $A; sleep 5; go https://intra.example:8443/ 3000; says 'after a new start' '^Intranet'; shot 'trusted'
(sudo -n security delete-certificate -c 'Our company' /Library/Keychains/System.keychain; echo "  taken out of the Keychain: $?") & sleep 6; back; echo "  then: $(now)"
echo '--- badssl.com, for certs'; for h in sha256 ecc384 rsa2048 incomplete-chain expired wrong.host self-signed untrusted-root client-cert-missing; do go https://$h.badssl.com/ 4500; echo "  $h: $(now | cut -c1-80)"; done; shot 'badssl'
echo '--- Downloads'; printf '#!/bin/sh\necho hi\n' > site/run.command; mkdir -p /tmp/z && echo hi > /tmp/z/a.txt && (cd /tmp/z && zip -q "$OLDPWD/site/files.zip" a.txt); rm -f ~/Downloads/files*; go http://127.0.0.1:8765/files.zip 3000; ls -l@ ~/Downloads | tail -4; xattr -p com.apple.quarantine ~/Downloads/files.zip; shot 'downloads'
echo '--- The bar of the window'; go http://127.0.0.1:8765/second.html; b=$(place); hands click $(at 600 12) 2 wait 1500; echo "  two clicks on it: $b, then $(place)"; hands click $(at 600 12) 2 wait 1500; echo "  and again: $(place)"
defaults write -g AppleActionOnDoubleClick -string Minimize; hands click $(at 600 12) 2 wait 2000; echo "  where two clicks minimize: $(events "get value of attribute \"AXMinimized\" of window 1 of $US")"; events "set value of attribute \"AXMinimized\" of window 1 of $US to false" > /dev/null; sleep 1.5; defaults delete -g AppleActionOnDoubleClick
echo '--- Keys that people bring along'
key() { local what=$1; shift; hands "$@" wait 1300; echo "  $what: $(now | cut -c1-60)"; }
go http://127.0.0.1:8765/second.html
key 'Command+Shift+R (reloads without what it kept)' key 15 cmd shift; key 'Command+Y (history, Chrome)' key 16 cmd; shot 'history'; hands key 53; key 'Command+Shift+J (downloads, Chrome)' key 38 cmd shift; shot 'downloads-key'; hands key 53; key 'Option+Command+L (downloads, Safari)' key 37 cmd alt; shot 'downloads-safari'; hands key 53; key 'Option+Command+B (bookmarks, both)' key 11 cmd alt; shot 'bookmarks-key'; hands key 53
key 'Command+Option+I (tools)' key 34 cmd alt; shot 'tools'; hands key 34 cmd alt wait 500; key 'Command+Option+U (source, Chrome and Safari)' key 32 cmd alt; hands key 13 cmd wait 400; go http://127.0.0.1:8765/second.html; key 'Command+Shift+[ (the tab before)' key 33 cmd shift; key 'Command+Shift+] (the next one)' key 30 cmd shift; key 'Command+Shift+H (home)' key 4 cmd shift; key 'Control+Command+F (the whole screen)' key 3 cmd ctrl; sleep 1.5; echo "    $(events "get value of attribute \"AXFullScreen\" of window 1 of $US")"; hands key 3 cmd ctrl wait 2500
key 'Command+Shift+N (a private window)' key 45 cmd shift; sleep 1; echo "    $(events "count windows of $US") windows"; shot 'private'; hands key 13 cmd shift wait 800; key 'Command+` (the next window)' key 50 cmd; key 'Command+Option+F (search, Safari)' key 3 cmd alt; shot 'search-key'; hands key 53
echo '--- Undo and Copy in the menu'; hands key 53; go http://127.0.0.1:8765/; for m in Edit; do echo "  on a page with nothing selected, grey: $(events "tell $US to get name of every menu item of menu 1 of menu bar item \"$m\" of menu bar 1 whose enabled is false" | sed 's/missing value, //g' | cut -c1-300)"; done
echo '--- The Edit menu, and keys in the panels of the system'; front; echo "  Edit: $(events "tell $US to get name of every menu item of menu 1 of menu bar item \"Edit\" of menu bar 1" | sed 's/missing value/-/g' | cut -c1-400)"; echo "  AutoFill: $(events "tell $US to get name of every menu item of menu 1 of menu item \"AutoFill\" of menu 1 of menu bar item \"Edit\" of menu bar 1" | cut -c1-200)"
printf '<!doctype html><title>Pasted path</title>' > /tmp/pasted.html; printf '/tmp/pasted.html' | pbcopy; hands key 31 cmd wait 2500 key 5 cmd shift wait 1200 key 0 cmd wait 200 key 9 cmd wait 700; shot 'panel-paste'; hands key 36 wait 1000 key 36 wait 2500; says 'Command+V in the panel for a file' '^Pasted path'; hands key 53 wait 400 key 53 wait 400
hands click $(at 60 -2) wait 10 > /dev/null 2>&1; go http://127.0.0.1:8765/in.html; hands click $(at 100 422) wait 300; events "click menu item \"Passwords…\" of menu 1 of menu item \"AutoFill\" of menu 1 of menu bar item \"Edit\" of menu bar 1 of $US" | head -c 100; echo; sleep 3; shot 'autofill-passwords'; /tmp/wins | cut -c1-200; hands key 53 wait 500
for k in '0 cmd' '8 cmd' '7 cmd' '9 cmd' '6 cmd'; do hands key $k wait 200; done; hands click $(at 100 422) wait 200 type 'some words' wait 200; events "click menu item \"Select All\" of menu 1 of menu bar item \"Edit\" of menu bar 1 of $US" > /dev/null; sleep 0.4; events "click menu item \"Cut\" of menu 1 of menu bar item \"Edit\" of menu bar 1 of $US" > /dev/null; sleep 0.6; echo "  Select All and Cut by the menu leave “$(now | cut -c1-40)”, and copied is “$(pbpaste)”"; events "click menu item \"Paste\" of menu 1 of menu bar item \"Edit\" of menu bar 1 of $US" > /dev/null; says 'Paste by the menu' '\[some words\]'; events "click menu item \"Undo\" of menu 1 of menu bar item \"Edit\" of menu bar 1 of $US" > /dev/null; echo "  Undo by the menu: $(now | cut -c1-40)"
echo '--- A whole folder'; mkdir -p /tmp/album/in; echo one > /tmp/album/a.txt; echo two > /tmp/album/in/b.txt; echo '<!doctype html><title>Folder</title><input type=file webkitdirectory id=f style="position: absolute; left: 20px; top: 40px"><script>f.onchange = () => { document.title = "Folder: " + [...f.files].map(x => x.webkitRelativePath).join(" ") }</script>' > site/folder.html
go http://127.0.0.1:8765/folder.html; hands click $(at 60 131) wait 2500; shot 'folder-panel'; hands key 5 cmd shift wait 1200 type '/tmp/album' wait 600 key 36 wait 1200 key 36 wait 2000; shot 'folder-asks'; hands key 36 wait 1500; now; /tmp/things press AXButton 'Upload this folder' | tail -1; sleep 1; now; shot 'folder'; hands key 53 wait 300
echo '--- What somebody looks for in another program'; front; go http://127.0.0.1:8765/; printf 'Grüße' | pbcopy -pboard find; events 'set frontmost of process "Finder" to true' > /dev/null; sleep 1; front; hands key 3 cmd wait 900; shot 'find-shared'; hands key 53 wait 300; go http://127.0.0.1:8765/second.html; hands click $(at 60 116) 2 wait 300 key 14 cmd wait 900; echo "  Command+E on a word: “$(pbpaste -pboard find)”"; hands key 5 cmd wait 500; shot 'find-next'
kill $tls $lan; ls ~/Library/Logs/DiagnosticReports 2>/dev/null | grep -i hemo; front 2>/dev/null; hands key 12 cmd wait 2500; echo "so many are left: $(pgrep hemo | wc -l)"; rm -rf out/Hemoglobin.app; true
