#!/bin/bash
. .github/mac-tools.sh; set +u; P=$PWD/.github/probe; C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'; which ffmpeg > /dev/null || HOMEBREW_NO_AUTO_UPDATE=1 brew install -q ffmpeg > /dev/null 2>&1; mkdir -p site/films
cc -O2 -o /tmp/polite $P/polite.c 2>&1 | grep error; swiftc -O -o /tmp/costs $P/costs.swift 2>&1 | grep error; echo "  $(sysctl -n hw.ncpu) processors"
for r in 30 60; do s="-f lavfi -i testsrc2=s=1920x1080:r=$r:d=12 -vf noise=alls=9:allf=t,format=yuv420p"
  ffmpeg -v error -nostdin -y $s -c:v libx264 -preset veryfast -b:v 6M -g $((r * 2)) -movflags +faststart site/films/h264-$r.mp4; ffmpeg -v error -nostdin -y $s -c:v libvpx-vp9 -deadline realtime -cpu-used 8 -row-mt 1 -tile-columns 2 -b:v 4M -g $((r * 2)) site/films/vp9-$r.webm; ffmpeg -v error -nostdin -y $s -c:v libsvtav1 -preset 12 -b:v 3M -g $((r * 2)) site/films/av1-$r.mp4; done; ls -l site/films | awk 'NR > 1 { print "  " $9, $5 }'
echo '<!doctype html><title>x</title><style>body { margin: 0; background: #111 } video { width: 100vw; height: 100vh }</style><video id=v loop muted autoplay></video><script>v.src = "films/" + location.search.slice(1); let n = 0; setInterval(() => { const q = v.getVideoPlaybackQuality(); document.title = `polite ${q.totalVideoFrames - n}/s lost ${q.droppedVideoFrames}`; n = q.totalVideoFrames }, 1000)</script>' > site/polite.html
[ -f /tmp/trial.zip ] || [ ! -f hemo ] || { make_app; ditto -ck --keepParent out/Hemoglobin.app /tmp/trial.zip; rm -rf out/Hemoglobin.app; }
for v in "old:${OLD:-0.6.7}" "older:${OLDER:-0.6.6}"; do case " ${WHO:-} " in *" ${v%%:*} "*) curl -fsSL -o /tmp/${v%%:*}.zip https://github.com/G-man3207/Hemoglobin/releases/download/v${v##*:}/Hemoglobin-macos-arm64.zip;; esac; done
echo "  nothing plays: $(/tmp/polite 10)"
for which in ${WHO:-older old trial chrome}; do
  case $which in chrome) W='process "Google Chrome"'; ("$C" --user-data-dir=/tmp/c-polite --no-first-run --no-default-browser-check --disable-search-engine-choice-screen "http://127.0.0.1:8765/second.html" > /dev/null 2>&1 < /dev/null) & sleep 10;;
    *) [ -f /tmp/$which.zip ] || continue; W=$US; rm -rf "$HOME/Library/Application Support/hemo" /tmp/m; mkdir /tmp/m; ditto -xk /tmp/$which.zip /tmp/m; open /tmp/m/Hemoglobin.app; sleep 6;; esac
  echo "  $which $([ $which = chrome ] || /tmp/m/Hemoglobin.app/Contents/MacOS/hemo --version)"; events "set position of window 1 of $W to {0, 25}" > /dev/null; events "set size of window 1 of $W to {1024, 700}" > /dev/null; sleep 1
  for f in h264-30.mp4 h264-60.mp4 vp9-30.webm vp9-60.webm av1-30.mp4 av1-60.mp4; do hands key 37 cmd wait 300 type "http://127.0.0.1:8765/polite.html?$f" key 36 wait 5000; /tmp/costs 4 > /tmp/costs.txt; q=$(/tmp/polite 10); echo "    $f $(events "get name of window 1 of $W" | sed 's/ — Hemoglobin//; s/ - Google Chrome//; s/polite //'): $q"; sed 's/^/      /' /tmp/costs.txt | cut -c1-200; done
  case $which in chrome) pkill -f 'Google Chrome'; sleep 1; rm -rf /tmp/c-polite;; *) hands key 12 cmd wait 2500; pkill -x hemo;; esac; sleep 2
done; rm -rf /tmp/m "$HOME/Library/Application Support/hemo"; true
