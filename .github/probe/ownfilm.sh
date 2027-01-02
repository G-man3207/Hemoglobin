#!/bin/bash
. .github/mac-tools.sh; set +u; P=.github/probe; which ffmpeg > /dev/null || HOMEBREW_NO_AUTO_UPDATE=1 brew install -q ffmpeg > /dev/null 2>&1
clang -framework CoreAudio -framework CoreFoundation -o /tmp/use-sound $P/use-sound.c 2>&1 | grep error; clang -framework CoreAudio -framework CoreFoundation -o /tmp/hear $P/hear.c 2>&1 | grep error; swiftc -o /tmp/things .github/mac-things.swift 2>&1 | grep error
[ -d /Library/Audio/Plug-Ins/HAL/BlackHole2ch.driver ] || { HOMEBREW_NO_AUTO_UPDATE=1 brew install --quiet blackhole-2ch 2>&1 | tail -1; sudo killall coreaudiod; sleep 4; }; /tmp/use-sound BlackHole | tail -1
mkdir -p site/own; f() { ffmpeg -v error -nostdin -y "$@" 2>&1 | head -3; }; v() { echo "-f lavfi -i testsrc2=r=30:d=40:s=${2:-1280x720} -f lavfi -i sine=f=$1:r=48000:d=40"; }
f $(v 440) -c:v libx264 -preset ultrafast -pix_fmt yuv420p -g 60 -c:a aac -movflags +faststart site/own/h264.mp4; f $(v 550) -c:v libx265 -preset ultrafast -x265-params log-level=error:keyint=60 -tag:v hvc1 -pix_fmt yuv420p -c:a aac -movflags +faststart site/own/hevc.mp4
f $(v 660) -c:v libvpx-vp9 -deadline realtime -cpu-used 8 -row-mt 1 -g 60 -b:v 2M -c:a libopus site/own/vp9.webm; f -f lavfi -i sine=f=770:r=44100:d=60 site/own/song.mp3; f -f lavfi -i sine=f=880:r=44100:d=60 site/own/song.wav; ls -l site/own | awk 'NR > 1 { printf "  %s %.1f MB;", $9, $5 / 1e6 }'; echo
echo '<!doctype html><title>Links</title><body style="margin: 0; font: 40px/80px system-ui"><a href="/own/h264.mp4" style="display: block">A film</a><a href="/own/song.mp3" style="display: block">A song</a>' > site/links.html
cat > site/around.html <<'PAGE'
<!doctype html><title>Around</title><body style="margin: 0"><button id=b style="width: 640px; height: 360px; font-size: 40px">Play it</button><script>
b.onclick = () => { const f = document.createElement('iframe'); f.allow = location.search === '?no' ? '' : 'autoplay'; f.width = 640; f.height = 360; f.src = 'http://localhost:8765/inner.html'; b.replaceWith(f) }
onmessage = e => { if (typeof e.data === 'string') document.title = `The frame: ${e.data}` }</script>
PAGE
cat > site/inner.html <<'PAGE'
<!doctype html><title>Inner</title><body style="margin: 0"><video id=v src="/own/h264.mp4" width=640 height=360 playsinline></video><script>
let said = 'waits'; v.play().then(() => said = 'plays', e => said = e.name)
setInterval(() => parent.postMessage(`${said}, ${v.paused ? 'stands' : 'runs'} at ${v.currentTime.toFixed(1)}, ${v.muted ? 'mute' : 'loud'}`, '*'), 200)</script>
PAGE
cat > site/inpage.html <<'PAGE'
<!doctype html><title>In a page</title><body style="margin: 0"><video id=v controls width=640 height=360></video><script>v.src = '/own/' + location.search.slice(1); setInterval(() => document.title = `In a page: ${v.paused ? 'stands' : 'runs'} at ${v.currentTime.toFixed(1)}, ${v.videoWidth}x${v.videoHeight}, ${v.error ? 'ERROR ' + v.error.message : 'right'}, y ${scrollY}`, 200)</script><p style="height: 3000px">More
PAGE
cat > /tmp/differ.py <<'PY'
import struct, subprocess, sys
def points(f):
    subprocess.run(['sips', '-s', 'format', 'bmp', f, '--out', f + '.bmp'], capture_output=True); b = open(f + '.bmp', 'rb').read()
    at, (w, h), bits = struct.unpack_from('<I', b, 10)[0], struct.unpack_from('<ii', b, 18), struct.unpack_from('<H', b, 28)[0]; step = bits // 8; row = (w * step + 3) & ~3
    return [b[at + y * row + x * step:at + y * row + x * step + 3] for y in range(0, abs(h), 4) for x in range(0, w, 4)]
