#!/bin/bash
. .github/mac-tools.sh; set +u
P=$PWD/.github/probe; S=$(xcrun --show-sdk-path)/System/Library/Frameworks; grep -hn "YCbCr\|ColorSpace\|Transfer\|Primaries" $S/IOSurface.framework/Headers/*.h | head -20; system_profiler SPDisplaysDataType | head -30
clang -O2 -fobjc-arc -Wno-deprecated-declarations -framework Cocoa -framework QuartzCore -framework AVFoundation -framework CoreMedia -framework CoreVideo -framework IOSurface -framework Metal -o /tmp/hues $P/hues.m 2>&1 | grep -A3 error
/tmp/hues > out/said.txt 2>&1 & sleep 5; screencapture -x -D 1 out/planes.png; wait %2 2>/dev/null; sleep 4; cat out/said.txt | cut -c1-300
[ -f .github/probe/only ] && exit 0
which ffmpeg > /dev/null || HOMEBREW_NO_AUTO_UPDATE=1 brew install -q ffmpeg > /dev/null 2>&1; mkdir -p site/hues
python3 $P/hues.py
cat > site/hues.html <<'W'
<!doctype html><meta charset=utf-8><title>hues</title><style>html, body { margin: 0; height: 100%; background: #202020; overflow: hidden } video { position: fixed; left: 40px; top: 40px; width: 960px; height: 540px; background: #f0f }</style><video id=v loop muted autoplay playsinline></video><p style="position: fixed; top: 590px; left: 40px; color: #fff; font: 16px monospace" id=p></p><script>
const f = location.hash.slice(1); v.src = 'hues/' + f; v.play().catch(e => p.textContent = f + ' ' + e.name); v.onerror = () => p.textContent = f + ' error ' + v.error.code; v.onplaying = () => p.textContent = f + ' ' + v.videoWidth + 'x' + v.videoHeight
</script>
W
make_app; A=$PWD/out/Hemoglobin.app; U=http://127.0.0.1:8765/hues.html; F="709tv.mp4 709pc.mp4 601tv.mp4 2020tv.mp4 none.mp4 small.mp4 709.webm pq.webm hlg.webm"
for f in $F; do cp site/hues.html site/hues-$f.html; sed -i '' "s/location.hash.slice(1)/'$f'/" site/hues-$f.html; done
look() { for f in $F; do open -a "$2" http://127.0.0.1:8765/hues-$f.html; sleep 4; screencapture -x -D 1 out/$1-$f.png; done; }
open $A; sleep 5; look ours $A; hands key 12 cmd wait 2500; pkill -x hemo
C='/Applications/Google Chrome.app'; for w in chrome soft; do open -na "$C" --args --user-data-dir=/tmp/chrome-hues-$w --no-first-run --no-default-browser-check --disable-search-engine-choice-screen --window-position=0,30 --window-size=1024,700 $([ $w = soft ] && echo --disable-accelerated-video-decode) about:blank; sleep 6
  for f in $F; do "$C/Contents/MacOS/Google Chrome" --user-data-dir=/tmp/chrome-hues-$w http://127.0.0.1:8765/hues-$f.html > /dev/null 2>&1; sleep 4; screencapture -x -D 1 out/$w-$f.png; done; pkill -f 'Google Chrome'; sleep 2; done
look safari Safari; pkill -x Safari; rm -rf out/Hemoglobin.app; true
