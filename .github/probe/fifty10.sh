#!/bin/bash
. .github/mac-tools.sh; set +u; P=$PWD/.github/probe; H="$HOME/Library/Application Support/hemo"; A=/tmp/m/Hemoglobin.app; U=http://127.0.0.1:8765; C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'; R=${RATE:-50}
. $P/warm10.sh
which ffmpeg > /dev/null || HOMEBREW_NO_AUTO_UPDATE=1 brew install -q ffmpeg > /dev/null 2>&1; [ -d /Library/Audio/Plug-Ins/HAL/BlackHole2ch.driver ] || { HOMEBREW_NO_AUTO_UPDATE=1 brew install --quiet blackhole-2ch > /dev/null 2>&1; sudo killall coreaudiod; sleep 4; }
clang -framework CoreAudio -framework CoreFoundation -o /tmp/use-sound $P/use-sound.c 2>&1 | grep error; clang -O2 -framework CoreAudio -framework CoreFoundation -o /tmp/gaps10 $P/gaps10.c 2>&1 | grep -A3 error; clang -O2 -fobjc-arc -framework Cocoa -framework ScreenCaptureKit -framework CoreMedia -framework CoreVideo -framework ImageIO -o /tmp/film9 $P/film9.m 2>&1 | grep -A3 error
echo "  the sound goes to: $(/tmp/use-sound BlackHole | tail -1)"; mkdir -p site/films; cp $P/fifty10.html site/fifty.html; M="-movflags frag_keyframe+empty_moov+default_base_moof"; B="-colorspace bt709 -color_primaries bt709 -color_trc bt709 -color_range tv"
for s in 1280x720:720:4M 1920x1080:1080:8M; do IFS=: read -r size n rate <<< "$s"; [[ " ${FILMS:-720 1080} " == *"$n"* ]] || continue; S="-f lavfi -i testsrc2=size=$size:rate=$R -t 40 -pix_fmt yuv420p $B -y"
  ffmpeg -v error $S -c:v libx264 -preset veryfast -b:v $rate -g $((R * 2)) $M site/films/$n.mp4; ffmpeg -v error $S -c:v libvpx-vp9 -deadline realtime -cpu-used 8 -row-mt 1 -b:v $rate -g $((R * 2)) site/films/$n.webm; ffmpeg -v error $S -c:v libsvtav1 -preset 11 -b:v $rate -g $((R * 2)) $M -f mp4 site/films/$n.av1 2> /dev/null; done
T="-f lavfi -i sine=frequency=600:sample_rate=48000 -af volume=10dB -ac 2 -t 40 -y"; ffmpeg -v error $T -c:a aac -b:a 128k $M -f mp4 site/films/tone.m4a; ffmpeg -v error $T -c:a libopus -b:a 128k -f webm site/films/tone.weba
ls -la site/films | tail -n +4 | awk '{ print "    " $9, $5 }' | tr '\n' ' '; echo
cat > /tmp/work.py <<'PY'
import subprocess, sys, time
def now():
    d = {}
    for l in subprocess.run(['ps', '-axo', 'pid=,time=,command='], capture_output=True, text=True).stdout.splitlines():
        pid, t, c = l.split(None, 2); is_ours = 'hemo' in c and not any(x in c for x in ('python', 'bash', 'runner/work', 'ffmpeg'))
        if not is_ours and not any(x in c for x in ('Google Chrome', 'Safari', 'com.apple.WebKit', 'VTDecoderXPC')) or 'AppleScript' in c: continue
        m, s = t.rsplit(':', 1); part = ('films' if '--films' in c else 'page' if '--page' in c else 'window' if '--cocoa' in c else 'browser') if is_ours else 'page' if 'type=renderer' in c or 'WebContent' in c else 'films' if 'type=gpu' in c or 'WebKit.GPU' in c or 'VTDecoder' in c else 'browser'
        d[pid] = (part, sum(int(x) * 60 ** (i + 1) for i, x in enumerate(reversed(m.split(':')))) + float(s))
    return d
a, t = now(), time.monotonic(); time.sleep(float(sys.argv[1])); b, t = now(), time.monotonic() - t; out = {}
for pid, (part, s) in b.items(): out[part] = out.get(part, 0) + s - a.get(pid, (part, 0))[1]
print('  '.join(f'{k} {out[k] / t * 1000:.0f}' for k in ('page', 'films', 'window', 'browser') if k in out), 'ms a second')
PY
title() { events "get name of window 1 of $W1" | sed 's/ — Hemoglobin//; s/ - Google Chrome.*//; s/^.*Fifty/Fifty/' | cut -c1-170; }
for w in ${WHO:-trial old chrome safari}; do case $w in safari) W1='process "Safari"';; chrome) W1='process "Google Chrome"';; *) [ -f /tmp/$w.zip ] || continue; W1=$US; rm -rf /tmp/m; mkdir /tmp/m; ditto -xk /tmp/$w.zip /tmp/m; warm;; esac; echo "=== $w, macOS $(sw_vers -productVersion)"
  for load in ${LOADS:-0/1 50/100 400/2000}; do for f in ${FILMS:-720.mp4 1080.mp4 720.webm 1080.webm 720.av1 1080.av1}; do q="$f=$([[ $f == *.mp4 ]] && echo tone.m4a || echo tone.weba)=$([ $load = 0/1 ] || echo $load)"
    case $w in safari) open -a Safari "$U/fifty.html?$q"; sleep 5;; chrome) rm -rf /tmp/c-fi; ("$C" --user-data-dir=/tmp/c-fi --no-first-run --no-default-browser-check --disable-search-engine-choice-screen "$U/fifty.html?$q" > /dev/null 2>&1 < /dev/null) & sleep 7;; *) rm -rf "$H"; open -a $A "$U/fifty.html?$q"; sleep 5;; esac
    events "set position of window 1 of $W1 to {0, 30}" > /dev/null; events "set size of window 1 of $W1 to {1000, 700}" > /dev/null; events "set frontmost of $W1 to true" > /dev/null; sleep 0.8
    hands click 500 400; sleep 4.3; /tmp/gaps10 BlackHole 9 600 > /tmp/heard.txt 2>&1 & ear=$!; c=$(python3 /tmp/work.py 8); wait $ear; sleep 1.6; t=$(title); s=$(KEEP=0 TIMES=3 /tmp/film9 60 120 300 200 1000 x mark wait 1 | grep -oE '[0-9]+ pictures')
    echo "    $([ $load = 0/1 ] && echo idle || echo $load) $f: $t | on the screen ${s:-?} in 1 s | SOUND $(cat /tmp/heard.txt) | $c"; [ $load = 0/1 ] && shot "$w-$f"
    case $w in safari) pkill -x Safari; sleep 1;; chrome) pkill -f 'Google Chrome'; sleep 1.5;; *) hands key 12 cmd wait 1200; pkill -x hemo; sleep 0.8;; esac; done; done; done
/tmp/use-sound Apple > /dev/null; rm -rf site/films /tmp/m "$H" /tmp/c-fi; true
