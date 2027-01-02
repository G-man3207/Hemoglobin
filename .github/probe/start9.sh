#!/bin/bash
. .github/mac-tools.sh; set +u; P=$PWD/.github/probe; REPO=$PWD; H="$HOME/Library/Application Support/hemo"; A=/tmp/m/Hemoglobin.app; U=http://127.0.0.1:8765/second.html; os=mac$(sw_vers -productVersion | cut -d. -f1)
clang -fobjc-arc -framework Cocoa -Wno-deprecated-declarations -o /tmp/start9 $P/start9.m 2>&1 | grep -A3 error
cat > /tmp/tiny.m <<'S'
#import <Cocoa/Cocoa.h>
int main() { NSApplication *a = NSApplication.sharedApplication; [a setActivationPolicy:0]; NSWindow *w = [[NSWindow alloc] initWithContentRect:NSMakeRect(200, 200, 700, 400) styleMask:15 backing:2 defer:NO]; w.title = @"Tiny"; [w makeKeyAndOrderFront:nil]; [a activateIgnoringOtherApps:YES]; [a run]; }
S
clang -fobjc-arc -framework Cocoa -Wno-deprecated-declarations -o /tmp/tiny /tmp/tiny.m 2>&1 | grep -A3 error
tiny() { local d=/tmp/t/$1.app/Contents; rm -rf /tmp/t; mkdir -p $d/MacOS $d/Resources; cp /tmp/tiny $d/MacOS/$1; [ $3 = 0 ] || { head -c $(($3 << 20)) /dev/urandom > /tmp/blob; printf 'extern const char b[]; const char *at() { return b; }\n' > /tmp/b.c; printf '.section __TEXT,__const\n.globl _b\n_b: .incbin "/tmp/blob"\n' > /tmp/b.s; clang -fobjc-arc -framework Cocoa -Wno-deprecated-declarations -o $d/MacOS/$1 /tmp/tiny.m /tmp/b.c /tmp/b.s 2>&1 | grep -A3 error; }
  printf '<?xml version="1.0"?><plist version="1.0"><dict><key>CFBundleIdentifier</key><string>io.tiny.%s%s</string><key>CFBundleName</key><string>%s</string><key>CFBundleExecutable</key><string>%s</string><key>CFBundlePackageType</key><string>APPL</string><key>Round</key><string>%s</string></dict></plist>' $1 $2 $1 $1 "$2 $RANDOM" > $d/Info.plist; codesign --force --sign - --options runtime /tmp/t/$1.app 2>&1 | grep -v replacing; }
left() { pgrep -x hemo | wc -l | tr -d ' '; }
go() { local s r t=$1; shift; s=$(date '+%Y-%m-%d %H:%M:%S'); r=$(/tmp/start9 ${LIMIT:-60} open -a "$@"); echo "  $t: $r"
  if [[ $r == none* ]] || [ "${r%% *}" -gt ${SLOW:-5000} ]; then logs=$((logs + 1)); f="$REPO/out/$os-$w-${t// /-}"; ps -axo pid,ppid,etime,stat,command | grep '[h]emo\|[t]iny\|[X]protect\|[s]yspolicyd' | cut -c1-200 > "$f.log"; [[ $r == none* ]] && { screencapture -C -x "$f.png"; echo "    our windows: $(events "count windows of $US"), processes: $(left)"; }
    [ $logs -le ${LOGS:-6} ] && log show --start "$s" --style compact --info --predicate 'process IN {"syspolicyd", "XprotectService", "XProtectBridgeService", "amfid", "launchservicesd", "CoreServicesUIAgent", "hemo", "open"} OR eventMessage CONTAINS[c] "hemo"' 2> /dev/null | cut -c1-400 | head -3000 >> "$f.log"; fi; }
