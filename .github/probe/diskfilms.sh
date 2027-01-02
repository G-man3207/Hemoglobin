#!/bin/bash
. .github/mac-tools.sh; set +u; P=.github/probe; C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'; which ffmpeg > /dev/null || HOMEBREW_NO_AUTO_UPDATE=1 brew install -q ffmpeg > /dev/null 2>&1
clang -framework CoreAudio -framework CoreFoundation -o /tmp/use-sound $P/use-sound.c 2>&1 | grep error; swiftc -o /tmp/things .github/mac-things.swift 2>&1 | grep error
[ -d /Library/Audio/Plug-Ins/HAL/BlackHole2ch.driver ] || { HOMEBREW_NO_AUTO_UPDATE=1 brew install --quiet blackhole-2ch 2>&1 | tail -1; sudo killall coreaudiod; sleep 4; }; /tmp/use-sound BlackHole | tail -1
D=~/Movies/tried; mkdir -p $D; f() { ffmpeg -v error -nostdin -y "$@" 2>&1 | head -3; }; v() { echo "-f lavfi -i testsrc2=r=30:d=24:s=1280x720 -f lavfi -i sine=f=$1:r=48000:d=24"; }
f $(v 440) -c:v libx264 -preset ultrafast -pix_fmt yuv420p -g 60 -c:a aac $D/1-h264.mp4; f $(v 550) -c:v libx265 -preset ultrafast -x265-params log-level=error:keyint=60 -tag:v hvc1 -pix_fmt yuv420p -c:a aac $D/2-hevc.mp4
f $(v 660) -c:v libvpx-vp9 -deadline realtime -cpu-used 8 -row-mt 1 -g 60 -b:v 2M -c:a libopus $D/3-vp9.webm; f $(v 770) -c:v libx264 -preset ultrafast -pix_fmt yuv420p -g 60 -c:a pcm_s16le $D/5-camera.MOV
curl -fsSL -m 90 -o /tmp/iphone.mov https://fate-suite.ffmpeg.org/hevc/dv84.mov && f -stream_loop 6 -i /tmp/iphone.mov -f lavfi -i sine=f=880:r=48000:d=23 -map 0:v:0 -map 1:a -c:v copy -c:a aac -shortest -tag:v hvc1 $D/4-iphone.MOV
f -f lavfi -i testsrc2=r=30:d=30:s=1280x720,noise=alls=30:allf=t -f lavfi -i sine=f=990:r=48000:d=30 -c:v libx264 -preset ultrafast -pix_fmt yuv420p -g 60 -b:v 40M -minrate 40M -maxrate 40M -bufsize 40M -c:a aac $D/6-large.mp4; f -f lavfi -i testsrc2=r=30:d=24:s=1080x1920 -f lavfi -i sine=f=1210:r=48000:d=24 -c:v libx264 -preset ultrafast -pix_fmt yuv420p -g 60 -c:a aac $D/7-upright.MOV; ls -l $D | awk 'NR > 1 { printf "  %s %.1f MB;", $9, $5 / 1e6 }'; echo
cat > site/ear.html <<'PAGE'
<!doctype html><title>ear</title><p>I listen</p><script>
const past = []; let look, ctx
;(async () => { try {
  let s = await navigator.mediaDevices.getUserMedia({ audio: true }); const d = (await navigator.mediaDevices.enumerateDevices()).find(d => d.kind === 'audioinput' && d.label.includes('BlackHole')); for (const t of s.getTracks()) t.stop()
  s = await navigator.mediaDevices.getUserMedia({ audio: { deviceId: { exact: d.deviceId }, echoCancellation: false, noiseSuppression: false, autoGainControl: false } })
  ctx = new AudioContext; await ctx.resume(); look = ctx.createAnalyser(); look.fftSize = 8192; look.smoothingTimeConstant = 0; ctx.createMediaStreamSource(s).connect(look)
} catch (e) { document.title = `ear: ${e.name}` } })()
setInterval(() => { if (!look) return; const f = new Float32Array(look.frequencyBinCount); look.getFloatFrequencyData(f); let at = 0; for (let i = 1; i < f.length; i++) if (f[i] > f[at]) at = i
  past.push(f[at] < -85 ? '-' : `${Math.round(at * ctx.sampleRate / look.fftSize)}/${Math.round(f[at])}`); if (past.length > 4) past.shift(); document.title = `ear: ${past.join(' ')}` }, 250)
</script>
PAGE
cat > /tmp/differ.py <<'PY'
import struct, subprocess, sys
def points(f):
    subprocess.run(['sips', '-s', 'format', 'bmp', f, '--out', f + '.bmp'], capture_output=True); b = open(f + '.bmp', 'rb').read()
    at, (w, h), bits = struct.unpack_from('<I', b, 10)[0], struct.unpack_from('<ii', b, 18), struct.unpack_from('<H', b, 28)[0]; step = bits // 8; row = (w * step + 3) & ~3
    return [b[at + y * row + x * step:at + y * row + x * step + 3] for y in range(0, abs(h), 4) for x in range(0, w, 4)]
