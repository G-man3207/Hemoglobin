#!/bin/bash
. .github/mac-tools.sh; set +u; P=$PWD/.github/probe; C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'; which ffmpeg > /dev/null || HOMEBREW_NO_AUTO_UPDATE=1 brew install -q ffmpeg > /dev/null 2>&1
mkdir -p site/films; cp $P/loops.html site/; [ -f site/films/count-h264.mp4 ] || python3 $P/count.py h264 vp9 count-hevc.mp4
for t in 2.5 5; do for f in count-h264.mp4 count-vp9.webm count-hevc.mp4; do ffmpeg -v error -nostdin -y -i site/films/$f -t $t -c copy $([[ $f = *hevc* ]] && echo -tag:v hvc1) site/films/$t-$f; done; done
[ -f /tmp/trial.zip ] || [ ! -f hemo ] || { make_app; ditto -ck --keepParent out/Hemoglobin.app /tmp/trial.zip; rm -rf out/Hemoglobin.app; }; case " ${WHO:-} " in *' old '*) curl -fsSL -o /tmp/old.zip https://github.com/G-man3207/Hemoglobin/releases/download/v${OLD:-0.6.7}/Hemoglobin-macos-arm64.zip;; esac
for which in ${WHO:-old trial chrome}; do
  case $which in chrome) W='process "Google Chrome"'; ("$C" --user-data-dir=/tmp/c-loops --no-first-run --no-default-browser-check --disable-search-engine-choice-screen "http://127.0.0.1:8765/second.html" > /dev/null 2>&1 < /dev/null) & sleep 10;;
    old|trial) W=$US; rm -rf "$HOME/Library/Application Support/hemo" /tmp/m; mkdir /tmp/m; ditto -xk /tmp/$which.zip /tmp/m; open /tmp/m/Hemoglobin.app; sleep 6;; *) continue;; esac
  echo "  $which"; events "set position of window 1 of $W to {20, 40}" > /dev/null; events "set size of window 1 of $W to {960, 660}" > /dev/null; sleep 1
  for f in 2.5-count-h264.mp4 2.5-count-vp9.webm 2.5-count-hevc.mp4 5-count-h264.mp4 5-count-vp9.webm; do hands key 37 cmd wait 300 type "http://127.0.0.1:8765/loops.html?$f" key 36 wait $((${SECS:-60} * 1000)); echo "    $(events "get name of window 1 of $W" | sed 's/ — Hemoglobin//; s/ - Google Chrome//'); $(pgrep -f -- '--films' | wc -l | tr -d ' ') for the chip"; done
  case $which in chrome) pkill -f 'Google Chrome'; sleep 1; rm -rf /tmp/c-loops;; *) hands key 12 cmd wait 2500; pkill -x hemo;; esac; sleep 2
done; rm -rf /tmp/m "$HOME/Library/Application Support/hemo"; true
