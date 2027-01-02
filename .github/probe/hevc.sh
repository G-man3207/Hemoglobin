#!/bin/bash
mkdir -p out films; sw_vers | tail -2; P=$PWD/.github/probe
clang -O2 -fobjc-arc -Wno-deprecated-declarations -Wno-unguarded-availability-new -framework Foundation -framework VideoToolbox -framework CoreMedia -framework CoreVideo -framework IOSurface -o /tmp/hevc $P/hevc.m 2>&1 | grep "error" | head
which ffmpeg > /dev/null || HOMEBREW_NO_AUTO_UPDATE=1 brew install -q ffmpeg > /tmp/brew.txt 2>&1; ffmpeg -version | head -1 | cut -c1-60
f() { ffmpeg -v error -nostdin -y "$@" 2>&1 | head -3; }
f -f lavfi -i testsrc2=s=1280x720:r=24:d=5 -pix_fmt yuv420p -c:v libx265 -tag:v hvc1 -x265-params log-level=error:open-gop=1:keyint=24:min-keyint=24:scenecut=0:bframes=4 films/open.mp4
f -f lavfi -i testsrc2=s=1280x720:r=24:d=5 -pix_fmt yuv420p -c:v libx265 -tag:v hvc1 -x265-params log-level=error:open-gop=0:keyint=24:min-keyint=24:scenecut=0:bframes=4 films/closed.mp4
python3 - <<'E'
import struct
def yuv(r, g, b): y = .2627 * r + .678 * g + .0593 * b; return [round(64 + 876 * y), round(512 + 896 * (b - y) / 1.8814), round(512 + 896 * (r - y) / 1.4746)]
P = [(0, 0, 0), (.25, .25, .25), (.5, .5, .5), (.75, .75, .75), (1, 1, 1), (.75, 0, 0), (0, .75, 0), (0, 0, .75)]; W, H = 1280, 720; q = [yuv(*p) for p in P]
row = lambda k, w: b''.join(struct.pack('<H', q[x * 8 // w][k]) for x in range(w))
one = row(0, W) * H + row(1, W // 2) * (H // 2) + row(2, W // 2) * (H // 2)
open('/tmp/hdr.yuv', 'wb').write(one * 60)
E
for t in arib-std-b67:hlg smpte2084:pq bt709:sdr10; do m=bt2020nc; c=bt2020; [ ${t#*:} = sdr10 ] && { m=bt709; c=bt709; }
  f -f rawvideo -pix_fmt yuv420p10le -s 1280x720 -r 30 -color_primaries $c -color_trc ${t%:*} -colorspace $m -color_range tv -i /tmp/hdr.yuv -c:v libx265 -tag:v hvc1 -movflags +write_colr -color_primaries $c -color_trc ${t%:*} -colorspace $m -color_range tv -x265-params log-level=error:lossless=1:colorprim=$c:transfer=${t%:*}:colormatrix=$m:keyint=30 films/${t#*:}.mp4; done
for x in films/*.mp4; do python3 $P/packets.py $x ${x%.mp4}.pkt 2>&1 | tail -1; done
echo '(version 1)(deny default)(allow signal process-info* (target self))(allow iokit-open (iokit-user-client-class "IOSurfaceRootUserClient" "AppleVideoToolboxParavirtualizationUserClient"))' > /tmp/lock.sb
for x in open closed; do echo "--- $x groups"; /tmp/hevc open films/$x.pkt; done
for x in hlg pq; do echo "--- $x: black, a quarter, half, three quarters, white, red, green, blue"; HUES=$x /tmp/hevc hues films/$x.pkt; done; echo "--- hlg, locked in"; HUES=hlg /tmp/hevc hues films/hlg.pkt /tmp/lock.sb
mkdir -p site; cp films/hlg.mp4 films/pq.mp4 films/sdr10.mp4 site/; for x in hlg pq sdr10; do echo "<!doctype html><title>$x</title><body style='margin: 0; background: #888'><video src=$x.mp4 muted autoplay loop playsinline style='width: 640px; height: 360px; display: block'></video>" > site/$x.html; done
echo '<!doctype html><title>types</title><pre id=p></pre><script>p.textContent = ["hvc1", "hev1", "hvc1.1.6.L93.B0", "hev1.1.6.L93.B0", "hvc1.2.4.L153.B0", "hvc1.3.E.L93.B0", "hvc1.4.10.L93.B0", "hvc1.1.6.L186.B0", "hvc1.1.6.L213.B0", "dvh1.05.06", "hvc1.2.4.L153.B0, mp4a.40.2"].map(c => { const t = `video/mp4; codecs="${c}"`; return `${c}: ${document.createElement("video").canPlayType(t) || "no"} ${MediaSource.isTypeSupported(t)}` }).concat(["video/quicktime", `video/quicktime; codecs="hvc1.1.6.L93.B0"`].map(t => `${t}: ${document.createElement("video").canPlayType(t) || "no"}`)).join("\n")</script>' > site/types.html
(cd site && exec python3 -m http.server 8765 > /dev/null 2>&1 < /dev/null) & W=$!; sleep 2; . .github/mac-tools.sh 2>/dev/null
C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'; mkdir -p /tmp/c
("$C" --user-data-dir=/tmp/c --no-first-run --no-default-browser-check --window-position=0,40 --window-size=900,800 "http://localhost:8765/types.html" > /dev/null 2>&1 < /dev/null) & sleep 12; screencapture -x -t png out/Chrome-types.png
for x in hlg pq sdr10; do ("$C" --user-data-dir=/tmp/c "http://localhost:8765/$x.html" > /dev/null 2>&1 < /dev/null) & sleep 8; screencapture -x -t png "out/Chrome-$x.png"; done; pkill -f 'Google Chrome'
for x in types hlg pq sdr10; do perl -e 'alarm 20; exec @ARGV' open -a Safari "http://localhost:8765/$x.html" & sleep 9; screencapture -x -t png "out/Safari-$x.png"; done; pkill Safari; kill $W; ls out
rm -rf films; true
