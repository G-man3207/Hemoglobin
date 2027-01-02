#!/bin/bash
. .github/mac-tools.sh
P=.github/probe; profile="$HOME/Library/Application Support/hemo/default"; rm -rf "$HOME/Library/Application Support/hemo"; mkdir -p "$profile"
swiftc -o /tmp/things .github/mac-things.swift 2>&1 | grep error
go() { hands key 37 cmd wait 300 type "$1" key 36 wait ${2:-1300}; }
press() { echo "$2: $(/tmp/things press "$1" "$2" | tail -1)"; sleep ${3:-1}; }
pick() { events "click menu item \"$2\" of menu 1 of menu bar item \"$1\" of menu bar 1 of $US" | head -c 160; echo; sleep ${3:-1}; }
colours() { local name=$1; shift; screencapture -C -x /tmp/c.png; python3 - "$name" $(place) "$@" <<'PY'
import struct, sys, zlib
d = open('/tmp/c.png', 'rb').read(); i = 8; idat = b''
while i < len(d):
    n, k = struct.unpack('>I4s', d[i:i + 8]); p = d[i + 8:i + 8 + n]
    if k == b'IHDR': W, H, bits, kind = struct.unpack('>IIBB', p[:10])
    if k == b'IDAT': idat += p
    i += n + 12
raw = zlib.decompress(idat); bpp = (4 if kind == 6 else 3) * bits // 8; row = W * bpp; prev = bytearray(row); rows = []
for y in range(H):
    f = raw[y * (row + 1)]; r = bytearray(raw[y * (row + 1) + 1:(y + 1) * (row + 1)])
    if f == 1:
        for x in range(bpp, row): r[x] = r[x] + r[x - bpp] & 255
    elif f == 2:
        for x in range(row): r[x] = r[x] + prev[x] & 255
    elif f == 3:
        for x in range(row): r[x] = r[x] + ((r[x - bpp] if x >= bpp else 0) + prev[x]) // 2 & 255
    elif f == 4:
        for x in range(row):
            a = r[x - bpp] if x >= bpp else 0; b = prev[x]; c = prev[x - bpp] if x >= bpp else 0; p = a + b - c; pa, pb, pc = abs(p - a), abs(p - b), abs(p - c)
            r[x] = r[x] + (a if pa <= pb and pa <= pc else b if pb <= pc else c) & 255
    rows.append(r); prev = r
name, wx, wy = sys.argv[1], int(sys.argv[2]), int(sys.argv[3]); at = list(map(int, sys.argv[6:]))
print(name + ':', ' '.join('%d,%d=%s' % (x, y, '#' + ''.join('%02x' % rows[wy + y][(wx + x) * bpp + k * bits // 8] for k in range(3))) for x, y in zip(at[::2], at[1::2])))
PY
}
printf '%s\n' '[Bookmark bar]' 'http://127.0.0.1:8765/second.html Second' 'http://127.0.0.1:8765/plain.html?a Plain A' '[Bookmark bar/Work]' 'http://127.0.0.1:8765/plain.html?b At work' > "$profile/bookmarks"
cat > site/plain.html <<'PAGE'
<!doctype html><title>Plain</title><body style="margin: 0; background: #fff; color: #000; font: 20px/30px system-ui"><div style="position: absolute; left: 0; top: 200px; width: 200px; height: 200px; background: #ffe08a"></div><p style="margin: 20px">Black on white, and <a href=/second.html>a link</a></p>
<script>const id = location.search.slice(1); let clicks = 0; onclick = () => clicks++; setInterval(() => document.title = `Plain ${id} ${innerWidth}x${innerHeight} ${matchMedia('(prefers-color-scheme: dark)').matches ? 'dark' : 'light'} ${clicks} clicks ${document.hasFocus() ? 'here' : 'not here'}`, 200)</script>
PAGE
menu() { hands click $(at $1 $2) wait 900; }
tap() { local p; p=$(/tmp/things tree 40 | grep -E "\) (\S+ )?$1( / .*)? at [0-9]" | tail -1 | sed 's/.* at \([-0-9]*\),\([-0-9]*\) \([0-9]*\)x\([0-9]*\)$/\1 \2 \3 \4/' | awk '{ print int($1 + $3 / 2), int($2 + $4 / 2) }'); if [ -n "$p" ]; then hands click $p wait ${2:-900}; else echo "THERE IS NO “$1”"; fi; }
make_app; open out/Hemoglobin.app; sleep 5; events "set position of window 1 of $US to {25, 40}"; events "set size of window 1 of $US to {973, 653}"; sleep 1; go 'http://127.0.0.1:8765/plain.html?a'
echo '--- All pages dark'; title 'light'; colours 'light' 500 500 100 380
menu 948 58; tap 'All pages' 1500; title 'all pages'; colours 'all pages' 500 500 100 380; shot 'all-pages-dark'
hands key 15 cmd wait 1500; colours 'after a reload' 500 500 100 380; menu 948 58; tap 'On' 1500; title 'only the window'; colours 'only the window' 500 500 100 380; menu 948 58; tap 'Off' 1500; title 'off again'; colours 'off' 500 500 100 380; shot 'light-again'
echo '--- The bar of bookmarks'; hands key 11 cmd shift wait 1200; title 'with the keys for the bar'; shot 'bar'
/tmp/things tree 40 | grep -i 'plain\|second\|work\|drag the button' | head; tap 'Second' 1500; title 'a bookmark of the bar'; tap 'Work' 1000; shot 'bar-folder'; hands key 53 wait 300; pick View 'Bookmark Bar'; title 'without it, by the menu View'
echo '--- The side'; hands key 1 cmd shift wait 1500; shot 'side'; title 'at the side'
echo '--- Pages beside each other'; go 'http://127.0.0.1:8765/plain.html?a'; hands key 17 cmd wait 600; go 'http://127.0.0.1:8765/plain.html?b'
hands key 18 cmd wait 700 right $(at 460 44) wait 900; shot 'menu-of-a-link'; tap 'Open link side by side' 2500; shot 'beside'; title 'two beside each other'
hands click $(at 400 500) wait 600; title 'a click on the left one'; hands click $(at 850 500) wait 600; title 'a click on the right one'; hands move $(at 850 500) wheel 0 -300 wait 500; shot 'beside-2'; colours 'both' 400 560 850 560
/tmp/things tree 40 | grep -i 'AXWebArea' | cut -c1-200
echo '--- The side put away'; hands key 1 cmd shift wait 1200; shot 'side-away'; title 'put away'; /tmp/things tree 40 | grep -i 'comes back\|Keep it here' | head -3
hands move $(at 400 300) wait 300 move $(at 100 300) wait 100 move $(at 2 300) wait 900; shot 'side-comes'; hands move $(at 600 400) wait 1200; shot 'side-gone-again'; hands key 1 cmd shift wait 1200; title 'back at the side'
hands key 1 cmd shift wait 1000; tap 'Keep it here' 1200; title 'after a click on Keep it here'; shot 'side-kept'
echo '--- A whole screen with the side'; hands key 1 cmd shift wait 1000; go 'http://127.0.0.1:8765/plain.html?c'; title 'a page'; hands key 3 cmd ctrl wait 2800; shot 'side-full'; hands click 100 500 wait 700; title 'a click at the left'; hands key 3 cmd ctrl wait 2500
hands key 12 cmd wait 3000; open out/Hemoglobin.app; sleep 5; shot 'side-new-start'; title 'after a new start'; hands key 12 cmd wait 2500; echo "so many are left: $(pgrep hemo | wc -l)"; ls ~/Library/Logs/DiagnosticReports 2>/dev/null | grep -i hemo
rm -rf out/Hemoglobin.app "$HOME/Library/Application Support/hemo"
