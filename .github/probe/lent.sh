#!/bin/bash
. .github/mac-tools.sh; set +u; swiftc -o /tmp/things .github/mac-things.swift 2>&1 | grep error; A=~/Downloads/Hemoglobin.app
middle() { /tmp/things all AXButton "$1" | sed -n 's/.* at \([0-9]*\),\([0-9]*\) \([0-9]*\)x\([0-9]*\)$/\1 \2 \3 \4/p' | head -1 | awk '{ print int($1 + $3 / 2), int($2 + $4 / 2) }'; }
from() { ps -axo command | grep '[h]emo' | grep -v 'lent\|--' | cut -c1-200 | head -2; }
clean() { rm -rf "$HOME/Library/Application Support/hemo" ~/Library/Caches/hemo; }
update() { # NAME
  events "click menu item \"About Hemoglobin\" of menu 1 of menu bar item \"Hemoglobin\" of menu bar 1 of $US" | head -c 80; echo; sleep 2; for i in $(seq 12); do m=$(middle 'Update to'); [ -n "$m" ] && break; sleep 2; done; echo "  Update is at $m"
  [ -n "$m" ] || { shot "$1-no-update"; /tmp/things all AXStaticText '' | cut -c1-200 | head -12; return; }
  hands click $m; for i in 1 2 3 4 5 6; do sleep 2; shot "$1-$i"; done; echo "  what stands there now:"; /tmp/things tree 40 | grep -i 'updat\|restart\|read\|came\|version' | cut -c1-240 | head -8; $A/Contents/MacOS/hemo --version; ls -d ~/Downloads/Hemo* ~/Applications/Hemo* 2> /dev/null
}
spctl --status; clean; rm -rf $A
[ -f /tmp/trial.zip ] && python3 - <<'PY'
import subprocess
subprocess.run('rm -rf /tmp/older; mkdir /tmp/older; ditto -xk /tmp/trial.zip /tmp/older', shell=True, check=True)
f = '/tmp/older/Hemoglobin.app/Contents/MacOS/hemo'; b = open(f, 'rb').read(); v = subprocess.run([f, '--version'], capture_output=True, text=True).stdout.split()[-1].encode()
print('the trial was', v, 'at', b.count(v), 'places'); open(f, 'wb').write(b.replace(v, b'0.4.0'))
subprocess.run('codesign -d --entitlements /tmp/rights.plist --xml /tmp/older/Hemoglobin.app; codesign --force --sign - --options runtime --entitlements /tmp/rights.plist /tmp/older/Hemoglobin.app; cd /tmp/older; ditto -c -k --keepParent Hemoglobin.app /tmp/trial.zip', shell=True)
PY
curl -fsSL -o /tmp/old.zip https://github.com/G-man3207/Hemoglobin/releases/download/v${OLD:-0.6.5}/Hemoglobin-macos-arm64.zip
for which in ${WHO:-old trial}; do
  [ -f /tmp/$which.zip ] || continue
  echo "--- $which, as Safari leaves it"; rm -rf $A; ditto -xk /tmp/$which.zip ~/Downloads; T=$(printf %x $(date +%s)); I=$(uuidgen)
  xattr -rw com.apple.quarantine "0083;$T;Safari;$I" $A; xattr -p com.apple.quarantine $A
  (open $A; echo "  open: $?") & sleep 6; shot "$which-first"; for p in CoreServicesUIAgent UserNotificationCenter SecurityAgent; do events "tell process \"$p\" to get {value of every static text of window 1, name of every button of window 1}" | grep -v rror | cut -c1-300; done; from; pkill hemo; hands key 53; sleep 1; killall CoreServicesUIAgent 2> /dev/null; sleep 1
  echo "--- $which, after the user said yes"; for bits in 00c3 00e3; do xattr -rw com.apple.quarantine "$bits;$T;Safari;$I" $A; (open $A; echo "  open: $?") & sleep 7; F=$(from); echo "  $bits runs from: $F"; [ -n "$F" ] && break; shot "$which-$bits"; hands key 53; killall CoreServicesUIAgent 2> /dev/null; sleep 1; done
  if [ -n "$F" ]; then
    xattr -p com.apple.quarantine $A; mount | grep -i transl; title 'the window'; update "$which"; m=$(middle Restart); [ -n "$m" ] && { hands click $m wait 8000; echo "  after Restart: $($A/Contents/MacOS/hemo --version), it runs from $(ps -axo command | grep '[h]emo --cocoa' | head -1 | cut -c1-120) and $(pgrep -lf Hemoglobin.app | head -2 | cut -c1-160 | tr '\n' ';'); the mark: $(xattr -p com.apple.quarantine $A 2>&1 | cut -c1-80)"; shot "$which-restarted"; }
    hands key 12 cmd wait 2500
    mkdir -p ~/Applications; rm -rf ~/Applications/Hemoglobin.app; osascript -e 'tell application "Finder" to move (POSIX file "'$A'" as alias) to (POSIX file "'$HOME'/Applications" as alias)' 2>&1 | cut -c1-160; xattr -p com.apple.quarantine ~/Applications/Hemoglobin.app; open ~/Applications/Hemoglobin.app; sleep 6; echo "  moved, it runs from: $(from)"
    if [ $which = old ]; then A=~/Applications/Hemoglobin.app update "$which-moved"; fi; hands key 12 cmd wait 2500
  fi
  pkill hemo; rm -rf $A ~/Applications/Hemoglobin.app; clean
done
true
