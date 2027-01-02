#!/bin/bash
. .github/mac-tools.sh; set +u; P=.github/probe; swiftc -o /tmp/things .github/mac-things.swift 2>&1 | grep error; H="$HOME/Library/Application Support/hemo"; U=http://127.0.0.1:8765; A=/tmp/m/Hemoglobin.app; mkdir -p ~/Downloads
cat > site/letter.html <<'PAGE'
<!doctype html><title>Letter</title><body style="margin: 0"><textarea id=t aria-label=Letter style="position: absolute; left: 0; top: 0; width: 600px; height: 200px; font: 20px system-ui"></textarea><a href="http://127.0.0.1:8770/slow.bin" style="position: absolute; left: 0; top: 240px; width: 300px; height: 40px; background: #cde">a large file</a><div style="height: 3000px"></div>
<script>const q = location.search, n = name => +(q.match(name + '=(\\d+)')?.[1] ?? 0), work = ms => { for (const end = performance.now() + ms; performance.now() < end;); }
if (q.includes('guard') || n('thinks')) addEventListener('beforeunload', e => { work(n('thinks')); if (q.includes('guard') && t.value) e.preventDefault() })
if (n('last')) addEventListener('pagehide', () => { work(n('last')); localStorage.last = q })
if (n('busy')) setInterval(work, n('busy') + 20, n('busy'))
sessionStorage.n = (+sessionStorage.n || 0) + 1
setInterval(() => { document.title = `Letter${q} [${t.value}] at ${Math.round(scrollY)}, loaded ${sessionStorage.n}` }, 200)</script>
PAGE
cat > /tmp/slow.py <<'PY'
import http.server, socketserver, time
SIZE = 30_000_000; whole = (bytes(range(251)) * (SIZE // 251 + 1))[:SIZE]; open('/tmp/slow.right', 'wb').write(whole)
class Here(http.server.ThreadingHTTPServer):
    def server_bind(self): socketserver.TCPServer.server_bind(self); self.server_name, self.server_port = '127.0.0.1', 8770
class Slow(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        r = self.headers.get('range'); at = int(r.split('=')[1].split('-')[0]) if r else 0; print(self.path, r, flush=True)
        self.send_response(206 if r else 200); self.send_header('content-type', 'application/octet-stream'); self.send_header('content-length', str(SIZE - at)); self.send_header('etag', '"one"'); self.send_header('accept-ranges', 'bytes')
        if r: self.send_header('content-range', f'bytes {at}-{SIZE - 1}/{SIZE}')
        self.end_headers()
        try:
            while at < SIZE: self.wfile.write(whole[at:at + 200_000]); at += 200_000; time.sleep(0.2)
        except OSError: pass
    def log_message(self, *a): pass
Here(('127.0.0.1', 8770), Slow).serve_forever()
PY
python3 /tmp/slow.py > /tmp/slow.asked 2>&1 & slow=$!
echo "this agent: $(ps -axo pid,ppid,user,command | grep '[h]osted-compute-agent' | head -3 | tr '\n' ';')"; sudo launchctl list | grep -i 'hca\|hosted' | sed 's/^/  of the system: /'; launchctl list | grep -i 'hca\|hosted' | sed 's/^/  of the user: /'; echo "  logs in by itself: $(sudo sysadminctl -autologin status 2>&1 | tail -1)"
main() { pgrep -f -- '^hemo --cocoa' | head -1; }; left() { pgrep -x hemo | wc -l | tr -d ' '; }
bye() { local s=$(osascript -l JavaScript $P/byeby.js "$(main)" "$@" 2>&1 | tail -1); sleep 0.3; echo "    $1: $s; processes left: $(left)"; }
start() { open -a $A "$@"; sleep ${T:-6}; }; end() { pkill -9 -x hemo; sleep 1; }; go() { hands key 37 cmd wait 300 type "$1" key 36 wait ${2:-1800}; }
size() { events "set position of window 1 of $US to {$1, $2}" > /dev/null; events "set size of window 1 of $US to {900, 620}" > /dev/null; sleep 0.5; }
walk() { local n=$(events "count windows of $US"); case $n in *[!0-9]*|'') n=0;; esac; echo "    $1: $n windows"; for w in $(seq $n); do for i in 18 19; do hands key $i cmd wait 1000; echo "      $(title "window $w, tab $((i - 17))")"; done; [ $w -lt $n ] && { events "perform action \"AXRaise\" of window 2 of $US" > /dev/null; sleep 0.9; }; done; }
says() { /tmp/things tree 40 | sed -E 's/^ *//; s/ at -?[0-9]+,.*$//' | grep -iE "still on the way|Leave this page|AXButton.*(Leave|Stay)|Go on|slow\.bin|MB" | grep -v AXLink | awk '!s[$0]++' | head -8 | paste -sd'~' - | sed 's/~/ ~ /g' | cut -c1-500; }
hit() { local b=$(/tmp/things tree 40 | grep "$1" | sed -n 's/.* at \(-*[0-9]*\),\(-*[0-9]*\) \([0-9]*\)x\([0-9]*\)$/\1 \2 \3 \4/p' | head -1 | awk '{ print int($1 + $3 / 2), int($2 + $4 / 2) }'); [ -n "$b" ] || { echo "    (NO '$1')"; return 1; }; hands click $b wait ${2:-900}; }
fill() { size 5 30; go "$U/letter.html?one"; hands click $(at 300 180) wait 300 type 'words that nobody has sent' wait 400 move $(at 400 500) wheel 0 -400 wait 600 key 17 cmd wait 500; go $U/second.html; hands key 45 cmd wait 1800; size 90 90; go "$U/letter.html?two"; hands click $(at 300 180) wait 300 type 'and a second letter' wait 400 key 17 cmd wait 500; go "$U/letter.html?three" 2200; }
part() { [[ " ${PARTS:-tabs load guard asked long signals} " == *" $1 "* ]]; }; ms() { perl -MTime::HiRes=time -e 'printf "%d", time * 1000'; }
for which in ${WHO:-trial}; do [ -f /tmp/$which.zip ] || continue; rm -rf /tmp/m "$H"; mkdir /tmp/m; ditto -xk /tmp/$which.zip /tmp/m; V=$($A/Contents/MacOS/hemo --version); echo "=== $which: $V"
  part tabs && for r in ${REOPENS:-off}; do echo "=== $which, $V, last tabs at the start: $r"; for why in rlgo shut; do rm -rf "$H"; mkdir -p "$H/default"; echo $r > "$H/default/reopens"; start; fill; walk 'before'; [ $why = rlgo ] && shot "$which-$r-before"; bye $why; start; shot "$which-$r-$why-again"; [ $r = off ] && hit 'Reopen the last' 2500; walk "after it"; end; done; done
  part load && { echo "=== $which: a download on its way"; rm -rf ~/Downloads/slow*; start "$U/letter.html?load"; size 5 30; hands click $(at 100 341) wait 4000; bye rlgo 2; echo "      what stands there: $(says)"; shot "$which-load-no"; sleep 2; bye rlgo; echo "      on the disk: $(ls -l ~/Downloads | tail -n +2 | awk '{ print $5, $9 }' | tr '\n' ' ')"
  start; hands key 38 cmd shift wait 2000; shot "$which-load-again"; echo "      among the downloads: $(says)"; hit 'AXButton.*Go on' 28000; echo "      after Go on: $(says) | on the disk: $(ls -l ~/Downloads | tail -n +2 | awk '{ print $5, $9 }' | tr '\n' ' '), as it was sent: $(cmp ~/Downloads/slow.bin /tmp/slow.right 2>&1 && echo yes); asked for: $(tr '\n' ',' < /tmp/slow.asked)"; end; }
  part guard && { echo "=== $which: a page that objects"; start "$U/letter.html?guard"; size 5 30; hands click $(at 300 180) wait 300 type 'not sent' wait 500; bye rlgo 2; shot "$which-guard-no"; echo "      what stands there: $(says)"; hit 'AXButton.*Stay'; title '      after Stay'; bye rlgo 2; hit 'AXButton.*Leave' 1500; echo "      after Leave: processes left: $(left)"; end; }
  part asked && { echo "=== $which: Command+Q with a page that objects"; for i in 1 2 3; do start "$U/letter.html?guard"; size 5 30; hands click $(at 300 180) wait 300 type 'not sent' wait 700; hands key 12 cmd; t=$(ms); for k in $(seq 12); do f=$(/tmp/things focus | tail -1 | cut -c1-60); echo "    $i: after $(($(ms) - t)) ms $f"; [[ $f == *Leave* ]] && break; done; end; done
    start "$U/letter.html?guard"; size 5 30; hands click $(at 300 180) wait 300 type 'not sent' wait 700; hands key 12 cmd; t=$(ms); for k in 1 2 3 4 5 6; do echo "    picture $k after $(($(ms) - t)) ms"; shot "$which-asked-$k"; done; end; }
  part long && { echo "=== $which: ends that take a while"; for q in plain thinks=700 thinks=1200 'thinks=1200&last=250' 'thinks=3000&last=900' 'thinks=1200&last=250&again' 'busy=2500&thinks=1&last=1' 'busy=2500&thinks=1&last=1&again'; do start "$U/letter.html?$q"; echo "  $q"; bye rlgo; end; done
  echo '  twelve pages, each with last words'; start "$U/letter.html?last=200&0"; for i in $(seq 11); do open -a $A "$U/letter.html?last=200&$i"; sleep 1; done; bye rlgo; end
  echo "  ten programs that count, $(sysctl -n hw.ncpu) processors"; for i in $(seq 10); do yes > /dev/null & done; for i in 1 2 3 4; do T=9 start "$U/letter.html?thinks=900&$i"; open -a $A "$U/letter.html?guard"; sleep 3; bye rlgo; end; done; pkill -x yes; }
  part signals && { echo "=== $which: signals"; r=${REOPENS##* }; rm -rf "$H"; mkdir -p "$H/default"; echo ${r:-off} > "$H/default/reopens"
  for how in 'TERM the browser' 'HUP the browser' 'TERM the windows' 'KILL the windows' 'KILL all'; do rm -f "$H/default/tabs"; start; fill; b=$(ps -o ppid= -p $(main) | tr -d ' '); s=${how%% *}; case $how in *browser) kill -$s $b;; *windows) kill -$s $(main);; *) pkill -9 -x hemo;; esac; sleep 3; echo "  $how: processes left: $(left), windows: $(events "count windows of $US" | cut -c1-40)"; [ "$(left)" = 0 ] && start; [ "${r:-off}" = off ] && hit 'Reopen the last' 2500; walk 'after it'; end; done; }
done; kill $slow; ls ~/Library/Logs/DiagnosticReports 2>/dev/null | grep -i hemo; rm -rf /tmp/m "$H" ~/Downloads/slow* /tmp/slow.right; true
