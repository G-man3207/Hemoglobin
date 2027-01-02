#!/bin/bash
. .github/mac-tools.sh; set +u; head -c 3000000 /dev/urandom > site/sea.bin
cat > site/saveas.html <<'PAGE'
<!doctype html><html lang=en><meta charset=utf-8><title>saveas</title><script>function make() { const a = document.createElement('a'); a.href = URL.createObjectURL(new Blob(['made by the page'])); a.download = 'Grüße aus Åre.txt'; a.click() }</script><style>a, button { position: absolute; left: 40px; width: 200px; height: 40px; background: #cde }</style>
<a href="sea.bin" download style="top: 40px">sea</a><a href="http://127.0.0.1:8768/slow.bin" style="top: 100px">slow</a><button style="top: 160px" onclick="make()">made</button>
<a href="second.html" download="../../a:b/c.txt" style="top: 220px">bad name</a><script>const files = (...names) => { for (const name of names) { const a = document.createElement('a'); a.href = URL.createObjectURL(new Blob([name])); a.download = name; a.click() } }</script><button style="top: 280px" onclick="files('one.txt', 'two.txt')">two files</button><button style="top: 340px" onclick="files('a.txt', 'b.txt', 'c.txt')">three files</button>
PAGE
python3 -c '
import http.server, time
class H(http.server.BaseHTTPRequestHandler):
    def do_GET(s):
        s.send_response(200); s.send_header("content-type", "application/octet-stream"); s.send_header("content-disposition", "attachment; filename=slow.bin"); s.send_header("content-length", "600000"); s.end_headers()
        for i in range(12): s.wfile.write(b"x" * 50000); s.wfile.flush(); time.sleep(0.6)
    def handle(s):
        try: super().handle()
        except OSError: pass
    def log_message(s, *a): pass
http.server.ThreadingHTTPServer(("127.0.0.1", 8768), H).serve_forever()' & slow=$!; trap 'kill $slow $server 2>/dev/null; pkill hemo; cp ~/Library/Logs/DiagnosticReports/*hemo* out/ 2>/dev/null' EXIT
[ -f /tmp/trial.zip ] || [ ! -f hemo ] || { make_app; ditto -ck --keepParent out/Hemoglobin.app /tmp/trial.zip; rm -rf out/Hemoglobin.app; }
profile="$HOME/Library/Application Support/hemo/default"; rm -rf "$HOME/Library/Application Support/hemo" /tmp/m; mkdir -p "$profile" /tmp/m; echo on > "$profile/ask-save"; ditto -xk /tmp/trial.zip /tmp/m; open /tmp/m/Hemoglobin.app; sleep 6
W=$US; go() { hands key 37 cmd wait 300 type "http://127.0.0.1:8765/saveas.html" key 36 wait 1300; events "set position of window 1 of $W to {5, 30}" > /dev/null; events "set size of window 1 of $W to {900, 640}" > /dev/null; sleep 0.6; }
panel() { sleep ${2:-1.6}; echo "  $1: sheets $(events "count sheets of window 1 of $W") for \"$(events "get value of text field 1 of sheet 1 of window 1 of $W" | sed 's/.*error.*/none/' | cut -c1-40)\", the keyboard has \"$(events "get value of value of attribute \\"AXFocusedUIElement\\" of $W" | sed 's/.*error.*/none/' | cut -c1-60)\""; }
have() { sleep ${2:-1}; echo "    $1: Downloads: $(ls -A ~/Downloads | grep -v '^\.DS\|^\.local' | tr '\n' ';') Desktop: $(ls -A ~/Desktop | grep -v '^\.DS\|^\.local' | tr '\n' ';')"; }
rm -rf ~/Downloads/* ~/Desktop/*; go; O=$((30 + 81))
hands click 140 $((O + 60)); panel 'a link'; shot saveas-link; hands key 36; have 'Return'; cmp site/sea.bin ~/Downloads/sea.bin && echo '    the same bytes'; xattr ~/Downloads/sea.bin | tr '\n' ' '; echo
hands click 140 $((O + 60)); panel 'the same link again'; hands key 0 cmd type 'sea.bin' wait 200 key 36 wait 900; shot saveas-replace; echo "    macOS asks: $(events "get name of every button of sheet 1 of sheet 1 of window 1 of $W" | cut -c1-90)"; events "click button \"Replace\" of sheet 1 of sheet 1 of window 1 of $W" > /dev/null; have 'after Replace'; cmp site/sea.bin ~/Downloads/sea.bin && echo '    the same bytes'
hands click 140 $((O + 60)); panel 'once more'; hands key 53; have 'Escape'; shot saveas-escape
hands click 140 $((O + 60)); panel 'for the desktop'; hands key 2 cmd wait 600 key 36; have 'Command+D and Return'
hands click 140 $((O + 180)); panel 'made by the page'; hands key 36; have 'Return'; cat ~/Downloads/Gr*.txt; echo
hands click 140 $((O + 240)); panel 'a name with slashes'; hands key 36; have 'Return'
hands click 140 $((O + 120)); panel 'a slow one'; have 'before the answer' 0; hands key 0 cmd type 'late.bin' wait 200 key 36; have 'right after Return'; have 'and 8 s later' 8; ls -la ~/Downloads/late.bin | awk '{ print "    " $5 }'
hands click 140 $((O + 300)); panel 'two files at once, made by a script'; shot saveas-two-files; hands key 53; panel 'after Escape for the first'; have 'then' 0; hands key 36; have 'and Return for the second' 2; panel 'after both' 1
hands click 140 $((O + 360)); panel 'three files at once'; hands key 53; panel 'after one Escape'; hands key 53; panel 'after two: the third is not asked any more'; have 'then' 0; shot saveas-three; hands key 53 wait 300
hands click 140 $((O + 60)); panel 'before Command+W'; hands key 13 cmd wait 1200; panel 'after Command+W' 0; have 'then'; hands key 53 wait 500 key 45 cmd wait 1500; echo "    windows: $(events "count windows of $W")"; go; hands click 140 $((O + 60)); panel 'in the next window'; hands key 53 wait 500
hands key 53 wait 300; events "set position of window 1 of $W to {5, 30}" > /dev/null; events "set size of window 1 of $W to {500, 600}" > /dev/null; hands key 45 cmd wait 1800; go; events "set position of window 1 of $W to {512, 30}" > /dev/null; events "set size of window 1 of $W to {505, 600}" > /dev/null; sleep 0.8
sheets() { echo "    $1: $(events "tell $W to get {position, count of sheets} of every window" | cut -c1-120)"; }
sheets 'two windows'; hands click 250 560 wait 500 key 31 cmd wait 1800; sheets 'Command+O in A'; hands click 850 560 wait 500 click 652 $((O + 60)) wait 1800; sheets 'and a link that asks in B'; shot saveas-two; hands click 250 45 wait 500 key 53 wait 2200; sheets 'A closes its list'; shot saveas-two-after; hands key 36; have 'Return' 2
hands key 53 wait 300; echo "    windows: $(events "count windows of $W")"; hands key 13 cmd wait 900; events "set size of window 1 of $W to {900, 640}" > /dev/null; events "set position of window 1 of $W to {5, 30}" > /dev/null; sleep 0.8; go
hands click 140 $((O + 60)); panel 'before Command+Q'; hands key 12 cmd wait 2500; have 'after it'; shot saveas-quit; hands key 53 wait 600 key 12 cmd wait 2500; echo "  so many are left: $(pgrep -x hemo | wc -l | tr -d ' ')"; have 'at the end' 0; pkill -x hemo
rm -rf /tmp/m "$HOME/Library/Application Support/hemo" ~/Downloads/* ~/Desktop/*; true
