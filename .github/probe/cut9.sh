#!/bin/bash
. .github/mac-tools.sh; set +u; swiftc -o /tmp/things .github/mac-things.swift 2>&1 | grep error; cp .github/probe/login.html site/
for which in ${WHO:-trial}; do [ -f /tmp/$which.zip ] || continue; rm -rf /tmp/m /tmp/cut*.dmg; mkdir /tmp/m; ditto -xk /tmp/$which.zip /tmp/m; hdiutil detach -quiet -force /Volumes/Cut 2>/dev/null; hdiutil create -quiet -size 3g -fs APFS -volname Cut -type UDIF /tmp/cut.dmg; hdiutil attach -quiet -nobrowse /tmp/cut.dmg; mkdir /Volumes/Cut/home
  security delete-generic-password -s 'Hemoglobin: the key for saved passwords' > /dev/null 2>&1; echo "=== $which: $(/tmp/m/Hemoglobin.app/Contents/MacOS/hemo --version), $(stat -f %T /Volumes/Cut) on $(df /Volumes/Cut | tail -1 | awk '{print $1}')"; python3 -I .github/probe/cut9.py /tmp/m/Hemoglobin.app; shot "$which-cut"; pkill -x hemo; sleep 1; hdiutil detach -quiet -force /Volumes/Cut; done
rm -rf /tmp/m /tmp/cut*.dmg; ls ~/Library/Logs/DiagnosticReports 2>/dev/null | grep -i hemo; true
