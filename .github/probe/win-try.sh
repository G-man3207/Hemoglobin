#!/bin/sh
# Uses the hemo of this folder on Windows the way agents and test suites do, and leaves pictures in out/, those of Chrome for comparison.
set -eux
mkdir -p out site
cat > site/index.html <<'PAGE'
<!doctype html><html lang=en><meta charset=utf-8><title>Tasks</title><style>body { font: 16px system-ui; margin: 24px } p { margin: 6px 0 }</style>
<h1>Tasks</h1><form onsubmit="event.preventDefault(); list.insertAdjacentHTML('beforeend', '<li>' + n.value); n.value = ''"><input id=n aria-label=New> <button>Add</button></form><ul id=list></ul>
<p style="font-family: sans-serif">sans-serif: Arial AVAWA fi</p><p style="font-family: serif">serif: Times fi</p><p style="font-family: monospace">monospace: Consolas 0O</p>
<p>العربية عربي، עברית, Русский, Ελληνικά, 中文字体, 日本語の文字, 한국어, ไทยน้ำ, हिन्दी क्षत्रिय, বাংলা, தமிழ், తెలుగు, ಕನ್ನಡ, മലയാളം, ქართული, Հայերեն</p>
<p style="font-size: 32px">😀 👍🏽 👩‍👩‍👧 🇸🇪 ❤️ 1️⃣ ∑ ∫ ≠ → ★</p>
<canvas id=c width=200 height=40></canvas><script>c.getContext('2d').fillRect(0, 0, 200, 40)</script>
PAGE
cat > site/fonts.html <<'PAGE'
<!doctype html><html lang=en><meta charset=utf-8><title>Fonts</title><style>body { font: 16px sans-serif; margin: 16px } p { margin: 5px 0 } b { font-weight: 300; font-size: 11px }</style>
<p style="font-family: serif">serif Hamburgefonstiv 0123 <i>italic</i> <strong>bold</strong> <em style="font-weight: 900">black</em></p><p>sans-serif Hamburgefonstiv 0123 <i>italic</i> <strong>bold</strong> <span style="font-weight: 900">black</span></p>
<p style="font-family: system-ui">system-ui Hamburgefonstiv 0123 <span style="font-weight: 300">light</span> <span style="font-weight: 600">semibold</span> <strong>bold</strong> <i>italic</i></p><p style="font-family: monospace">monospace Hamburgefonstiv 0123</p>
<p style="font-family: cursive">cursive Hamburg</p><p style="font-family: fantasy">fantasy Hamburg</p><p style="font-family: Calibri">Calibri Hamburg</p><p style="font-family: Georgia">Georgia Hamburg 0123</p>
<p lang=ja>ja 日本語の文字、直</p><p lang=zh-CN>zh-CN 中文字体，直</p><p lang=zh-TW>zh-TW 中文字體，直</p><p lang=ko>ko 한국어 글자</p><p>none 日本語の文字 中文字体 한국어 직</p>
<p style="font-family: serif">serif 日本語 中文 한국어 עברית العربية</p><p style="font-family: monospace">mono 日本語 中文 한국어 Ελλ Рус</p>
<p>العربية עברית ไทยน้ำ हिन्दी বাংলা தமிழ் ქართული Հայերեն አማርኛ ខ្មែរ ລາວ မြန်မာ བོད ᠮᠣᠩᠭᠣᠯ ᏣᎳᎩ ᓀᐦᐃᔭᐍᐏᐣ සිංහල</p>
<script>heights = () => [...document.querySelectorAll('p')].map(p => `${p.textContent.slice(0, 9)}:${p.getBoundingClientRect().height}`).join(' | '); onload = () => document.body.dataset.heights = heights()</script>
<p style="font-size: 26px">😀😃🙂 👍🏽 👩‍👩‍👧 🇸🇪 ❤️ ❤ 1️⃣ #️⃣ ☺ ☺️ ✔ ✔️ ☎ ⌚ ▶ ▶️ © ™ ♫ ⁂ ∑ ∫ √ ≠ → ⇒ ★ ☂ ⚙ 🄰 𝔸 𝒜</p>
PAGE
cat > site/signs.html <<'PAGE'
<!doctype html><html lang=en><meta charset=utf-8><title>Signs</title><style>body { font: 26px sans-serif; margin: 16px } p { margin: 0; display: inline-block }</style>
<script>for (const c of '★☺✓✔❤𝐀𝒜𝔸⌘⏎①㎏㈱〒、「の漢한𠮷⠿🂡␣⌨🖥✂☎𝄞⇒☂⚙🄰⁂♫♪▲●■→⇒∑√≠≤½₿€№™‰…•†‽ﬁʻẞ☃♠⚠✈❄➜⬅⭐') document.write(`<p><span>${c}</span></p> `)
heights = () => [...document.querySelectorAll('span')].map(p => `${p.textContent}:${p.parentNode.getBoundingClientRect().height}:${p.getBoundingClientRect().width.toFixed(1)}`).join(' | '); onload = () => document.body.dataset.heights = heights()</script>
PAGE
echo '<title>Busy</title><script>setTimeout(() => { for (;;); }, 300)</script>' > site/busy.html
python -c "print('<title>Deep</title>' + ''.join('<' + t + '>x' for t in ('div', 'b', 'table', 'li') for _ in range(3000)) + '<script>eval(\'[\'.repeat(4000) + \']\'.repeat(4000)); document.title = \'Deep and well\'</script>')" > site/deep.html
mkdir -p 'site/Grüße å 日本'; echo '<meta charset=utf-8><title>Datei</title>Schöne Grüße' > 'site/Grüße å 日本/ü 1.html'
python -m http.server 8765 --directory site > /dev/null 2>&1 &
server=$!
trap 'kill $server; ./hemo.exe quit' EXIT
hemo() { timeout 60 ./hemo.exe "$@"; }
processes() { powershell -NoProfile -Command "Get-CimInstance Win32_Process -Filter \"Name='hemo.exe'\" | Format-Table -AutoSize ProcessId, ParentProcessId, @{n='private MB';e={[int](\$_.PrivatePageCount/1MB)}}, @{n='working MB';e={[int](\$_.WorkingSetSize/1MB)}}, @{n='kernel ms';e={\$_.KernelModeTime/1e4}}, @{n='user ms';e={\$_.UserModeTime/1e4}}, ThreadCount, HandleCount, CommandLine | Out-String -Width 200" | sed '/^\s*$/d'; }
# Neither processes nor the folders of their containers.
nothing_left() { sleep 1; { processes; ls "$LOCALAPPDATA/Packages"; } > out/left.txt; if grep hemo out/left.txt; then echo 'something stays behind'; exit 1; fi; }
# What a page process says that nobody locked in.
{ hemo --page < /dev/null 2>&1 || true; } | grep "isn't locked in"
sleep 1
rm -rf "$LOCALAPPDATA/Hemoglobin"
for i in 1 2 3; do time hemo --once open data:text/html,hello; done
hemo --once open http://127.0.0.1:8765/ then fill '#n' 'Buy bread' then press Enter then screenshot out/once.png | tee out/once.txt
grep -q '+ Buy bread' out/once.txt
for i in 1 2 3; do time hemo --once open http://127.0.0.1:8765/ > /dev/null; done
for i in 1 2 3; do time hemo --once open "$(cygpath -w "$PWD/site/index.html")" > /dev/null; done
# The zone of the user, by the name that the web has for it.
tzutil //s 'W. Europe Standard Time'
hemo --once open data:text/html,x then eval 'Intl.DateTimeFormat().resolvedOptions().timeZone + new Date(2026, 6, 1).getTimezoneOffset()' | grep 'Europe/.*-120'
tzutil //s UTC
hemo --once open './site/Grüße å 日本/ü 1.html' | tee out/file.txt
grep -q 'Schöne Grüße' out/file.txt
hemo --once open http://127.0.0.1:8765/deep.html | head -c 300 | tee out/deep.txt
grep -q 'Deep and well' out/deep.txt
hemo --size 800x600@2 open http://127.0.0.1:8765/ then screenshot "$(cygpath -w "$PWD/out/session.png")" then pdf 'out\page.pdf' | tail -8
ls -la out/session.png out/page.pdf
for i in 1 2 3; do time hemo reload > /dev/null; done
processes; sleep 5; processes
for x in fonts signs; do hemo --session fonts open "http://127.0.0.1:8765/$x.html" then screenshot "out/$x.png" then eval 'heights()' | tail -2; done; hemo --session fonts quit
chrome() { "/c/Program Files/Google/Chrome/Application/chrome.exe" --headless --hide-scrollbars --window-size=1280,800 "$@"; }
for x in fonts signs; do
  chrome --screenshot="$(cygpath -w "$PWD/out/$x-chrome.png")" "http://127.0.0.1:8765/$x.html"
  chrome --dump-dom "http://127.0.0.1:8765/$x.html" | grep -ao 'data-heights="[^"]*"'
