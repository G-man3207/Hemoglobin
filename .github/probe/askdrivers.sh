#!/bin/bash
echo "=== drivers"; sw_vers | tail -2; D=/System/Library/Sandbox/Profiles; ls $D | wc -l
for f in $(grep -l -i "avd\|videodecoder\|videotoolbox\|videocodec\|coremedia" $D/*.sb /usr/share/sandbox/*.sb 2>/dev/null | grep -v -i "webkit\|safari"); do echo "--- $f"; grep -n -i "iokit\|UserClient\|avd\|videodecoder\|videotoolbox" $f | cut -c1-200 | head -40; done
echo "--- what there is of plug-ins"; ls /System/Library/Video/Plug-Ins /System/Library/Extensions 2>/dev/null | grep -i "avd\|video\|scaler\|hevc\|av1\|ave" | head -40
echo "--- the service"; ls -d /System/Library/Frameworks/VideoToolbox.framework/Versions/A/XPCServices/* 2>/dev/null; codesign -d --entitlements - --xml /System/Library/Frameworks/VideoToolbox.framework/Versions/A/XPCServices/VTDecoderXPCService.xpc 2>/dev/null | plutil -convert xml1 -o - - 2>/dev/null | grep -i -A3 "iokit\|seatbelt\|sandbox" | head -40
for k in AppleAVD AppleVideoDecoder AppleM2ScalerCSC; do p=$(ls -d /System/Library/Extensions/$k*.kext 2>/dev/null | head -1); [ -n "$p" ] && { echo "--- $p"; plutil -p $p/Contents/Info.plist | grep -i "UserClient\|IOClass\|IOProviderClass\|IONameMatch" | sort | uniq | head -20; }; done
grep -l -r "UserClientClass" /System/Library/Extensions/*/Contents/Info.plist 2>/dev/null | grep -i "avd\|video\|surface\|scaler" | head; echo "=== drivers ended: 0"
