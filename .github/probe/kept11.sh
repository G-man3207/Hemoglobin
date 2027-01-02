#!/bin/bash
. .github/mac-tools.sh; set +u; P=$PWD/.github/probe; H="$HOME/Library/Application Support/hemo"; D="$H/default"; A=/tmp/m/Hemoglobin.app; n=${TABS:-24}
clang -fobjc-arc -framework Cocoa -Wno-deprecated-declarations -o /tmp/start9 $P/start9.m 2>&1 | grep -A3 error; clang -fobjc-arc -framework Cocoa -Wno-objc-method-access -o /tmp/screen2 $P/screen2.m 2>&1 | grep error; /tmp/screen2 1600 1000 0 0 0 main > /dev/null & screen=$!; sleep 6
python3 - <<'PY'
import struct, zlib
def part(kind, d): return struct.pack('>I', len(d)) + kind + d + struct.pack('>I', zlib.crc32(kind + d))
open('site/favicon.ico', 'wb').write(b'\x89PNG\r\n\x1a\n' + part(b'IHDR', struct.pack('>IIBBBBB', 32, 32, 8, 2, 0, 0, 0)) + part(b'IDAT', zlib.compress((b'\0' + b'\xff\x00\x66' * 32) * 32)) + part(b'IEND', b''))
PY
echo '<!doctype html><title>A site</title><h1>A site</h1><p>Words.' > site/one.html
cat > /tmp/squares.swift <<'X'
import Cocoa
let b = NSBitmapImageRep(data: try! Data(contentsOf: URL(fileURLWithPath: CommandLine.arguments[1])))!; var count = 0
for y in stride(from: 26, to: 120, by: 4) { var run = 0, here = 0; for x in 0..<b.pixelsWide { let c = b.colorAt(x: x, y: y)!; if c.redComponent > 0.85 && c.greenComponent < 0.25 && c.blueComponent > 0.25 && c.blueComponent < 0.6 { run += 1; if run == 9 { here += 1 } } else { run = 0 } }; count = max(count, here) }
print(count)
X
swiftc -O -o /tmp/squares /tmp/squares.swift 2>&1 | grep error
over() { events "set frontmost of $US to true" > /dev/null; hands key 12 cmd; for i in $(seq 60); do [ "$(pgrep -x hemo | wc -l | tr -d ' ')" = 0 ] && break; sleep 0.1; done; pkill -9 -x hemo; sleep 1; }
left() { find "$D" -name '.*blood-tmp-2147*' | wc -l | tr -d ' '; }
for w in ${WHO:-trial old}; do [ -f /tmp/$w.zip ] || continue; rm -rf /tmp/m "$H" ~/Library/Caches/hemo; mkdir -p /tmp/m "$D"; ditto -xk /tmp/$w.zip /tmp/m; echo on > "$D/reopens"; echo '1560 860 at 10 40' > "$D/window"; { echo '[Favourites]'; for i in 91 92 93 94; do echo "http://s$i.localhost:8765/one.html Pin $i"; done; echo '[Bookmarks]'; } > "$D/bookmarks"
  echo "=== $w, $($A/Contents/MacOS/hemo --version), macOS $(sw_vers -productVersion)"; open -a $A http://s1.localhost:8765/one.html; sleep 5; for i in $(seq 2 $n) 91 92 93 94; do open -a $A http://s$i.localhost:8765/one.html; sleep 0.5; done; sleep 6; echo "  pictures kept: $(ls "$D/icons" 2> /dev/null | wc -l | tr -d ' ')"; over
  for how in cold warm cold2; do for d in "" icons storage; do mkdir -p "$D/$d"; for i in 1 2 3; do echo x > "$D/$d/.cookies.blood-tmp-2147483646-$i"; done; done; echo x > "$D/.cookies.blood-tmp-$$-1"; [ $how = warm ] || { sudo purge; sleep 2; }
    r=$(/tmp/start9 30 open -a $A); screencapture -x out/$w-$how-at-0.png; t=$(perl -MTime::HiRes=time -e 'print time'); g=; for i in $(seq 60); do [ "$(left)" = 0 ] && { g=$(perl -MTime::HiRes=time -e 'printf "%.0f", (time - $ARGV[0]) * 1000' $t); break; }; sleep 0.05; done; sleep 2; screencapture -x out/$w-$how-at-2.png
    echo "  $how: the window after ${r%% *} ms; pictures in the strip at once $(/tmp/squares out/$w-$how-at-0.png), 2 s later $(/tmp/squares out/$w-$how-at-2.png); leftovers gone ${g:+$g ms after the window}${g:-NOT, $(left) are there}; that of a process that lives: $([ -f "$D/.cookies.blood-tmp-$$-1" ] && echo stays || echo GONE)"; over; rm -f "$D/.cookies.blood-tmp-$$-1"; done; done
kill $screen; ls ~/Library/Logs/DiagnosticReports 2> /dev/null | grep -i hemo; rm -rf /tmp/m "$H"; true
