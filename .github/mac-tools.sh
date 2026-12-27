# What mac-window.sh and mac-home.sh have in common: a website, hands and eyes, and an app. Pictures of the screen go to out/.
set -u
mkdir -p out site
sw_vers
cat > site/index.html <<'PAGE'
<!doctype html><html lang=en><title>Tasks</title><style>body { font: 16px system-ui; margin: 24px } p { margin: 6px 0 } .long { height: 3000px; background: linear-gradient(#fff, #9cf) }</style>
<h1 onclick="this.requestPointerLock()">Tasks</h1><form onsubmit="event.preventDefault(); done.textContent = n.value; n.value = ''"><input id=n aria-label=New> <button>Add</button> <b id=done></b></form>
<textarea id=t cols=40 rows=3></textarea> <button onclick="document.documentElement.requestFullscreen()">Fill the screen</button> <a href="/second.html">A link</a> <a href="/second.html" download=second.txt>Keep it</a> <a href="mailto:me@example.com">Write</a>
<p style="font-size: 32px">😀 Grüße, 日本語</p><div class=long></div>
<script>
// The title of the window tells what the page has heard.
let last = [], told = 0
const say = text => { last.push(text); last = last.slice(-6); clearTimeout(told); told = setTimeout(() => { document.title = last.join(' | ') + ` [${n.value}] [${t.value.replace(/\n/g, '↩')}] ${Math.round(scrollY)} ${innerWidth}x${innerHeight}@${devicePixelRatio}` }, 60) }
const mods = e => ['ctrl', 'alt', 'shift', 'meta'].filter(m => e[m + 'Key']).join('+')
for (const type of ['keydown', 'keyup', 'mousedown', 'mouseup', 'contextmenu', 'compositionstart', 'compositionend', 'paste', 'copy']) addEventListener(type, e => say(`${type} ${e.key ?? e.button ?? e.data ?? ''} ${mods(e)}`.trim()), true)
addEventListener('wheel', e => say(`wheel ${e.deltaX},${e.deltaY} ${mods(e)}`.trim()))
for (const type of ['scroll', 'resize', 'fullscreenchange', 'focus', 'blur']) addEventListener(type, () => say(type))
document.addEventListener('visibilitychange', () => say(document.visibilityState))
document.addEventListener('pointerlockchange', () => say(document.pointerLockElement ? 'held' : 'free'))
addEventListener('mousemove', e => { if (document.pointerLockElement) say(`${e.movementX},${e.movementY}`) })
</script>
PAGE
echo '<!doctype html><title>Second</title><h1>Second</h1>' > site/second.html
python3 -c '
import functools, http.server, socketserver
class Here(http.server.ThreadingHTTPServer):
    # Without looking for the name of this computer: macOS 26 asks over our window whether Python may look around in the network.
    def server_bind(self):
        socketserver.TCPServer.server_bind(self)
        self.server_name, self.server_port = "127.0.0.1", 8765
Here(("127.0.0.1", 8765), functools.partial(http.server.SimpleHTTPRequestHandler, directory="site")).serve_forever()' > /dev/null 2>&1 &
server=$!
# The next script wants the same port.
trap 'kill $server; wait $server; pkill hemo; cp ~/Library/Logs/DiagnosticReports/*hemo* out/ 2>/dev/null' EXIT
for i in $(seq 90); do curl -s -m 2 -o /dev/null http://127.0.0.1:8765/ && break; sleep 0.5; done; [ $i -lt 9 ] || echo "the website answered after $i tries"
n=0
shot() { n=$((n + 1)); screencapture -C -x ${2:-} "out/$(printf %02d $n)-$1.png" || echo "no picture of $1"; }
hands() { osascript -l JavaScript .github/mac-hands.js "$@"; }
events() { osascript -e "tell application \"System Events\" to $1" 2>&1; }
US='(first process whose name is "hemo" and background only is false)'
# What the window in front is called: the page writes there what it heard.
title() { sleep 0.4; echo "$1: $(events "get name of window 1 of $US" | sed 's/ — Hemoglobin//')"; }
place() { events "get {position, size} of window 1 of $US" | tr -d ,; }
# A place in the window in front, wherever that is now.
at() { read -r x y w h <<< "$(place)"; echo $((x + $1)) $((y + $2)); }
corner() { read -r x y w h <<< "$(place)"; echo $((x + w - $1)) $((y + h - $1)); }
# Says yes to a question of macOS, once it is there.
allow() {
  for i in $(seq 24); do
    for asks in UserNotificationCenter CoreServicesUIAgent universalAccessAuthWarn; do events "tell process \"$asks\" to click button \"Allow\" of window 1" | grep -q '^button' && { sleep 1; return; }; done
    sleep 0.5
  done
  echo "nobody asked. Windows are of: $(events 'get name of every process whose (count of windows) > 0')"
}
# out/Hemoglobin.app, much as tools/pack.py makes it.
make_app() {
  local app=out/Hemoglobin.app/Contents; mkdir -p $app/MacOS; cp hemo $app/MacOS/hemo
  printf '<?xml version="1.0"?><plist version="1.0"><dict><key>CFBundleIdentifier</key><string>io.hemoglobin.hemo</string><key>CFBundleName</key><string>Hemoglobin</string><key>CFBundleExecutable</key><string>hemo</string><key>CFBundlePackageType</key><string>APPL</string><key>NSHighResolutionCapable</key><true/><key>NSCameraUsageDescription</key><string>For websites that you let use it.</string><key>NSMicrophoneUsageDescription</key><string>For websites that you let use it.</string><key>CFBundleURLTypes</key><array><dict><key>CFBundleURLName</key><string>Website</string><key>CFBundleURLSchemes</key><array><string>http</string><string>https</string></array></dict></array></dict></plist>' > $app/Info.plist
  printf '<?xml version="1.0"?><plist version="1.0"><dict><key>com.apple.security.device.camera</key><true/><key>com.apple.security.device.audio-input</key><true/></dict></plist>' > /tmp/rights.plist
  codesign --force --sign - --options runtime --entitlements /tmp/rights.plist out/Hemoglobin.app
}
