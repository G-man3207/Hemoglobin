#!/bin/bash
. .github/mac-tools.sh; set +u; C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'; which ffmpeg > /dev/null || HOMEBREW_NO_AUTO_UPDATE=1 brew install -q ffmpeg > /dev/null 2>&1
mkdir -p site/real; curl -fsSL -m 90 -o site/real/iphone.mov https://fate-suite.ffmpeg.org/hevc/dv84.mov; ffmpeg -v error -nostdin -y -f lavfi -i testsrc2=r=30:d=6:s=1280x720 -c:v libx265 -preset ultrafast -x265-params log-level=error:keyint=30 -tag:v hvc1 -pix_fmt yuv420p -an site/real/hvc1.mp4; ffmpeg -v error -nostdin -y -i site/real/hvc1.mp4 -c copy -tag:v hev1 site/real/hev1.mp4
cat > site/real/page.html <<'PAGE'
<!doctype html><html lang=en><meta charset=utf-8><title>real</title><style>body { margin: 0; font: 14px system-ui } video { width: 640px; height: 360px; background: #222; display: block }</style><video id=v controls></video><p id=p></p><script>
const said = []; const q = location.search.slice(1); for (const t of ['loadstart', 'durationchange', 'loadedmetadata', 'loadeddata', 'canplay', 'playing', 'waiting', 'stalled', 'suspend', 'error', 'ended']) v.addEventListener(t, () => said.push(t))
setInterval(() => { const t = `${q.split('/').pop()}: ${v.videoWidth}x${v.videoHeight}, ${isNaN(v.duration) ? 'no duration' : v.duration.toFixed(2) + ' s'}, at ${v.currentTime.toFixed(2)}, ready ${v.readyState}, net ${v.networkState}${v.error ? ', ERROR ' + v.error.code + ' ' + v.error.message : ''} [${said.slice(-5)}]`; document.title = t; p.innerText = t }, 300); v.src = q
</script>
PAGE
python3 -c '
import http.server, os, re
class H(http.server.SimpleHTTPRequestHandler):
    def do_GET(s):
        p = "site" + s.path.split("?")[0]
        if not os.path.isfile(p): return s.send_error(404)
        d = open(p, "rb").read(); m = re.match(r"bytes=(\d+)-(\d*)", s.headers.get("range") or ""); a, b = (int(m[1]), int(m[2] or len(d) - 1)) if m else (0, len(d) - 1)
        s.send_response(206 if m else 200); s.send_header("content-type", "video/quicktime" if p.endswith("mov") else "video/mp4"); s.send_header("accept-ranges", "bytes")
        if m: s.send_header("content-range", f"bytes {a}-{b}/{len(d)}")
        s.send_header("content-length", str(b - a + 1)); s.end_headers(); s.wfile.write(d[a:b + 1])
    def handle(s):
        try: super().handle()
        except OSError: pass
    def log_message(s, *a): pass
http.server.ThreadingHTTPServer(("127.0.0.1", 8767), H).serve_forever()' & ranges=$!; trap 'kill $ranges $server 2>/dev/null; pkill hemo' EXIT; sleep 1
[ -f /tmp/trial.zip ] || [ ! -f hemo ] || { make_app; ditto -ck --keepParent out/Hemoglobin.app /tmp/trial.zip; rm -rf out/Hemoglobin.app; }
said() { sleep ${2:-1}; echo "    $1: $(events "get name of window 1 of $W" | sed 's/ — Hemoglobin//; s/ - Google Chrome.*//' | cut -c1-260); $(pgrep -f -- '--films' | wc -l | tr -d ' ') process"; shot "$which-$(tr -c 'a-z0-9\n' '-' <<< "$1" | cut -c1-40)"; }
for which in ${WHO:-trial chrome safari}; do for kill in '' 1; do [ -n "$kill" ] && [ $which != trial ] && continue; echo "  $which${kill:+, and nothing can unpack it}"
  case $which in chrome) W='process "Google Chrome"'; ("$C" --user-data-dir=/tmp/c-real --no-first-run --no-default-browser-check --disable-search-engine-choice-screen http://127.0.0.1:8765/second.html > /dev/null 2>&1 < /dev/null) & sleep 10; O=(open -a 'Google Chrome');;
    safari) W='process "Safari"'; open -a Safari http://127.0.0.1:8765/second.html; sleep 8; O=(open -a Safari);;
    *) W=$US; rm -rf "$HOME/Library/Application Support/hemo" /tmp/m; mkdir /tmp/m; ditto -xk /tmp/$which.zip /tmp/m; open /tmp/m/Hemoglobin.app; sleep 6; O=(open -a /tmp/m/Hemoglobin.app);; esac
  [ -n "$kill" ] && { (while :; do pkill -9 -f -- '--films'; sleep 0.05; done) & killer=$!; }
  events "set position of window 1 of $W to {5, 30}" > /dev/null; events "set size of window 1 of $W to {900, 660}" > /dev/null
  for f in iphone.mov hvc1.mp4 hev1.mp4; do for from in http://127.0.0.1:8767/real http://127.0.0.1:8765/real; do "${O[@]}" "http://127.0.0.1:8765/real/page.html?$from/$f"; sleep 2.5; said "$f, $([[ $from = *8767* ]] && echo ranges || echo 'no ranges')"; hands key 48 wait 300 key 49; said "$f, and a space on the controls" 1.6; done; done
  cp site/real/iphone.mov ~/Desktop/IMG_0001.MOV; "${O[@]}" ~/Desktop/IMG_0001.MOV; said 'the iPhone file from the disk' 3; hands key 49; said 'and the space bar' 2; read -r x y w h <<< "$(place 2> /dev/null)"; hands click 450 350 wait 1500; said 'and a click into the middle' 0.5
  [ -n "$kill" ] && kill $killer 2> /dev/null; case $which in chrome) pkill -f 'Google Chrome'; sleep 1; rm -rf /tmp/c-real;; safari) pkill -x Safari;; *) hands key 12 cmd wait 1500; pkill -x hemo;; esac; sleep 2; done; done; ls ~/Library/Logs/DiagnosticReports 2>/dev/null | grep -i hemo; rm -rf /tmp/m "$HOME/Library/Application Support/hemo" ~/Desktop/IMG_0001.MOV; true
