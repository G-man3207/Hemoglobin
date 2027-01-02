#!/bin/bash
. .github/mac-tools.sh; set +u; P=$PWD/.github/probe; H="$HOME/Library/Application Support/hemo"; A=/tmp/m/Hemoglobin.app; U=http://127.0.0.1:8765; C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'
. $P/warm10.sh
export HZ=${HZ:-600}
which ffmpeg > /dev/null || HOMEBREW_NO_AUTO_UPDATE=1 brew install -q ffmpeg > /dev/null 2>&1; [ -d /Library/Audio/Plug-Ins/HAL/BlackHole2ch.driver ] || { HOMEBREW_NO_AUTO_UPDATE=1 brew install --quiet blackhole-2ch > /dev/null 2>&1; sudo killall coreaudiod; sleep 4; }
for c in gaps10 rate10 use-sound; do clang -O2 -framework CoreAudio -framework CoreFoundation -o /tmp/$c $P/$c.c 2>&1 | grep -A3 error; done; echo "  the sound goes to: $(/tmp/use-sound BlackHole | tail -1)"; mkdir -p site/films; cp $P/large10.html site/
python3 - <<'PY'
import math, os, struct, wave
for rate, turns in ((48000, int(os.environ['HZ'])), (44100, int(os.environ['HZ']))):
    n = rate // 100; one = b''.join(struct.pack('<h', int(12000 * math.sin(2 * math.pi * turns * i / rate))) for i in range(n))
    with wave.open(f'site/even{rate}.wav', 'wb') as w: w.setparams((1, 2, rate, 0, 'NONE', '')); w.writeframes(one * (100 * 300))
PY
ffmpeg -v error -f lavfi -i testsrc2=size=640x480:rate=30 -t 90 -pix_fmt yuv420p -y -c:v libx264 -profile:v main -level 3.0 -preset veryfast -b:v 1M -g 150 -movflags frag_keyframe+empty_moov+default_base_moof site/films/small.mp4; ffmpeg -v error -f lavfi -i sine=frequency=600:sample_rate=48000 -af volume=10dB -ac 2 -t 90 -y -c:a libopus -b:a 128k -f webm site/films/tone.weba
for r in 48000 44100; do echo "<!doctype html><title>Even</title><audio id=a src=even$r.wav></audio><button style='position: fixed; inset: 0; width: 100%; height: 100%' onclick='a.play()'>Play</button>" > site/even$r.html; done
for w in ${WHO:-trial old chrome safari}; do case $w in safari) W1='process "Safari"';; chrome) W1='process "Google Chrome"';; *) [ -f /tmp/$w.zip ] || continue; W1=$US; rm -rf /tmp/m; mkdir /tmp/m; ditto -xk /tmp/$w.zip /tmp/m; warm;; esac; echo "=== $w, macOS $(sw_vers -productVersion)"
  for page in ${PAGES:-even48000.html even44100.html large10.html?plain}; do /tmp/rate10 BlackHole 48000 > /dev/null
    case $w in safari) open -a Safari "$U/$page"; sleep 5;; chrome) rm -rf /tmp/c-ra; ("$C" --user-data-dir=/tmp/c-ra --no-first-run --no-default-browser-check --disable-search-engine-choice-screen "$U/$page" > /dev/null 2>&1 < /dev/null) & sleep 7;; *) rm -rf "$H"; open -a $A "$U/$page"; sleep 5;; esac
    events "set position of window 1 of $W1 to {0, 30}" > /dev/null; events "set size of window 1 of $W1 to {1000, 700}" > /dev/null; events "set frontmost of $W1 to true" > /dev/null; sleep 0.8; hands click 500 400 wait 3000
    for r in ${RATES:-48000 44100 96000 192000 48000}; do d=$(/tmp/rate10 BlackHole $r); sleep 2.5; echo "    $page, the device at $d: $(/tmp/gaps10 BlackHole 6 $HZ 2>&1)"; done
    case $w in safari) pkill -x Safari; sleep 1;; chrome) pkill -f 'Google Chrome'; sleep 1.5;; *) hands key 12 cmd wait 1200; pkill -x hemo; sleep 0.8;; esac; done; done
/tmp/rate10 BlackHole 48000 > /dev/null; /tmp/use-sound Apple > /dev/null; rm -rf site/films site/even*.wav /tmp/m "$H" /tmp/c-ra; true