done
# Each has its certificate from somebody else.
for x in https://example.com/ https://en.wikipedia.org/wiki/Hemoglobin https://news.ycombinator.com/ https://www.sectigo.com/ https://www.digicert.com/ https://www.entrust.com/ https://www.ssl.com/; do
  n=$(echo "$x" | tr -c 'a-z\n' '-'); time hemo open "$x" then screenshot "out/$n.png" | cut -c1-200 | sed -n 2,3p
done
processes; sleep 10; processes
# A new Windows fetches most of its roots only when a program asks for one. This machine has them all and may fetch none, so that changes, and some go first:
# not those that the machine itself needs to tell GitHub how this went.
reg delete 'HKLM\SOFTWARE\Policies\Microsoft\SystemCertificates\AuthRoot' //v DisableRootAutoUpdate //f
powershell -NoProfile -Command "Get-ChildItem Cert:\\LocalMachine\\Root, Cert:\\LocalMachine\\AuthRoot | Where-Object Subject -match 'SSL Corp' | ForEach-Object { \$_.PSPath; Remove-Item \$_.PSPath }"
time hemo --once open https://www.ssl.com/ | head -c 400 | tee out/root.txt
grep -q '^SSL Certificate' out/root.txt
# Its chain has two ends, and only the nearer one counts for websites.
hemo --once open https://example.com/ | grep '^Example Domain'
# Films are unpacked by several threads, inside of the locked process.
curl -fsSo site/film.mp4 https://interactive-examples.mdn.mozilla.net/media/cc0-videos/flower.mp4
cat > site/film.html <<'PAGE'
<!doctype html><title>Film</title><video id=v src=film.mp4 muted autoplay width=400></video><canvas id=c width=400 height=225></canvas><p id=p>waiting
<script>v.ontimeupdate = () => { if (!v.currentTime) return; const x = c.getContext('2d'); x.drawImage(v, 0, 0, 400, 225); const d = x.getImageData(0, 0, 400, 225).data; let n = 0; for (let i = 0; i < d.length; i += 4) n += d[i] > 60; p.textContent = `film ${v.videoWidth}x${v.videoHeight}, ${n > 9000 ? 'there is something to see' : 'dark'}` }</script>
PAGE
hemo open http://127.0.0.1:8765/film.html then wait 'there is something to see' 15000 then screenshot out/film.png | tail -3
hemo eval 'new Promise(r => { let n = 0, from = performance.now(); const tick = () => ++n < 50 ? setTimeout(tick, 5) : r(`50 waits of 5 ms took ${performance.now() - from}`); tick() })'
hemo quit
nothing_left
# A page that never listens again ends all the same when its browser dies.
hemo open http://127.0.0.1:8765/busy.html || true
processes
powershell -NoProfile -Command "Get-CimInstance Win32_Process -Filter \"Name='hemo.exe'\" | Where-Object CommandLine -like '*--serve*' | ForEach-Object { Stop-Process -Force -Id \$_.ProcessId }"
nothing_left
{ echo '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-06-18","capabilities":{},"clientInfo":{"name":"try","version":"1"}}}'; echo '{"jsonrpc":"2.0","method":"notifications/initialized"}'
  echo '{"jsonrpc":"2.0","id":2,"method":"tools/call","params":{"name":"open","arguments":{"url":"http://127.0.0.1:8765/"}}}'; sleep 5; } | hemo mcp | cut -c1-600 | tee out/mcp.txt
