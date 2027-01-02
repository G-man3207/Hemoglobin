#!/bin/bash
for s in $SETTINGS; do export "${s//,/ }"; done
[ -f /tmp/old/Hemoglobin-macos-arm64.zip ] && mv /tmp/old/Hemoglobin-macos-arm64.zip /tmp/old.zip && rm -rf /tmp/old
if [ -f /tmp/new/Hemoglobin-macos-arm64.zip ]; then mv /tmp/new/Hemoglobin-macos-arm64.zip /tmp/trial.zip; rm -rf /tmp/new; ditto -xk /tmp/trial.zip /tmp/trial; cp /tmp/trial/Hemoglobin.app/Contents/MacOS/hemo hemo; echo "the trial: $(./hemo --version), $(shasum -a 256 hemo | cut -c1-16)"; fi
[ -f /tmp/old.zip ] && sed -i '' -E 's#curl -fsSL -o /tmp/old\.zip https://github\.com/[^ ;|&]*#[ -f /tmp/old.zip ]#' .github/probe/*.sh
[ -n "$COUNTS" ] && { bash .github/probe/counted.sh /tmp/trial.zip; rm -rf /tmp/trial; ditto -xk /tmp/trial.zip /tmp/trial; cp /tmp/trial/Hemoglobin.app/Contents/MacOS/hemo hemo; }
bash .github/probe/all.sh "$@"
[ -n "$COUNTS" ] && { echo '=== refused'; echo "  processes: $(grep -c ' begins: ' /tmp/space11.log), pages: $(grep -c 'begins: .* --page' /tmp/space11.log), limits set: $(grep -c 'a limit is set' /tmp/space11.log), pieces refused: $(grep ' MB, the limit' /tmp/space11.log | grep -vc 'a limit is set')"; grep ' MB, the limit' /tmp/space11.log | grep -v 'a limit is set' | cut -d: -f2- | cut -d, -f1,2 | sort | uniq -c | head -12; }
true
