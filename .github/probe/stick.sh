#!/bin/bash
. .github/mac-tools.sh; set +u
python3 -c 'import numpy, PIL' 2>/dev/null || python3 -m pip install -q --break-system-packages numpy pillow 2>&1 | tail -1
cp .github/probe/stick.html site/; [ -f /tmp/trial.zip ] || { make_app; ditto -ck --keepParent out/Hemoglobin.app /tmp/trial.zip; rm -rf out/Hemoglobin.app; }; curl -fsSL -o /tmp/old.zip https://github.com/G-man3207/Hemoglobin/releases/download/v${OLD:-0.6.3}/Hemoglobin-macos-arm64.zip
for which in old trial; do
  rm -rf "$HOME/Library/Application Support/hemo" ~/Library/Caches/hemo /tmp/m; mkdir /tmp/m; ditto -xk /tmp/$which.zip /tmp/m; open /tmp/m/Hemoglobin.app; sleep 5; events "set position of window 1 of $US to {25, 40}" > /dev/null; events "set size of window 1 of $US to {900, 640}" > /dev/null
  hands key 37 cmd wait 300 type "http://127.0.0.1:8765/stick.html" key 36 wait 3000; read -r x y w h <<< "$(place)"; hands move $((x + 450)) $((y + 400)) wait 300; echo "--- $which $(/tmp/m/Hemoglobin.app/Contents/MacOS/hemo --version)"
  K=$(python3 -c "import subprocess, PIL.Image as I; subprocess.run(['screencapture', '-x', '-t', 'png', '/tmp/k.png']); print(round(I.open('/tmp/k.png').width / $(events 'tell process "Finder" to get size of scroll area 1' | cut -d, -f1)))" 2>/dev/null); K=${K:-1}
  for n in 1 2 3 4 5 6 7 8 9; do
    if [ $n -lt 6 ]; then a=(); for _ in 1 2 3 4 5 6 7 8 9 10 11 12; do a+=(wheel 0 -110 wait 85); done; hands "${a[@]}" wait 1400; else hands fingers 0 -26 24 off wait 1400; fi
    screencapture -x -t png out/stick-$which-$n.png; python3 .github/probe/stick.py out/stick-$which-$n.png $((x + 600)) $((y + 81)) $((h - 100)) "$K"
  done; hands key 12 cmd wait 2500
done; rm -rf /tmp/m "$HOME/Library/Application Support/hemo" ~/Library/Caches/hemo; true