away() { hands key 12 cmd; for i in $(seq 60); do [ "$(left)" = 0 ] && break; sleep 0.1; done; pkill -9 -x hemo; sleep 1.5; }
unpack() { rm -rf /tmp/m; mkdir -p /tmp/m; ditto -xk /tmp/$w.zip /tmp/m; }
parts=" ${PARTS:-first unpacked again quick killed full swapped} "; rounds=$(seq ${ROUNDS:-4}); logs=0
for w in ${WHO:-trial old}; do [ -f /tmp/$w.zip ] || continue; rm -rf "$H"; unpack; echo "=== $w, $os, load$(uptime | sed 's/.*load averages*://')"
  go "$w the very first" $A $U; sleep 3; away
  [[ $parts == *' first '* ]] && for n in $rounds; do
    tiny Small $n 0; go "first small $n" /tmp/t/Small.app; sleep 1; pkill -x Small; tiny Large $n 40; go "first large $n" /tmp/t/Large.app; sleep 1; pkill -x Large
    unpack; plutil -insert Round -string "$n $RANDOM" $A/Contents/Info.plist; codesign --force --sign - --options runtime --preserve-metadata=entitlements,identifier $A 2>&1 | grep -v replacing; go "first $n" $A $U; sleep 3; away
    plutil -replace Round -string "$n $RANDOM" $A/Contents/Info.plist; codesign --force --sign - --options runtime --preserve-metadata=entitlements,identifier $A 2>&1 | grep -v replacing; t=$(perl -MTime::HiRes=time -e 'print time'); $A/Contents/MacOS/hemo --version > /dev/null; echo "    hemo --version of a new one, $n: $(perl -MTime::HiRes=time -e 'printf "%d", (time - $ARGV[0]) * 1000' $t) ms"; go "first after --version $n" $A $U; sleep 3; away; done
  [[ $parts == *' unpacked '* ]] && for n in $rounds; do unpack; go "unpacked $n" $A $U; sleep 3; away; done
  [[ $parts == *' again '* ]] && for n in $rounds; do go "again $n" $A $U; sleep 3; away; done
  [[ $parts == *' quick '* ]] && for d in 0 0.1 0.3 0.6 1 2; do for n in $rounds; do go "before $d $n" $A $U > /dev/null; sleep 2.5; hands key 12 cmd; sleep $d; at=$(left); go "quick $d $n ($at still there)" $A $U; sleep 2.5; echo "    windows: $(events "count windows of $US"), processes: $(left)"; away; done; done
  [[ $parts == *' killed '* ]] && for d in 0 0.5 1; do for n in $rounds; do go "before $d $n" $A $U > /dev/null; sleep 2.5; pkill -x hemo; sleep $d; at=$(left); go "killed $d $n ($at still there)" $A $U; sleep 2.5; away; done; done
  [[ $parts == *' full '* ]] && for how in ${FULL:-key kill}; do for d in ${WAITS:-0 1 3}; do for n in $rounds; do go "before $d $n" $A $U > /dev/null; sleep 2; hands key 3 cmd ctrl wait 3000; f=$(events "get value of attribute \"AXFullScreen\" of window 1 of $US"); [ $how = key ] && hands key 12 cmd || pkill -x hemo; for i in $(seq 100); do [ "$(left)" = 0 ] && break; sleep 0.05; done; sleep $d
    (for i in $(seq 160); do echo "$(pgrep -x hemo | wc -l | tr -d ' ')"; sleep 0.1; done) > /tmp/counts & c=$!; LIMIT=15 go "full, $how $d $n (it filled the screen: $f)" $A $U; kill $c 2> /dev/null; echo "    processes of ours from then on, each 0.1 s: $(uniq -c /tmp/counts | awk '{ printf "%sx%s ", $2, $1 }')"
    if ! /tmp/start9 0.1 true > /dev/null && [ "$(events "count windows of $US" 2>&1)" != 1 ]; then echo "    windows: $(events "count windows of $US" | cut -c1-120), in front: $(events 'get name of first process whose frontmost is true')"; go "  once more after that" $A $U; fi; sleep 2; away; done; done; done
  [[ $parts == *' swapped '* ]] && for n in $rounds; do go "before $n" $A $U > /dev/null; sleep 2.5; hands key 12 cmd; unpack; go "swapped $n" $A $U; sleep 2.5; away; done; done
