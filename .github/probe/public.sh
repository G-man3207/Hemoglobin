#!/bin/bash
. .github/mac-tools.sh
swiftc -o /tmp/things .github/mac-things.swift 2>&1 | grep error
rm -rf ~/Applications/Hemoglobin.app "$HOME/Library/Application Support/hemo"; time sh -c 'curl -fsSL https://hemoglobin.io/install.sh | sh' 2>&1 | tail -8
A=~/Applications/Hemoglobin.app; $A/Contents/MacOS/hemo --version; ls -l ~/.local/bin/hemo; xattr $A; codesign --verify --strict --deep $A && echo 'the signature is whole'
(open $A; echo "open: $?") & sleep 6; shot 'public-open'; hands key 37 cmd wait 300 type 'https://en.wikipedia.org/wiki/Tea' key 36 wait 6000; title 'a website'; shot 'public-website'
hands key 12 cmd wait 2500; echo "so many are left: $(pgrep hemo | wc -l)"; ls ~/Library/Logs/DiagnosticReports 2>/dev/null | grep -i hemo; rm -rf $A ~/.local/bin/hemo
true