a, b = points(sys.argv[1]), points(sys.argv[2]); n = sum(max(abs(p - q) for p, q in zip(x, y)) > 30 for x, y in zip(a, b)); dark = sum(max(x) < 30 for x in b)
print(f'{100 * n / len(a):.1f} % differ, {100 * dark / len(b):.0f} % black')
PY
asked() { osascript -l JavaScript -e 'ObjC.import("CoreGraphics"); function run() { return ObjC.deepUnwrap(ObjC.castRefToObject($.CGWindowListCopyWindowInfo(1, 0))).filter(w => w.kCGWindowOwnerName === "UserNotificationCenter").map(w => w.kCGWindowBounds).map(b => [b.X, b.Y, b.Width, b.Height].map(Math.round).join(" ")).join("\n") }' 2>&1 | grep '^[0-9]' | head -1; }
hush() { local x y w h; for i in $(seq ${1:-1}); do read -r x y w h <<< "$(asked)"; [ -n "$h" ] && { hands click $((x + 71)) $((y + h - 29)) wait 700; echo "      (macOS asked something at $x $y $w $h)"; } || sleep 0.5; done; }
ear() { events 'get name of window 1 of process "Google Chrome"' | grep -o 'ear:.*' | sed 's/ - Google Chrome.*//' | cut -c1-60; }
clock() { /tmp/things tree 40 | grep -o '“[0-9]*:[0-9][0-9] / [0-9]*:[0-9][0-9]”' | head -1 | tr -d '“”'; }
bar() { /tmp/things tree 40 | grep 'AXSlider' | head -1 | sed -n 's/.* at \([0-9]*\),\([0-9]*\) \([0-9]*\)x\([0-9]*\)$/\2 \4/p' | awk '{ print int($1 + $2 / 2) }'; }
eyes() { read -r x y w h <<< "$(place)"; R="$((x + w / 2 - 260)),$((y + h / 2 - 130)),520,220"; screencapture -x -R $R /tmp/e1.png; sleep 0.7; screencapture -x -R $R /tmp/e2.png; python3 /tmp/differ.py /tmp/e1.png /tmp/e2.png; }
say() { local e; e=$(eyes); sleep 0.5; echo "      $1: $e, $(ear)$(asked | sed 's/^/, AND A QUESTION STANDS THERE: /')"; }
("$C" --user-data-dir=/tmp/c-ear --no-first-run --no-default-browser-check --disable-search-engine-choice-screen --use-fake-ui-for-media-stream --autoplay-policy=no-user-gesture-required --window-size=420,260 --window-position=600,480 http://127.0.0.1:8765/ear.html > /dev/null 2>&1 < /dev/null) & sleep 8
for i in 1 2 3 4 5 6; do events 'tell process "UserNotificationCenter" to click (first button of window 1 whose name is "Allow" or name is "OK")' | grep -q '^button' && break; sleep 0.5; done; sleep 2; echo "  while nothing plays: $(ear)"
case " ${WHO:-old trial} " in *' old '*) curl -fsSL -o /tmp/old.zip https://github.com/G-man3207/Hemoglobin/releases/download/v${OLD:-0.7.1}/Hemoglobin-macos-arm64.zip;; esac
for which in ${WHO:-old trial}; do [ -f /tmp/$which.zip ] || continue; echo "  $which"; rm -rf "$HOME/Library/Application Support/hemo" /tmp/m; mkdir /tmp/m; ditto -xk /tmp/$which.zip /tmp/m; open /tmp/m/Hemoglobin.app; sleep 6
  events "set position of window 1 of $US to {5, 30}" > /dev/null; events "set size of window 1 of $US to {1000, 640}" > /dev/null; sleep 1
  open -a /tmp/m/Hemoglobin.app $D/1-h264.mp4; hush 12; hands key 13 cmd wait 900
  for x in $(ls $D); do echo "    $x"; t=$(date +%s); open -a /tmp/m/Hemoglobin.app $D/$x; sleep 2.6; hush 2; title '      opened'; say 'opened'; shot "$which-$x-0"; read -r x0 y0 w0 h0 <<< "$(place)"; M="$((x0 + w0 / 2)) $((y0 + h0 / 2))"; hands click $M wait 1600; say 'after a click'; shot "$which-$x-1"; hands click $M wait 900; say 'after another one'; hands click $M wait 900; say 'and one more'
    t0=$(clock); hands click $((x0 + w0 * 7 / 10)) $(bar) wait 1300; say "after a jump from $t0 to $(clock)"; shot "$which-$x-2"; echo "      processes for films: $(pgrep -f -- '--films' | wc -l | tr -d ' '); memory of its page: $(ps -axo rss,command | grep '[h]emo --page' | sort -rn | head -1 | awk '{ printf "%.0f MB", $1 / 1024 }')"; hands key 13 cmd wait 700; done
  sleep 1; echo "    all closed: $(ear)"; hands key 12 cmd wait 2500; pkill -x hemo; sleep 1; done
pkill -f 'Google Chrome'; ls ~/Library/Logs/DiagnosticReports 2>/dev/null | grep -i hemo; rm -rf /tmp/m $D /tmp/c-ear "$HOME/Library/Application Support/hemo"; true
