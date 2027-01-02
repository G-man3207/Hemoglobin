#!/bin/bash
. .github/mac-tools.sh; set +u
P=.github/probe; swiftc -o /tmp/things .github/mac-things.swift 2>&1 | grep error; swiftc -o /tmp/wins $P/wins.swift 2>&1 | grep error; make_app; A=$PWD/out/Hemoglobin.app; rm -rf "$HOME/Library/Application Support/hemo"
/usr/libexec/PlistBuddy -c 'Add :NSLocationUsageDescription string It goes to websites that you let know it, and to no others.' $A/Contents/Info.plist
printf '<?xml version="1.0"?><plist version="1.0"><dict><key>com.apple.security.device.camera</key><true/><key>com.apple.security.device.audio-input</key><true/><key>com.apple.security.personal-information.location</key><true/></dict></plist>' > /tmp/rights.plist; codesign --force --sign - --options runtime --entitlements /tmp/rights.plist $A
cat > site/where.html <<'PAGE'
<!doctype html><title>Where</title><button id=b style="position: absolute; left: 20px; top: 40px; width: 200px; height: 40px">Use my location</button><script>
b.onclick = () => { document.title = 'asked'; navigator.geolocation.getCurrentPosition(p => { document.title = `at ${p.coords.latitude.toFixed(2)} ${p.coords.longitude.toFixed(2)} within ${Math.round(p.coords.accuracy)}` }, e => { document.title = `error ${e.code}: ${e.message}` }) }
</script>
PAGE
go() { hands key 37 cmd wait 300 type "$1" key 36 wait ${2:-1500}; }
now() { sleep 0.5; events "get name of window 1 of $US" | sed 's/ — Hemoglobin//'; }
sudo defaults read /var/db/locationd/Library/Preferences/ByHost/com.apple.locationd LocationServicesEnabled 2>&1 | head -1 | sed 's/^/  Location Services: /'; pgrep -l locationd
sudo defaults write /var/db/locationd/Library/Preferences/ByHost/com.apple.locationd LocationServicesEnabled -int 1; sudo launchctl kickstart -k system/com.apple.locationd 2>&1 | head -1; sleep 3
open $A; sleep 5; events "set position of window 1 of $US to {25, 40}"; events "set size of window 1 of $US to {760, 640}"; sleep 1; go http://127.0.0.1:8765/where.html
hands click $(at 100 142) wait 1500; now; shot 'ours-asks'; /tmp/things press AXButton Allow | tail -1; sleep 3; shot 'macos-asks'; echo "  windows: $(events 'get name of every process whose (count of windows) > 0')"; /tmp/wins | cut -c1-160
for who in CoreLocationAgent UserNotificationCenter; do for b in Allow OK 'Allow While Using App'; do events "tell process \"$who\" to click button \"$b\" of window 1" | grep -q '^button' && echo "  $who: $b"; done; done; sleep 3; now; shot 'allowed'; sleep 11; now; shot 'after'
sudo launchctl list 2>/dev/null | grep -i locationd; log show --last 1m --predicate 'process == "locationd" AND eventMessage CONTAINS "hemo"' --style compact 2>/dev/null | tail -8 | cut -c1-220
echo '--- With it turned off for all'; sudo defaults write /var/db/locationd/Library/Preferences/ByHost/com.apple.locationd LocationServicesEnabled -int 0; sudo launchctl kickstart -k system/com.apple.locationd 2>&1 | head -1; sleep 3; go http://127.0.0.1:8765/where.html; hands click $(at 100 142) wait 1500; /tmp/things press AXButton Allow | tail -1; sleep 3; now; shot 'turned-off'
echo '--- The settings'; hands key 43 cmd wait 2000; shot 'settings'
hands key 12 cmd wait 2500; ls ~/Library/Logs/DiagnosticReports 2>/dev/null | grep -i hemo; rm -rf out/Hemoglobin.app; true
