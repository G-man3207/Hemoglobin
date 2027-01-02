#!/bin/bash
. .github/mac-tools.sh; set +u
P=$PWD/.github/probe; swiftc -O -o /tmp/costs $P/costs.swift 2>&1 | grep error; clang -fobjc-arc -framework Cocoa -Wno-objc-method-access -o /tmp/screen2 $P/screen2.m 2>&1 | grep error; make_app; A=$PWD/out/Hemoglobin.app; mkdir -p site/films; cp $P/cost.html site/
T=https://test-videos.co.uk/vids/bigbuckbunny; B=Big_Buck_Bunny_1080_10s_5MB; get() { curl -sfL -m 120 -o site/films/$1 $T/$2 || echo "no film $1"; }
get h264.mp4 mp4/h264/1080/$B.mp4; get av1.mp4 mp4/av1/1080/$B.mp4; get vp9.webm webm/vp9/1080/$B.webm
which ffmpeg > /dev/null || HOMEBREW_NO_AUTO_UPDATE=1 brew install -q ffmpeg > /dev/null 2>&1; ffmpeg -v error -nostdin -y -i site/films/h264.mp4 -t 6 -an -vf scale=3840:2160 -c:v libx264 -preset veryfast -b:v 16M site/films/h264-4k.mp4
for x in site/films/*; do echo "  $(basename $x) $(ffprobe -v error -select_streams v -show_entries stream=codec_name,width,height,avg_frame_rate -of csv=p=0 $x)"; done
cat > /tmp/clock.py <<'W'
import http.server, socketserver, time, functools
class Clock(http.server.SimpleHTTPRequestHandler):
    def log_message(self, *a): pass
    def do_GET(self):
        if self.path.startswith('/seen'):
            with open('/tmp/seen.txt', 'a') as f: f.write(f'{time.time():.2f} {self.path[6:]}\n')
            self.send_response(204); self.end_headers(); return
        r = self.headers.get('Range')
        if r and '/films/' in self.path:
            d = open('site' + self.path, 'rb').read(); a, b = r[6:].split('-'); a = int(a); b = min(int(b) if b else len(d) - 1, len(d) - 1)
            self.send_response(206); self.send_header('Content-Range', f'bytes {a}-{b}/{len(d)}'); self.send_header('Content-Length', str(b - a + 1)); self.send_header('Content-Type', 'video/webm' if 'webm' in self.path else 'video/mp4'); self.end_headers()
            try: self.wfile.write(d[a:b + 1])
            except OSError: pass
            return
        super().do_GET()
class Here(http.server.ThreadingHTTPServer):
    def server_bind(self): socketserver.TCPServer.server_bind(self); self.server_name, self.server_port = '127.0.0.1', 8767
Here(('127.0.0.1', 8767), functools.partial(Clock, directory='site')).serve_forever()
W
python3 /tmp/clock.py & clock=$!; /tmp/screen2 1512 982 1 0 0 main & second=$!; sleep 7; /tmp/screen2; U=http://127.0.0.1:8767/cost.html
C() { open -na 'Google Chrome' --args --user-data-dir=/tmp/chrome-cost$1 --no-first-run --no-default-browser-check --disable-search-engine-choice-screen --window-position=60,60 --window-size=1300,800 $3 "$2"; }
seen() { python3 - $1 <<'W'
import sys
l = [x.split(' ', 1) for x in open('/tmp/seen.txt') if ' ' in x]; r = [(float(t), *p.strip().split('&')) for t, p in l if p.startswith(sys.argv[1] + '&')][-14:]
if len(r) < 2: print('      no word of it:', [x[1].strip() for x in l[-3:]]); sys.exit()
a, b = r[0], r[-1]; print(f'      {(int(b[2]) - int(a[2])) / (b[0] - a[0]):.1f} pictures a second, {int(b[3]) - int(a[3])} lost, in {b[4]}')
W
}
[[ $WHO = *old* ]] && { curl -fsSL -o /tmp/old.zip https://github.com/G-man3207/Hemoglobin/releases/download/v${OLD:-0.6.3}/Hemoglobin-macos-arm64.zip; ditto -xk /tmp/old.zip /tmp/old; }
for film in ${FILMS:-h264.mp4 vp9.webm av1.mp4 h264-4k.mp4}; do for who in ${WHO:-ours chrome soft}; do
  : > /tmp/seen.txt; echo "--- $film, $who"
  case $who in old) rm -rf "$HOME/Library/Application Support/hemo"; open -a /tmp/old/Hemoglobin.app "$U?f=$film&who=old"; W=hemo; sleep 5; events "set position of window 1 of $US to {60, 60}" > /dev/null; events "set size of window 1 of $US to {${SIZE:-1300, 800}}" > /dev/null;;
    ours) rm -rf "$HOME/Library/Application Support/hemo"; open -a $A "$U?f=$film&who=ours"; W=hemo; sleep 5; events "set position of window 1 of $US to {60, 60}" > /dev/null; events "set size of window 1 of $US to {${SIZE:-1300, 800}}" > /dev/null;;
    chrome) C 1 "$U?f=$film&who=chrome"; W='Google Chrome';; soft) C 2 "$U?f=$film&who=soft" --disable-accelerated-video-decode; W='Google Chrome';; esac
  sleep 9; hands move 1500 970; sudo /tmp/costs 12; seen $who; screencapture -x -D 1 "out/$film-$who.jpg" -t jpg
  [ -n "$SIZE" ] && { hands key 12 cmd wait 2500; pkill -x hemo; continue; }
  hands key 3 cmd ctrl wait 6000 move 1500 970 wait 1000; echo "      the whole screen:"; sudo /tmp/costs 12; seen $who; screencapture -x -D 1 "out/$film-$who-full.jpg" -t jpg
  hands key 3 cmd ctrl wait 2500 key 12 cmd wait 2500; pkill -x hemo; pkill -f 'Google Chrome'; sleep 2
done; done
"/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" --version; kill $clock $second; rm -rf out/Hemoglobin.app site/films /tmp/chrome-cost*; true
