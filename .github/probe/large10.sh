#!/bin/bash
. .github/mac-tools.sh; set +u; P=$PWD/.github/probe; H="$HOME/Library/Application Support/hemo"; A=/tmp/m/Hemoglobin.app; U=http://127.0.0.1:8765; V=http://127.0.0.1:8767; C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'
. $P/warm10.sh
which ffmpeg > /dev/null || HOMEBREW_NO_AUTO_UPDATE=1 brew install -q ffmpeg > /dev/null 2>&1; [ -d /Library/Audio/Plug-Ins/HAL/BlackHole2ch.driver ] || { HOMEBREW_NO_AUTO_UPDATE=1 brew install --quiet blackhole-2ch > /dev/null 2>&1; sudo killall coreaudiod; sleep 4; }
clang -framework CoreAudio -framework CoreFoundation -o /tmp/use-sound $P/use-sound.c 2>&1 | grep error; clang -O2 -framework CoreAudio -framework CoreFoundation -o /tmp/gaps10 $P/gaps10.c 2>&1 | grep -A3 error; clang -fobjc-arc -framework Cocoa -Wno-objc-method-access -o /tmp/screen2 $P/screen2.m 2>&1 | grep error
clang -O2 -fobjc-arc -framework Cocoa -framework ScreenCaptureKit -framework CoreMedia -framework CoreVideo -framework ImageIO -o /tmp/film9 $P/film9.m 2>&1 | grep -A3 error; echo "  the sound goes to: $(/tmp/use-sound BlackHole | tail -1)"; sysctl -n machdep.cpu.brand_string hw.ncpu | tr '\n' ' '; echo
mkdir -p site/films; cp $P/large10.html $P/ping10.html site/; ffmpeg -v error -f lavfi -i testsrc2=size=640x480:rate=30 -t 90 -pix_fmt yuv420p -colorspace bt709 -color_primaries bt709 -color_trc bt709 -color_range tv -y -c:v libx264 -profile:v main -level 3.0 -preset veryfast -b:v 1M -g 150 -movflags frag_keyframe+empty_moov+default_base_moof site/films/small.mp4
ffmpeg -v error -f lavfi -i sine=frequency=600:sample_rate=48000 -af volume=10dB -ac 2 -t 90 -y -c:a libopus -b:a 128k -f webm site/films/tone.weba
cat > /tmp/ping.py <<'PY'
import http.server, socketserver
class H(http.server.BaseHTTPRequestHandler):
    protocol_version = 'HTTP/1.1'
    def do_GET(self):
        body = open('site/ping10.html', 'rb').read() if self.path == '/' else b'x'
        self.send_response(200); self.send_header('content-type', 'text/html' if self.path == '/' else 'text/plain'); self.send_header('content-length', str(len(body))); self.end_headers(); self.wfile.write(body)
    def log_message(self, *a): pass
class S(http.server.ThreadingHTTPServer):
    daemon_threads = True
    def server_bind(self): socketserver.TCPServer.server_bind(self); self.server_name, self.server_port = '127.0.0.1', 8767
S(('127.0.0.1', 8767), H).serve_forever()
PY
python3 /tmp/ping.py > /dev/null 2>&1 & pings=$!
cat > /tmp/work.py <<'PY'
import subprocess, sys, time
def now():
    d = {}
    for l in subprocess.run(['ps', '-axo', 'pid=,time=,command='], capture_output=True, text=True).stdout.splitlines():
        pid, t, c = l.split(None, 2); is_ours = 'hemo' in c and not any(x in c for x in ('python', 'bash', 'runner/work', 'ffmpeg'))
        if 'AppleScript' in c or 'osascript' in c: continue
        if not is_ours and not any(x in c for x in ('Google Chrome', 'Safari', 'com.apple.WebKit', 'VTDecoderXPC', 'WindowServer', 'coreaudiod')): continue
        m, s = t.rsplit(':', 1); part = ('films' if '--films' in c else 'page' if '--page' in c else 'window' if '--cocoa' in c else 'browser') if is_ours else 'page' if 'type=renderer' in c or 'WebContent' in c else 'films' if 'type=gpu' in c or 'WebKit.GPU' in c or 'VTDecoder' in c else 'WindowServer' if 'WindowServer' in c else 'coreaudiod' if 'coreaudiod' in c else 'browser'
        d[pid] = (part, sum(int(x) * 60 ** (i + 1) for i, x in enumerate(reversed(m.split(':')))) + float(s))
    return d