grep -q 'Tasks' out/mcp.txt
nothing_left
# Ctrl+Break, which is what Ctrl+C is for a group of processes of its own, ends the driver with its browsers.
cat > driver.py <<'DRIVER'
import json, signal, subprocess, time, urllib.request
p = subprocess.Popen(['hemo.exe', 'driver', '4444'], creationflags=subprocess.CREATE_NEW_PROCESS_GROUP)
def ask(path, body=None, method=None):
    r = urllib.request.Request('http://127.0.0.1:4444' + path, None if body is None else json.dumps(body).encode(), {'Content-Type': 'application/json'}, method=method)
    return json.load(urllib.request.urlopen(r, timeout=20))['value']
time.sleep(1)
s = ask('/session', {'capabilities': {'alwaysMatch': {'platformName': 'windows'}}})['sessionId']
ask(f'/session/{s}/url', {'url': 'http://127.0.0.1:8765/'})
assert ask(f'/session/{s}/title') == 'Tasks'
p.send_signal(signal.CTRL_BREAK_EVENT)
print('the driver ended with', p.wait(10))
DRIVER
python driver.py
nothing_left
npm install --no-save --ignore-scripts --silent puppeteer-core@26.3.0 playwright-core
cat > suite.mjs <<'SUITE'
import puppeteer from 'puppeteer-core'
import { firefox } from 'playwright-core'
const at = 'http://127.0.0.1:8765/', executablePath = process.cwd() + '\\hemo.exe'
const b = await puppeteer.launch({ browser: 'firefox', executablePath })
const p = await b.newPage()
await p.goto(at)
await p.type('#n', 'Milk')
await p.click('button')
console.log('Puppeteer:', await b.version(), await p.$eval('#list', x => x.innerText), await p.evaluate(() => navigator.platform + ' ' + navigator.userAgent))
await b.close()
const f = await firefox.launch({ executablePath, channel: 'moz-firefox' })
const q = await f.newPage()
await q.goto(at)
await q.getByLabel('New').fill('Tea and more')
await q.getByLabel('New').press('ControlOrMeta+a')
await q.keyboard.type('Tea')
await q.getByRole('button', { name: 'Add' }).click()
console.log('Playwright:', await q.locator('#list').innerText())
await q.screenshot({ path: 'out/playwright.png' })
await f.close()
SUITE
node suite.mjs | tee out/suites.txt
grep -q 'Milk Win32' out/suites.txt && grep -q 'Playwright: Tea$' out/suites.txt
nothing_left
