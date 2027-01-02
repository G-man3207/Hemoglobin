#!/bin/bash
P=$(cd "$(dirname "$0")" && pwd); D=$(mktemp -d); clang -O1 -dynamiclib -Wno-deprecated-declarations -install_name /tmp/s.dylib -o /tmp/s.dylib "$P/space11.c" 2>&1 | grep -A3 error; codesign --force --sign - /tmp/s.dylib 2>/dev/null
ditto -xk "$1" "$D" && codesign -d --entitlements "$D/rights.plist" --xml "$D/Hemoglobin.app" 2> /dev/null; python3 "$P/addlib11.py" "$D/Hemoglobin.app/Contents/MacOS/hemo" /tmp/s.dylib || exit 1
codesign --force --sign - $([ -s "$D/rights.plist" ] && echo --entitlements "$D/rights.plist") "$D/Hemoglobin.app" 2>&1 | grep -v replacing; rm -f "$1" "$D/rights.plist"; (cd "$D" && ditto -ck --keepParent Hemoglobin.app "$1"); rm -rf "$D"
