#!/bin/bash
. .github/mac-tools.sh
swiftc -o /tmp/things .github/mac-things.swift 2>&1 | grep error
make_app; open out/Hemoglobin.app; sleep 5
for url in https://www.reddit.com/login/ https://www.pinterest.com/login/; do
  hands key 37 cmd wait 300 type "$url" key 36 wait 12000; shot 'google-page'; title "$url"
  p=$(/tmp/things all AXButton 'Google' | sed -n 's/.* at \([0-9]*\),\([0-9]*\) \([0-9]*\)x\([0-9]*\)$/\1 \2 \3 \4/p' | head -1 | awk '{ print int($1 + $3 / 2), int($2 + $4 / 2) }'); echo "the button is at $p"
  [ -n "$p" ] && { hands click $p wait 7000; shot 'google-pressed'; events "get name of every window of $US"; events "count windows of $US"; }
  hands key 13 cmd wait 500 key 17 cmd wait 800
done
hands key 12 cmd wait 2500; ls ~/Library/Logs/DiagnosticReports 2>/dev/null | grep -i hemo
rm -rf out/Hemoglobin.app