a, b = points(sys.argv[1]), points(sys.argv[2]); n = sum(max(abs(p - q) for p, q in zip(x, y)) > 30 for x, y in zip(a, b)); print('moves' if n * 1000 > len(a) else 'stands')
PY
hush() { for i in 1 2 3; do events 'tell process "UserNotificationCenter" to get value of static text 1 of window 1' | grep -q 'local networks\|icrophone' || return; asked=$((asked + 1)); events 'tell process "UserNotificationCenter" to click (first button of window 1 whose name starts with "Don")' > /dev/null; sleep 0.6; done; }
clock() { /tmp/things tree 40 | grep -o '“[0-9]*:[0-9][0-9] / [0-9]*:[0-9][0-9]”' | head -1 | tr -d '“”'; }
bar() { /tmp/things tree 40 | grep 'AXSlider' | head -1 | sed -n 's/.* at \([0-9]*\),\([0-9]*\) \([0-9]*\)x\([0-9]*\)$/\1 \2 \3 \4/p' | awk '{ print int($1 + $3 * '${1:-0.5}'), int($2 + $4 / 2) }'; }
eyes() { read -r x y w h <<< "$(place)"; R="$((x + w / 2 - 260)),$((y + h / 2 - 130)),520,220"; screencapture -x -R $R /tmp/e1.png; sleep 0.7; screencapture -x -R $R /tmp/e2.png; python3 /tmp/differ.py /tmp/e1.png /tmp/e2.png; }
ear() { perl -e 'alarm shift; exec @ARGV' 6 /tmp/hear BlackHole ${1:-0.75} 2>/dev/null | cut -c1-34 | sed 's/(Hz.*//'; }
say() { hush; local e; e=$(eyes); hush; echo "    $1: $e, clock $(clock), heard $(ear)"; }
go() { hands key 37 cmd wait 300 type "$1" key 36 wait ${2:-1500}; }
name() { events "get name of window 1 of $US" | sed 's/ — Hemoglobin//' | cut -c1-120; }
U=http://127.0.0.1:8765; H="$HOME/Library/Application Support/hemo"; A=/tmp/m/Hemoglobin.app
for which in ${WHO:-old trial}; do [ -f /tmp/$which.zip ] || continue; echo "=== $which"; asked=0; rm -rf "$H" /tmp/m; mkdir /tmp/m; ditto -xk /tmp/$which.zip /tmp/m; $A/Contents/MacOS/hemo --version; open $A; sleep 6; events "set position of window 1 of $US to {5, 30}" > /dev/null; events "set size of window 1 of $US to {1000, 700}" > /dev/null; sleep 1
  go $U/own/h264.mp4 1200; hush; hands key 13 cmd wait 800; [ "$(events "count windows of $US")" = 0 ] && { events "click menu item \"New Window\" of menu 1 of menu bar item \"File\" of menu bar 1 of $US" > /dev/null; sleep 1.5; }
  for x in h264.mp4 hevc.mp4 vp9.webm song.mp3 song.wav; do echo "  $x by its address"; hands key 17 cmd wait 500; go $U/own/$x 1800; say 'nothing touched'; shot "$which-$x"; hands key 49 wait 700; say 'Space'; hands key 49 wait 700; say 'Space again'
    b=$(bar 0.7); [ -n "$b" ] && { hands click $b wait 700; say 'a click on the line'; hands key 49 wait 700; say 'then Space'; hands key 49 wait 300; }; read -r x0 y0 w0 h0 <<< "$(place)"; hands click $((x0 + 6)) $((y0 + h0 - 40)) wait 600; say 'a click beside it'; hands key 49 wait 700; say 'then Space'; hands key 13 cmd wait 600; done
  echo '  by a link'; hands key 17 cmd wait 500; go $U/links.html 1200; hands click $(at 60 110) wait 1800; say 'a film in the same tab'; hands key 33 cmd wait 1200; hands press $(at 60 190) cmd wait 1800; echo "    in front: $(name)"; say 'a song in a tab behind'; hands key 48 ctrl wait 1500; echo "    in front: $(name)"; say 'once somebody is there'; hands key 48 ctrl shift wait 700; say 'and behind again'; hands key 13 cmd wait 500 key 13 cmd wait 500
  echo '  from the disk'; open -a $A $PWD/site/own/h264.mp4; sleep 2.5; say 'h264.mp4'; hands key 49 wait 700; say 'Space'; hands key 13 cmd wait 500
  echo '  in a page'; for x in h264.mp4 hevc.mp4 vp9.webm; do hands key 17 cmd wait 500; go "$U/inpage.html?$x" 1500; hands click $(at 320 250) wait 1800; echo "    $x after a click: $(name), heard $(ear)"; hands key 49 wait 600; echo "      Space: $(name), heard $(ear)"; hands key 13 cmd wait 500; done
  echo '  the frame of another website'; for q in '' '?no'; do hands key 17 cmd wait 500; go "$U/around.html$q" 1500; hands click $(at 320 250) wait 2500; echo "    ${q:-allow=autoplay} after one click: $(name), heard $(ear)"; shot "$which-frame"; hands key 13 cmd wait 500; done
  echo "  macOS asked for the microphone $asked times"; hands key 12 cmd wait 2500; pkill -x hemo; sleep 1; done
/tmp/use-sound Apple > /dev/null; ls ~/Library/Logs/DiagnosticReports 2>/dev/null | grep -i hemo; rm -rf /tmp/m "$H"; true
