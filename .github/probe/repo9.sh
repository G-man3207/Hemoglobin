#!/bin/bash
rm -rf /tmp/m; mkdir -p /tmp/m; ditto -xk /tmp/${WHO:-trial}.zip /tmp/m; cp /tmp/m/Hemoglobin.app/Contents/MacOS/hemo ./hemo; codesign -v ./hemo 2>&1 | head -2; ./hemo --version
mkdir -p keep; mv out/* keep/ 2> /dev/null
for s in ${WHAT:-mac-window mac-home}; do echo "=== .github/$s.sh"; perl -e 'alarm shift; exec @ARGV' ${LONG:-900} bash .github/$s.sh 2>&1 | tail -150; pkill -x hemo; sleep 1; mkdir -p keep/$s; rm -rf out/Hemoglobin.app; mv out/* keep/$s/ 2> /dev/null; rm -rf "$HOME/Library/Application Support/hemo"; done
mv keep/* out/; rm -rf /tmp/m; ls ~/Library/Logs/DiagnosticReports 2> /dev/null | grep -i hemo; true