for a in $APPS; do w=$a; for d in ${WAITS:-0 1 3}; do for n in $rounds; do go "before $a $d $n" $a > /dev/null; sleep 2; [ $a = TextEdit ] && hands key 45 cmd wait 1200; hands key 3 cmd ctrl wait 3000 key 12 cmd; for i in $(seq 100); do pgrep -x $a > /dev/null || break; sleep 0.05; done; sleep $d; LIMIT=15 go "$a, full $d $n" $a; sleep 2; hands key 12 cmd wait 1500; pkill -x $a; sleep 1; done; done; done
w=chrome; C='/Applications/Google Chrome.app'; [ -n "$CHROME" ] && { chrome() { start=$(/tmp/start9 ${LIMIT:-60} open -a "$C" --args --user-data-dir=/tmp/c-start --no-first-run --no-default-browser-check --disable-search-engine-choice-screen); }; for d in 0 0.3 1; do for n in $rounds; do chrome; sleep 3; hands key 12 cmd; sleep $d; at=$(pgrep -f 'Google Chrome' | wc -l | tr -d ' '); chrome; echo "  Chrome quick $d $n ($at still there): $start"; sleep 2; pkill -f 'Google Chrome'; sleep 2; done; done; }
[ -n "$TURNS" ] && { python3 - <<'PY' &
import http.server, socketserver, time
class Here(http.server.ThreadingHTTPServer):
    def server_bind(self): socketserver.TCPServer.server_bind(self); self.server_name, self.server_port = '127.0.0.1', 8772
class See(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        open('/tmp/see.log', 'a').write(f'{self.path} {time.time() * 1000:.0f}\n'); d = b'<!doctype html><title>Seen</title><h1>A page</h1><script>requestAnimationFrame(() => requestAnimationFrame(() => fetch("/painted")))</script>'
        self.send_response(200); self.send_header('content-type', 'text/html'); self.send_header('content-length', str(len(d))); self.send_header('cache-control', 'no-store'); self.end_headers(); self.wfile.write(d)
    def log_message(self, *a): pass
Here(('127.0.0.1', 8772), See).serve_forever()
PY
  see=$!; rm -rf "$H" "$H".*; for w in ${WHO:-trial old}; do rm -rf /tmp/m-$w; mkdir /tmp/m-$w; ditto -xk /tmp/$w.zip /tmp/m-$w; done; echo "=== in turns, $os, load$(uptime | sed 's/.*load averages*://')"; : > /tmp/turns.txt
  for n in $(seq 0 $TURNS); do order=${WHO:-trial old}; [ $((n % 2)) = 1 ] && order=$(echo $order | awk '{ for (i = NF; i > 0; i--) printf "%s ", $i }'); for w in $order; do [ -d "$H.$w" ] && mv "$H.$w" "$H"; : > /tmp/see.log; s=$(perl -MTime::HiRes=time -e 'printf "%d", time * 1000'); r=$(/tmp/start9 30 open -a /tmp/m-$w/Hemoglobin.app http://127.0.0.1:8772/start); for i in $(seq 60); do grep -q painted /tmp/see.log && break; sleep 0.05; done
      echo "$n $w ${r%% *} $(awk -v t=$s '/painted/ { print $2 - t; exit }' /tmp/see.log)" >> /tmp/turns.txt; sleep 1.2; away; mv "$H" "$H.$w"; done; done; kill $see
  python3 -c '
import statistics as s
d = {}
for l in open("/tmp/turns.txt"):
    n, w, *v = l.split()
    if n != "0" and len(v) == 2 and v[0] != "none": d.setdefault(w, []).append([int(x) for x in v])
for w, v in d.items(): a, b = ([x[k] for x in v] for k in (0, 1)); print(f"  {w}: {len(v)} starts, the window after {s.median(a):.0f} ms ({min(a)} to {max(a)}), the page painted after {s.median(b):.0f} ms ({min(b)} to {max(b)})")
k = list(d)
if len(k) == 2:
    for i, what in enumerate(("window", "page")): x = [p[i] - q[i] for p, q in zip(d[k[0]], d[k[1]])]; print(f"  {what}: {k[0]} minus {k[1]} in the same round: median {s.median(x):.0f} ms, {k[0]} quicker in {sum(y < 0 for y in x)} of {len(x)}")'; rm -rf /tmp/m-* "$H".*; }
[ -n "$SCREENS" ] && { clang -fobjc-arc -framework Cocoa -Wno-objc-method-access -o /tmp/screen2 $P/screen2.m 2>&1 | grep error; /tmp/screen2 1600 1000 1 0 0 main & screen=$!; sleep 6; /tmp/screen2; for w in ${WHO:-trial old}; do [ -f /tmp/$w.zip ] || continue; rm -rf "$H"; unpack; echo "=== two screens, $w, $os"; go "the first one" $A $U; sleep 2
  for at in '120 130' '1760 60'; do for how in window full; do for n in $(seq ${ROUNDS:-2}); do events "set position of window 1 of $US to {${at/ /, }}" > /dev/null; events "set size of window 1 of $US to {900, 640}" > /dev/null; sleep 1; was=$(place); [ $how = full ] && hands key 3 cmd ctrl wait 3000; hands key 12 cmd; for i in $(seq 100); do [ "$(left)" = 0 ] && break; sleep 0.05; done; sleep 1
    [ -n "$MOVED" ] && { [ "$at" = '120 130' ] && hands click 2400 700 wait 500 || hands click 800 900 wait 500; }; go "$how $n" $A $U; sleep 2; echo "    it was at $was, now $(place)"; screencapture -x -D 1 "$REPO/out/$os-$w-two-$how-${at%% *}-$n-a.png"; screencapture -x -D 2 "$REPO/out/$os-$w-two-$how-${at%% *}-$n-b.png"; [ "$(events "get value of attribute \"AXFullScreen\" of window 1 of $US")" = true ] && hands key 3 cmd ctrl wait 3000; done; done; done; away; done; kill $screen; }
ls ~/Library/Logs/DiagnosticReports 2> /dev/null | grep -i hemo; rm -rf /tmp/m /tmp/t "$H"; true
