#!/bin/bash
sw_vers -productVersion; uname -m
(sudo launchctl print system; launchctl print gui/$(id -u); launchctl print user/$(id -u)) 2>/dev/null | grep -i 'coremedia\|videodec\|videotool\|vtdec\|mediaremote\|appleav\|jpeg' | sed 's/^[ \t]*//' | sort | uniq -c | head -60
ls -d /System/Library/Frameworks/VideoToolbox.framework/Versions/A/XPCServices/* /System/Library/Frameworks/CoreMedia.framework/Versions/A/XPCServices/* 2>/dev/null
for p in /System/Library/LaunchDaemons /System/Library/LaunchAgents; do grep -l -i 'videodecoder\|VTDecoder\|coremedia' $p/*.plist 2>/dev/null; done | while read -r f; do echo "== $f"; plutil -p "$f" | grep -i 'label\|machservices\|coremedia\|video' | head -12; done
sudo xcrun ioclasscount 2>/dev/null | grep -i 'avd\|videotool\|H1[0-9]\|jpeg' | head -10
