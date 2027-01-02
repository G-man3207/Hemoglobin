#!/bin/bash
mkdir -p out; sw_vers | tail -2; chmod +x hemo; ./hemo --version; G='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'; P=$PWD/.github/probe; python3 -c 'import PIL' 2>/dev/null || perl -e 'alarm 90; exec @ARGV' pip3 install -q --only-binary :all: --break-system-packages pillow 2>&1 | tail -1
for z in 1 2; do "$G" --headless=new --user-data-dir=/tmp/c-ping$z --force-device-scale-factor=$z --window-size=1000,1500 --hide-scrollbars --screenshot=$PWD/out/chrome-$z.png "file://$P/px-ping.html" 2>/dev/null
  ./hemo resize 1000x1500@$z > /dev/null; ./hemo open "file://$P/px-ping.html" > /dev/null; sleep 3; ./hemo screenshot out/ours-$z.png > /dev/null; done
./hemo eval 'JSON.stringify(["PingFang SC", "PingFang TC", "PingFang HK", "PingFang MO"].map(f => { const c = document.createElement("canvas").getContext("2d"); c.font = `40px "${f}"`; const m = c.measureText("我们Hello"); return [f, m.width, m.actualBoundingBoxAscent, m.fontBoundingBoxAscent, m.fontBoundingBoxDescent].join(" ") }))'
"$G" --headless=new --user-data-dir=/tmp/c-pingm --dump-dom 'data:text/html,<meta charset=utf-8><script>document.title=JSON.stringify(["PingFang SC","PingFang TC","PingFang HK","PingFang MO"].map(f=>{const c=document.createElement("canvas").getContext("2d");c.font="40px \""+f+"\"";const m=c.measureText("我们Hello");return [f,m.width,m.actualBoundingBoxAscent,m.fontBoundingBoxAscent,m.fontBoundingBoxDescent].join(" ")}))</script>' 2>/dev/null | grep -o '<title>.*</title>'
python3 - <<'Y'
from PIL import Image
sizes = [11, 12, 13, 14, 15, 16, 18, 20, 24, 32]
names = [(f'{s} px', round(s * 1.5)) for s in sizes] + [(f'weight {k}', 32) for k in (100, 200, 300, 400, 500, 600, 700, 900)] + [(n, 32) for n in ('PingFang TC', 'PingFang HK', 'PingFang MO', 'Helvetica zh-CN', 'Helvetica zh-TW', 'Helvetica zh-HK', 'Helvetica ja', 'Helvetica, no language', 'sans-serif zh-CN', 'sans-serif zh-TW', 'system-ui zh-CN', 'system-ui zh-TW')] + [('down', 260)]
for z in (1, 2):
    a, b = [Image.open(f'out/{n}-{z}.png').convert('L') for n in ('chrome', 'ours')]; y = 10; print(f'--- at {z}: {a.size} {b.size}')
    for n, h in names:
        box = (0, round(y * z), min(a.size[0], b.size[0]), round((y + h) * z)); p, q = a.crop(box).tobytes(), b.crop(box).tobytes(); y += h
        ink = sum(255 - v for v in p); mine = sum(255 - v for v in q); off = sum(abs(u - v) for u, v in zip(p, q)) / 2; print(f'  {n}: ink {mine / max(ink, 1) * 100:.0f} % of theirs, {off / max(ink, 1) * 100:.1f} % of it elsewhere')
Y
true
