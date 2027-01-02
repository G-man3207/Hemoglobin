#!/bin/bash
. .github/mac-tools.sh; set +u; which ffmpeg > /dev/null || HOMEBREW_NO_AUTO_UPDATE=1 brew install -q ffmpeg > /dev/null 2>&1; mkdir -p site/sure; f() { ffmpeg -v error -nostdin -y "$@" 2>&1 | head -3; }
f -f lavfi -i testsrc2=r=30:d=20:s=1280x720 -f lavfi -i sine=r=48000:d=20 -c:v libx265 -preset ultrafast -x265-params log-level=error:keyint=30 -tag:v hvc1 -pix_fmt yuv420p -c:a aac site/sure/hvc1.mp4
f -f lavfi -i testsrc2=r=30:d=20:s=1280x720 -c:v libx264 -preset ultrafast -pix_fmt yuv420p site/sure/plain.mp4; f -f lavfi -i testsrc2=r=30:d=20:s=1280x720 -c:v libvpx-vp9 -deadline realtime -cpu-used 8 -pix_fmt yuv420p site/sure/vp9.webm
cp .github/probe/opener.html .github/probe/opened.html site/; ls -l site/sure | cut -c20-
[ -f /tmp/trial.zip ] || { make_app; ditto -ck --keepParent out/Hemoglobin.app /tmp/trial.zip; rm -rf out/Hemoglobin.app; }; curl -fsSL -o /tmp/old.zip https://github.com/G-man3207/Hemoglobin/releases/download/v${OLD:-0.7.1}/Hemoglobin-macos-arm64.zip
H="$HOME/Library/Application Support/hemo"; U=http://127.0.0.1:8765; A=/tmp/m/Hemoglobin.app
name() { events "get name of window 1 of $US" | sed 's/ — Hemoglobin//' | cut -c1-240; }; begin() { rm -rf /tmp/m; mkdir /tmp/m; ditto -xk /tmp/$1.zip /tmp/m; }; quit() { hands key 12 cmd wait 1500; pkill -x hemo; sleep 0.5; }
many() { echo "$(pgrep -f -- '--films' | wc -l | tr -d ' ') with a chip, $(pgrep -f -- '--page' | wc -l | tr -d ' ') pages"; }
for which in ${WHO:-old trial}; do echo "=== $which"; begin $which; rm -rf "$H"; open -a $A $U/second.html; sleep 14; events "set position of window 1 of $US to {20, 40}" > /dev/null; events "set size of window 1 of $US to {960, 660}" > /dev/null
  for file in plain.mp4 vp9.webm hvc1.mp4; do for i in $(seq ${N:-2}); do echo "--- $file"; open -a $A "$U/opener.html?$file"; sleep 2.5; hands click 500 400 wait 4000; echo "  opened: $(name); $(many)"; shot "$which-$file-$i-opened"
    hands key 48 ctrl shift wait 900; echo "  before it: $(name)"; hands key 13 cmd wait 1200; echo "  that closed, 1 s: $(name); $(many)"; sleep 3; echo "  4 s: $(name)"; sleep 5; echo "  9 s: $(name); $(many)"; shot "$which-$file-$i-after"; hands key 13 cmd wait 800; done; done; quit; done
rm -rf /tmp/m "$H"; ls ~/Library/Logs/DiagnosticReports 2>/dev/null | grep -i hemo; true
