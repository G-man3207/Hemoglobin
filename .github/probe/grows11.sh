#!/bin/bash
. .github/mac-tools.sh; set +u; P=.github/probe; H="$HOME/Library/Application Support/hemo"; A=/tmp/m/Hemoglobin.app; U=http://127.0.0.1:8765; cp $P/film.mp4 site/; head -c 2000000 /dev/urandom > site/soak.bin; n=${TIMES:-60}
echo '<!doctype html><title>Film</title><video src=film.mp4 autoplay loop muted controls width=640></video>' > site/film11.html; echo '<!doctype html><title>Plain</title><h1>Plain</h1>' > site/plain11.html
echo '<!doctype html><title>Tone</title><button style="position: fixed; inset: 0; width: 100%">Go</button><script>onclick = () => { const c = new AudioContext(), o = c.createOscillator(); o.connect(c.destination); o.start(); o.stop(c.currentTime + 1) }</script>' > site/tone11.html
for i in 1 2 3 4 5; do echo "<!doctype html><title>Link $i</title><h1>Link $i</h1><p>$(head -c 9000 /dev/urandom | base64 | head -c 9000)" > site/link11-$i.html; done
rm -rf "$H" /tmp/m; mkdir -p /tmp/m "$H/default"; echo off > "$H/default/newer"; ditto -xk /tmp/${WHO:-trial}.zip /tmp/m; echo "=== ${WHO:-trial}, $($A/Contents/MacOS/hemo --version), macOS $(sw_vers -productVersion)"
[ -n "$NOCACHE" ] && launchctl setenv BLOOD_RT_NOCACHE 1
open -a $A $U/plain11.html; sleep 6; W="window 1 of $US"; events "set position of $W to {25, 40}" > /dev/null; events "set size of $W to {900, 640}" > /dev/null
held() { sudo footprint -f bytes -p $1 2> /dev/null | awk '/phys_footprint:/ { print int($2 / 1024) }'; }
[ -n "$NOCACHE" ] && echo "  without the allocator's caches: $(sudo ps eww -p $(pgrep -f 'running/[0-9]*/hemo' | head -1) | grep -o 'BLOOD_RT_NOCACHE=[0-9]')"
kinds() { sudo footprint -p $1 2> /dev/null | grep -E 'MALLOC|untagged|stack' | sed 's/  */ /g; s/ [0-9.]* [KMG]*B [0-9.]* [KMG]*B [0-9]* / /' | tr '\n' ';' | cut -c1-200; }
both() { echo "$(held $(pgrep -f 'running/[0-9]*/hemo' | head -1)) $(held $(pgrep -f -- 'hemo --cocoa' | head -1))"; }
go() { hands key 37 cmd wait 300 type "$1" key 36 wait ${2:-900}; }
once() { case $1 in
  links) for i in 1 2 3 4 5; do open -a $A $U/link11-$i.html; sleep 0.5; done; for i in 1 2 3 4 5; do hands key 13 cmd wait 250; done;;
  films) hands key 45 cmd wait 900; go $U/film11.html 2500; hands key 13 cmd shift wait 700;;
  tones) hands key 17 cmd wait 350; go $U/tone11.html; hands click 400 400 wait 1300 key 13 cmd wait 350;;
  private) hands key 45 cmd shift wait 1300; go $U/plain11.html 900; hands key 13 cmd shift wait 800;;
  sizes) for s in '800, 560' '1000, 700' '900, 640'; do events "set size of $W to {$s}" > /dev/null; done; hands $(for k in $(seq 15); do printf 'wheel 0 -4 wait 25 '; done) wait 200;;
  away) hands key 46 cmd wait 900; open -a $A; sleep 0.9; hands key 4 cmd wait 700; open -a $A; sleep 0.8;;
  menus) hands right 400 400 wait 400 key 53 wait 250;;
  find) hands key 3 cmd wait 300 type plain wait 300 key 53 wait 200;;
  settings) hands key 43 cmd wait 800 type dark wait 400 key 13 cmd wait 300;;
  download) hands key 17 cmd wait 350; go $U/soak.bin 1200; hands key 13 cmd wait 300; rm -f ~/Downloads/soak*;;
  tabs) hands key 17 cmd wait 400 key 13 cmd wait 300;;
  typed) go $U/plain11.html 600;; reload) hands key 15 cmd wait 600;; esac; }
for part in ${PARTS:-links films tones private sizes away menus find settings download tabs typed reload}; do for k in 1 2 3 4; do once $part; done; sleep 2; read -r b w <<< "$(both)"; a=$(date +%s); q=; for k in $(seq $n); do once $part; [ $((k % ((n + 3) / 4))) = 0 ] && { sleep 3; q="$q $(both | cut -d" " -f1)"; }; done; sleep 3; read -r b2 w2 <<< "$(both)"
  echo "  $part: browser $b -> $b2 KB ($(echo "($b2 - $b) / $n" | bc -l | cut -c1-5) a time; by quarters$q), windows $w -> $w2 KB ($(echo "($w2 - $w) / $n" | bc -l | cut -c1-5)), $(($(date +%s) - a)) s, $(events "count windows of $US") windows, $(pgrep -f -- 'hemo --page' | wc -l | tr -d ' ') pages"; echo "    of the browser:$(kinds $(pgrep -f 'running/[0-9]*/hemo' | head -1))"; done
shot "end"; hands key 12 cmd wait 2500; pkill -x hemo; rm -rf /tmp/m "$H"; true
