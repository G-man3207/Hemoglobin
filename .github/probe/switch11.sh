#!/bin/bash
. .github/mac-tools.sh; set +u; P=$PWD/.github/probe
clang -fobjc-arc -framework Cocoa -o /tmp/tabs11 $P/tabs11.m 2>&1 | grep -A3 error; clang -fobjc-arc -framework Cocoa -Wno-deprecated-declarations -o /tmp/start9 $P/start9.m 2>&1 | grep -A3 error; clang -fobjc-arc -framework Cocoa -Wno-objc-method-access -o /tmp/screen2 $P/screen2.m 2>&1 | grep error; swiftc -o /tmp/set-looks $P/set-looks.swift 2>&1 | grep error
cat > site/says.html <<'PAGE'
<!doctype html><meta charset=utf-8><meta name=color-scheme content="light dark"><title>…</title><h1 id=h></h1><p>Words, in a page that says in its title what it holds.</p><textarea autofocus rows=4 cols=50></textarea><p><a href="/second.html" download=second.txt>a file</a> <label><input type=checkbox> a tick</label></p>
<script>const n = location.search.slice(1), t = document.querySelector('textarea'), dark = matchMedia('(prefers-color-scheme: dark)'), still = matchMedia('(prefers-reduced-motion: reduce)'), more = matchMedia('(prefers-contrast: more)'); h.textContent = 'Page ' + n
const say = () => document.title = `${n}:${t.value}|${innerWidth}x${innerHeight}@${Math.round(devicePixelRatio * 100) / 100}|${dark.matches ? 'dark' : 'light'}${still.matches ? ' still' : ''}${more.matches ? ' contrast' : ''}`
t.oninput = onresize = dark.onchange = still.onchange = more.onchange = say; say(); setInterval(say, 500)</script>
PAGE
rm -rf /tmp/m; mkdir /tmp/m; ditto -xk /tmp/${WHO:-trial}.zip /tmp/m; /tmp/screen2 1600 1000 ${FINE:-0} 0 0 main & screen=$!; sleep 6; echo "=== ${WHO:-trial}, $(/tmp/m/Hemoglobin.app/Contents/MacOS/hemo --version), macOS $(sw_vers -productVersion)"
python3 -u $P/switch11.py; kill $screen; ls ~/Library/Logs/DiagnosticReports 2> /dev/null | grep -i hemo; rm -rf /tmp/m; true
