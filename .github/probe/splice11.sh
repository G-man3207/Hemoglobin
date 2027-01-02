#!/bin/bash
. .github/mac-tools.sh; set +u; P=$PWD/.github/probe; H="$HOME/Library/Application Support/hemo"; A=/tmp/m/Hemoglobin.app; U=http://127.0.0.1:8765; C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'
. $P/warm10.sh
[ -d /Library/Audio/Plug-Ins/HAL/BlackHole2ch.driver ] || { HOMEBREW_NO_AUTO_UPDATE=1 brew install --quiet blackhole-2ch > /dev/null 2>&1; sudo killall coreaudiod; sleep 4; }
for c in gaps10 use-sound; do clang -O2 -framework CoreAudio -framework CoreFoundation -o /tmp/$c $P/$c.c 2>&1 | grep -A3 error; done; echo "  the sound goes to: $(/tmp/use-sound BlackHole | tail -1)"
python3 $P/splice11.py make site/song.wav; cp site/song.wav out/song.wav
cat > site/song.html <<'PAGE'
<!doctype html><title>Song</title><button style="position: fixed; inset: 0; width: 100%; height: 100%">Play</button>
<script>let data; fetch('song.wav').then(r => r.arrayBuffer()).then(b => { data = b; document.title = 'Song is there' })
document.querySelector('button').onclick = async () => { const c = new AudioContext(), s = c.createBufferSource(); s.buffer = await c.decodeAudioData(data); s.connect(c.destination); s.start(); setInterval(() => document.title = `Song ${c.currentTime.toFixed(1)}`, 200) }</script>
PAGE
for w in ${WHO:-trial old chrome}; do case $w in chrome) W1='process "Google Chrome"'; rm -rf /tmp/c-so; ("$C" --user-data-dir=/tmp/c-so --no-first-run --no-default-browser-check --disable-search-engine-choice-screen $U/song.html > /dev/null 2>&1 < /dev/null) & sleep 8;;
    *) [ -f /tmp/$w.zip ] || continue; W1=$US; rm -rf /tmp/m "$H"; mkdir /tmp/m; ditto -xk /tmp/$w.zip /tmp/m; warm; rm -rf "$H"; open -a $A $U/song.html; sleep 6;; esac
  events "set position of window 1 of $W1 to {0, 30}" > /dev/null; events "set size of window 1 of $W1 to {1000, 700}" > /dev/null; events "set frontmost of $W1 to true" > /dev/null; sleep 11
  KEEP=$PWD/out/heard-$w.f32 /tmp/gaps10 BlackHole 47 600 > /tmp/heard.txt 2>&1 & ear=$!; sleep 1; hands click 500 400; wait $ear; echo "  $w: $(grep -o 'THE LISTENER.*' /tmp/heard.txt) $(events "get name of window 1 of $W1" | cut -c1-20), kept $(stat -f %z out/heard-$w.f32) bytes"
  case $w in chrome) pkill -f 'Google Chrome'; sleep 1.5;; *) hands key 12 cmd wait 1200; pkill -x hemo; sleep 0.8;; esac; done
/tmp/use-sound Apple > /dev/null; rm -rf /tmp/m "$H" /tmp/c-so site/song.wav; true
