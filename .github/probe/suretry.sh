#!/bin/bash
. .github/mac-tools.sh; set +u; which ffmpeg > /dev/null || HOMEBREW_NO_AUTO_UPDATE=1 brew install -q ffmpeg > /dev/null 2>&1; mkdir -p site/sure /tmp/disk; f() { ffmpeg -v error -nostdin -y "$@" 2>&1 | head -3; }
f -f lavfi -i testsrc2=r=30:d=8:s=1280x720 -f lavfi -i sine=r=48000:d=8 -c:v libx265 -preset ultrafast -x265-params log-level=error:keyint=30 -tag:v hvc1 -pix_fmt yuv420p -c:a aac site/sure/hvc1.mp4; f -i site/sure/hvc1.mp4 -c copy site/sure/hvc1.mov; f -f lavfi -i testsrc2=r=30:d=8:s=1280x720 -c:v libx264 -preset ultrafast -pix_fmt yuv420p site/sure/plain.mp4
f -f lavfi -i testsrc2=r=30:d=60:s=1280x720 -f lavfi -i sine=r=48000:d=60 -c:v libx264 -preset ultrafast -pix_fmt yuv420p -c:a pcm_s16le /tmp/disk/camera.mov; f -f lavfi -i testsrc2=r=30:d=25:s=1920x1080 -f lavfi -i sine=r=48000:d=25 -c:v libx265 -preset ultrafast -x265-params log-level=error:keyint=30 -tag:v hvc1 -pix_fmt yuv420p -c:a aac /tmp/disk/small.mov
python3 - <<'P'
import struct
d = open('/tmp/disk/small.mov', 'rb').read(); hole = 250_000_000; parts = []; at = 0
while at < len(d):
    n, k = struct.unpack('>I4s', d[at:at + 8]); parts.append((k, d[at:at + n])); at += n
def walk(b):
    out = b''; at = 0
    while at < len(b):
        n, k = struct.unpack('>I4s', b[at:at + 8]); x = b[at + 8:at + n]
        if k in (b'moov', b'trak', b'mdia', b'minf', b'stbl'): x = walk(x)
        if k == b'stco': c = struct.unpack('>I', x[4:8])[0]; x = x[:8] + b''.join(struct.pack('>I', p + hole) for p in struct.unpack(f'>{c}I', x[8:8 + 4 * c]))
        out += struct.pack('>I4s', len(x) + 8, k) + x; at += n
    return out
with open('/tmp/disk/large.mov', 'wb') as f:
    f.write(parts[0][1]); f.write(struct.pack('>I4s', hole, b'free') + bytes(hole - 8))
    for k, b in parts[1:]: f.write(walk(b) if k == b'moov' else b)
