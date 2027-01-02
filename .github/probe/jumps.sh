#!/bin/bash
. .github/mac-tools.sh; set +u; P=$PWD/.github/probe; C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'; which ffmpeg > /dev/null || HOMEBREW_NO_AUTO_UPDATE=1 brew install -q ffmpeg > /dev/null 2>&1
mkdir -p site/films; cp $P/jumps.html site/; python3 $P/count.py h264 vp9 count-hevc.mp4; cd site/films
hd='-colorspace bt709 -color_primaries bt709 -color_trc bt709 -color_range tv'; ffmpeg -v error -nostdin -y -i count-h264.mp4 -vf scale=1920:1080 -c:v libvpx-vp9 -deadline realtime -cpu-used 8 -g 60 -b:v 3M $hd large.webm; ffmpeg -v error -nostdin -y -i count-h264.mp4 -vf scale=1920:1080 -c:v libx264 -preset veryfast -g 60 $hd large.mp4; cd ../..
[ -f /tmp/trial.zip ] || [ ! -f hemo ] || { make_app; ditto -ck --keepParent out/Hemoglobin.app /tmp/trial.zip; rm -rf out/Hemoglobin.app; }; case " ${WHO:-} " in *' old '*) curl -fsSL -o /tmp/old.zip https://github.com/G-man3207/Hemoglobin/releases/download/v${OLD:-0.7.1}/Hemoglobin-macos-arm64.zip;; esac
for which in ${WHO:-old trial old trial chrome}; do
  case $which in chrome) W='process "Google Chrome"'; ("$C" --user-data-dir=/tmp/c-jumps --no-first-run --no-default-browser-check --disable-search-engine-choice-screen "http://127.0.0.1:8765/second.html" > /dev/null 2>&1 < /dev/null) & sleep 10;;
    *) W=$US; rm -rf "$HOME/Library/Application Support/hemo" /tmp/m; mkdir /tmp/m; ditto -xk /tmp/$which.zip /tmp/m; open /tmp/m/Hemoglobin.app; sleep 6;; esac
  echo "  $which"; events "set position of window 1 of $W to {20, 40}" > /dev/null; events "set size of window 1 of $W to {960, 660}" > /dev/null; sleep 1
  for q in ${FILMS:-count-vp9.webm large.webm count-h264.mp4 large.mp4 count-hevc.mp4}; do hands key 37 cmd wait 300 type "http://127.0.0.1:8765/jumps.html?$q" key 36 wait 34000; for i in $(seq 40); do n=$(events "get name of window 1 of $W" | sed 's/ — Hemoglobin//; s/ - Google Chrome.*//'); [[ $n = *END* ]] && break; sleep 0.5; done; echo "    $n"; done
  case $which in chrome) pkill -f 'Google Chrome'; sleep 1; rm -rf /tmp/c-jumps;; *) hands key 12 cmd wait 2500; pkill -x hemo;; esac; sleep 2
done; rm -rf /tmp/m "$HOME/Library/Application Support/hemo"; true
