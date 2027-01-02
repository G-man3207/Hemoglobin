#!/bin/bash
. .github/mac-tools.sh; set +u; which ffmpeg > /dev/null || HOMEBREW_NO_AUTO_UPDATE=1 brew install -q ffmpeg > /dev/null 2>&1; mkdir -p site/sure; f() { ffmpeg -v error -nostdin -y "$@" 2>&1 | head -3; }
f -f lavfi -i testsrc2=r=30:d=8:s=1280x720 -c:v libx264 -preset ultrafast -pix_fmt yuv420p site/sure/plain.mp4; f -f lavfi -i testsrc2=r=30:d=8:s=1280x720 -f lavfi -i sine=r=48000:d=8 -c:v libx264 -preset ultrafast -pix_fmt yuv420p -c:a pcm_s16le site/sure/camera.mov
f -f lavfi -i testsrc2=r=30:d=8:s=1280x720 -f lavfi -i sine=r=48000:d=8 -c:v libx264 -preset ultrafast -pix_fmt yuv420p -c:a aac site/sure/aac.mp4; cp .github/probe/soonfilm.html site/
[ -f /tmp/trial.zip ] || { make_app; ditto -ck --keepParent out/Hemoglobin.app /tmp/trial.zip; rm -rf out/Hemoglobin.app; }; curl -fsSL -o /tmp/old.zip https://github.com/G-man3207/Hemoglobin/releases/download/v${OLD:-0.7.1}/Hemoglobin-macos-arm64.zip
H="$HOME/Library/Application Support/hemo"; U=http://127.0.0.1:8765; A=/tmp/m/Hemoglobin.app
name() { events "get name of window 1 of $US" | sed 's/ — Hemoglobin//' | cut -c1-240; }; begin() { rm -rf /tmp/m; mkdir /tmp/m; ditto -xk /tmp/$1.zip /tmp/m; }; quit() { hands key 12 cmd wait 1500; pkill -x hemo; sleep 0.5; }; chips() { pgrep -f -- '--films' | wc -l | tr -d ' '; }
for which in ${WHO:-old trial}; do echo "=== $which"; begin $which
  rm -rf "$H"; open -a $A $U/second.html; sleep 12; for i in $(seq ${N:-6}); do for x in camera.mov aac.mp4 plain.mp4; do open -a $A "$U/soonfilm.html?$x"; sleep 5; echo "  after the try: $(name); $(chips) process"; hands key 13 cmd wait 400; done; done; quit
  for i in $(seq ${M:-5}); do for x in camera.mov plain.mp4; do rm -rf "$H"; open -a $A "$U/soonfilm.html?$x"; sleep 10; echo "  first start: $(name); $(chips) process"; quit; done; done
  for i in $(seq ${M:-5}); do rm -rf "$H"; open -a $A $U/second.html; sleep 3.6; open -a $A "$U/soonfilm.html?camera.mov"; sleep 6; echo "  as the try begins: $(name); $(chips) process"; quit; done; done
rm -rf /tmp/m "$H"; true