a, t = now(), time.monotonic(); time.sleep(float(sys.argv[1])); b, t = now(), time.monotonic() - t; out = {}
for pid, (part, s) in b.items(): out[part] = out.get(part, 0) + s - a.get(pid, (part, 0))[1]
print('  '.join(f'{k} {out[k] / t * 1000:.0f}' for k in ('page', 'films', 'window', 'browser', 'WindowServer', 'coreaudiod') if k in out), 'ms a second')
PY
/tmp/screen2 ${SCREEN:-2560 1440} 1 0 0 main & screen=$!; sleep 7; /tmp/screen2
title() { events "get name of every window of $W1" | tr ',' '\n' | sed 's/ — Hemoglobin//; s/ - Google Chrome.*//; s/^ *//' | grep "^$1" | tr '\n' ',' | cut -c1-260; }
titles() { events "get name of every window of $W1" | sed 's/ — Hemoglobin//g; s/ - Google Chrome[^,]*//g' | grep -oE "$1 .*" | cut -c1-330; }
for w in ${WHO:-trial old chrome safari}; do case $w in safari) W1='process "Safari"';; chrome) W1='process "Google Chrome"';; *) [ -f /tmp/$w.zip ] || continue; W1=$US; rm -rf /tmp/m; mkdir /tmp/m; ditto -xk /tmp/$w.zip /tmp/m; warm;; esac; echo "=== $w, macOS $(sw_vers -productVersion)"
  for way in ${WAYS:-plain round light writes}; do for ping in '' ping; do
    case $w in safari) open -a Safari "$U/large10.html?$way"; sleep 5;; chrome) rm -rf /tmp/c-la; ("$C" --user-data-dir=/tmp/c-la --no-first-run --no-default-browser-check --disable-search-engine-choice-screen "$U/large10.html?$way" > /dev/null 2>&1 < /dev/null) & sleep 7;; *) rm -rf "$H"; open -a $A "$U/large10.html?$way"; sleep 5;; esac
    events "set position of window 1 of $W1 to {0, 26}" > /dev/null; events "set size of window 1 of $W1 to {1980, 1330}" > /dev/null; events "set frontmost of $W1 to true" > /dev/null; sleep 1; hands click 700 700 wait 300
    if [ -n "$ping" ]; then hands key 45 cmd wait 1500 key 37 cmd wait 400 type '127.0.0.1:8767/' key 36 wait 1200; events "set position of window 1 of $W1 to {2000, 40}" > /dev/null; events "set size of window 1 of $W1 to {540, 400}" > /dev/null; fi; sleep 4.3
    /tmp/gaps10 BlackHole 9 600 > /tmp/heard.txt 2>&1 & ear=$!; c=$(python3 /tmp/work.py 8); wait $ear; sleep 1.6; s=$(KEEP=0 TIMES=3 /tmp/film9 30 150 480 180 1000 x mark wait 1 | grep -oE '[0-9]+ pictures')
    echo "    $way${ping:+ and a ping}: $(titles 'Large' | head -1)"; echo "        on the screen ${s:-?} in 1 s | SOUND $(cat /tmp/heard.txt) | $c"; [ -z "$ping" ] && screencapture -x -t jpg out/$w-$way.jpg
    [ "$way$ping" = light ] && case $w in trial|old) for p in $(pgrep -x hemo); do echo "        $(ps -o command= -p $p | sed 's/.*hemo *//; s/^$/the browser/' | cut -c1-9): $(sudo taskinfo $p 2> /dev/null | grep -iE 'policy|role|nap|qos|boost|background' | tr -s ' \t' ' ' | tr '\n' ';' | cut -c1-420)"; done;; esac
    case $w in safari) pkill -x Safari; sleep 1;; chrome) pkill -f 'Google Chrome'; sleep 1.5;; *) hands key 12 cmd wait 1200; pkill -x hemo; sleep 0.8;; esac; done; done; done
kill $pings $screen 2> /dev/null; /tmp/use-sound Apple > /dev/null; rm -rf site/films /tmp/m "$H" /tmp/c-la; true
