#!/bin/bash
. .github/mac-tools.sh; set +u; mkdir -p site/kinds; tar -xzf .github/probe/kinds.tgz -C site/kinds
[ -f /tmp/trial.zip ] || [ ! -f hemo ] || { make_app; ditto -ck --keepParent out/Hemoglobin.app /tmp/trial.zip; rm -rf out/Hemoglobin.app; }; case " ${WHO:-} " in *' old '*) curl -fsSL -o /tmp/old.zip https://github.com/G-man3207/Hemoglobin/releases/download/v${OLD:-0.7.1}/Hemoglobin-macos-arm64.zip;; esac
for which in ${WHO:-trial}; do W=$US; rm -rf "$HOME/Library/Application Support/hemo" /tmp/m; mkdir /tmp/m; ditto -xk /tmp/$which.zip /tmp/m; open /tmp/m/Hemoglobin.app; sleep 6; echo "  $which"
  events "set position of window 1 of $W to {20, 40}" > /dev/null; events "set size of window 1 of $W to {800, 600}" > /dev/null; sleep 1
  for f in $(cd site/kinds; ls | grep -v play.html); do hands key 37 cmd wait 300 type "http://127.0.0.1:8765/kinds/play.html?f=$f" key 36 wait 2300 move 900 700; shot "$which-$f-2"; sleep 6; shot "$which-$f-9"; echo "    $f: $(events "get name of window 1 of $W" | cut -c1-60); $(pgrep -f -- '--films' | wc -l | tr -d ' ') for the chip"; done
  hands key 12 cmd wait 1500; pkill -x hemo; sleep 2; done; ls ~/Library/Logs/DiagnosticReports 2>/dev/null | grep -i hemo; rm -rf /tmp/m "$HOME/Library/Application Support/hemo"; true