P
ls -l site/sure /tmp/disk | cut -c20-; cp /tmp/disk/small.mov /tmp/disk/IMG_0001.MOV
echo '<!doctype html><title>types</title><script>const t = "video/mp4; codecs=\"hvc1.1.6.L93.B0\"", v = document.createElement("video"), all = []; const say = () => { const x = `${v.canPlayType(t) || "no"} ${MediaSource.isTypeSupported(t)}`; if (all.at(-1)?.split(" at ")[0] !== x) all.push(`${x} at ${Math.round(performance.now())}`); document.title = `types ${all.join(", ")}; .mov ${v.canPlayType("video/quicktime") || "no"}` }; say(); setInterval(say, 100)</script>' > site/types.html
echo '<!doctype html><title>first</title><video id=v muted playsinline style="width: 640px"></video><script>const q = new URLSearchParams(location.search), s = document.createElement("source"); s.src = "sure/" + q.get("f"); if (q.has("t")) s.type = q.get("t"); v.append(s); if (q.has("and")) { const x = document.createElement("source"); x.src = "sure/" + q.get("and"); v.append(x) } s.onerror = () => document.title += " <source> ERROR"; v.onerror = () => document.title = `first ERROR ${v.error.code} ${v.error.message}`; v.requestVideoFrameCallback(() => document.title = `first picture of ${v.currentSrc.split("/").pop()} after ${Math.round(performance.now())} ms, ${v.duration.toFixed(1)} s`); v.play().catch(e => document.title += " " + e.name)</script>' > site/firstfilm.html
[ -f /tmp/trial.zip ] || { make_app; ditto -ck --keepParent out/Hemoglobin.app /tmp/trial.zip; rm -rf out/Hemoglobin.app; }; curl -fsSL -o /tmp/old.zip https://github.com/G-man3207/Hemoglobin/releases/download/v${OLD:-0.7.1}/Hemoglobin-macos-arm64.zip
H="$HOME/Library/Application Support/hemo"; name() { events "get name of window 1 of $US" | sed 's/ — Hemoglobin//' | cut -c1-240; }; go() { hands key 37 cmd wait 250 type "$1" key 36; }; begin() { rm -rf /tmp/m; mkdir /tmp/m; ditto -xk /tmp/$1.zip /tmp/m; }; quit() { hands key 12 cmd wait 2000; pkill -x hemo; sleep 0.5; }
U=http://127.0.0.1:8765
for which in ${WHO:-old trial}; do echo "=== $which"; begin $which; rm -rf "$H"
  echo '--- what a page hears, from the very first start on'; open -a /tmp/m/Hemoglobin.app $U/types.html; for i in 1 2 3 4 5 6 7 8 9 10; do sleep 1; echo "  $i s: $(name); $(pgrep -f -- '--films' | wc -l | tr -d ' ') process"; done
  ls -l "$H/default/chip" 2>/dev/null | cut -c1-60; head -1 "$H/default/chip" 2>/dev/null; quit
  open -a /tmp/m/Hemoglobin.app $U/types.html; sleep 3; echo "  a second start: $(name); $(pgrep -f -- '--films' | wc -l | tr -d ' ') process"; quit
  echo '--- how soon a film shows'; for i in 1 2 3; do rm -rf "$H"; open -a /tmp/m/Hemoglobin.app "$U/firstfilm.html?f=hvc1.mp4"; sleep 5; echo "  HEVC, right after the first start: $(name)"; go "$U/firstfilm.html?f=hvc1.mp4&n=$i"; sleep 3; echo "  HEVC, again: $(name)"; go "$U/firstfilm.html?f=plain.mp4&n=$i"; sleep 2.5; echo "  H.264: $(name)"; quit; done
  echo '--- pages with one <source>'; open -a /tmp/m/Hemoglobin.app $U/second.html; sleep 5; for q in 'f=hvc1.mov&t=video/quicktime' 'f=hvc1.mp4&t=video/mp4;%20codecs=%22hvc1%22' 'f=hvc1.mp4&t=video/mp4;%20codecs=%22hvc1.1.6.L93.B0,mp4a.40.2%22' 'f=hvc1.mov&t=video/quicktime&and=plain.mp4'; do go "$U/firstfilm.html?$q"; sleep 3.5; echo "  $q: $(name)"; done
  F=$(pgrep -f -- '--films' | head -1); echo "--- what the process with the chip holds"; [ -n "$F" ] && { sudo lsof -n -p $F 2>/dev/null | awk 'NR > 1 && $4 !~ /cwd/ { print "  " $4, $5, $9 }' | grep -v "/usr/lib/dyld\|Hemoglobin.app/Contents/MacOS/hemo" | sort | uniq -c | head -24; echo "  mach: $(sudo lsmp -p $F 2>/dev/null | grep -c 'send')"; sudo lsmp -p $F 2>/dev/null | grep -i 'send' | awk '{ $1 = ""; print }' | cut -c1-170 | sort | uniq -c | sort -rn | head -40; }
  quit; echo '--- from the disk'; for x in IMG_0001.MOV camera.mov large.mov; do open -a /tmp/m/Hemoglobin.app /tmp/disk/$x; sleep 5; echo "  $x: $(name)"; shot "$which-$x-1"; hands key 49 wait 1800; shot "$which-$x-2"; done; quit; done
rm -rf /tmp/m /tmp/disk "$H"; ls ~/Library/Logs/DiagnosticReports 2>/dev/null | grep -i hemo; true
