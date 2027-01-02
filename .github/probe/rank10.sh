#!/bin/bash
. .github/mac-tools.sh; set +u; P=$PWD/.github/probe; H="$HOME/Library/Application Support/hemo"; A=/tmp/m/Hemoglobin.app; U=http://127.0.0.1:8765; C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'; F=${FILM:-720.av1}
. $P/warm10.sh
which ffmpeg > /dev/null || HOMEBREW_NO_AUTO_UPDATE=1 brew install -q ffmpeg > /dev/null 2>&1; [ -d /Library/Audio/Plug-Ins/HAL/BlackHole2ch.driver ] || { HOMEBREW_NO_AUTO_UPDATE=1 brew install --quiet blackhole-2ch > /dev/null 2>&1; sudo killall coreaudiod; sleep 4; }
for c in gaps10 use-sound; do clang -O2 -framework CoreAudio -framework CoreFoundation -o /tmp/$c $P/$c.c 2>&1 | grep -A3 error; done; /tmp/use-sound BlackHole | tail -1; mkdir -p site/films; cp $P/fifty10.html site/fifty.html
ffmpeg -v error -f lavfi -i testsrc2=size=1280x720:rate=50 -t 90 -pix_fmt yuv420p -y -c:v libsvtav1 -preset 11 -b:v 4M -g 100 -movflags frag_keyframe+empty_moov+default_base_moof -f mp4 site/films/720.av1 2> /dev/null; ffmpeg -v error -f lavfi -i sine=frequency=600:sample_rate=48000 -af volume=10dB -ac 2 -t 90 -y -c:a libopus -b:a 128k -f webm site/films/tone.weba
cat > /tmp/late.py <<'PY'
import re, sys
def when(t): h, m, s = t.split(':'); return int(h) * 3600 + int(m) * 60 + float(s)
writes, late, seen = [], [], {}
for l in open(sys.argv[1], errors='replace'):
    m = re.match(r'(\d\d:\d\d:\d\d\.\d+)\s+(\w+)', l); b = re.search(r'B=0x([0-9a-f]+)', l)
    if not m or not b: continue
    seen[m[2]] = seen.get(m[2], 0) + 1; n = int(b[1], 16)
    if m[2] in ('write', 'write_nocancel') and n in (24, 32): writes.append(when(m[1]))
    elif m[2].startswith(('read', 'recv')) and n and (n % 24 == 0 or n % 32 == 0) and n <= 320 and writes:
        for w in writes: late.append((when(m[1]) - w) * 1000)
        writes = []
late.sort()
print(f'      {len(late)} words of the sound heard after {late[len(late) // 2]:.2f} ms in the middle, {late[len(late) * 99 // 100]:.1f} for the slowest hundredth, {late[-1]:.1f} at the most, over 20 ms {sum(x > 20 for x in late)}, 40 ms {sum(x > 40 for x in late)}' if late else f'      no words seen: {seen}')
PY
chromes() { case $1 in browser) pgrep -x 'Google Chrome' | head -1;; audio) pgrep -f 'audio.mojom' | head -1;; renderer) pgrep -f 'type=renderer' | xargs ps -o pid=,time= -p | sort -k2 | tail -1 | awk '{ print $1 }';; *) pgrep -f "type=$1" | head -1;; esac; }
about() { echo "      $1 ($2): $(ps -M -p $2 2> /dev/null | awk 'NR > 1 { p[$(NF > 8 ? 6 : 4) " " $(NF > 8 ? 5 : 3)]++ } END { for (k in p) printf "%d threads %s; ", p[k], k }')"; ps -o pid=,pri=,nice=,stat=,wq= -p $2 | sed 's/^/        ps: /'; sudo taskinfo $2 2> /dev/null | grep -iE 'polic|role|nap|qos|boost|suppress|background|importance|assertion|latency|throughput|app_type|apptype|tier' | tr -s ' \t' ' ' | cut -c1-200 | head -${MANY:-16} | sed 's/^/        /'; }
for w in ${WHO:-old trial chrome}; do case $w in chrome) W1='process "Google Chrome"'; rm -rf /tmp/c-rk; ("$C" --user-data-dir=/tmp/c-rk --no-first-run --no-default-browser-check --disable-search-engine-choice-screen "$U/fifty.html?$F=tone.weba=" > /dev/null 2>&1 < /dev/null) & sleep 8;;
    *) [ -f /tmp/$w.zip ] || continue; W1=$US; rm -rf /tmp/m "$H"; mkdir /tmp/m; ditto -xk /tmp/$w.zip /tmp/m; warm; open -a $A "$U/fifty.html?$F=tone.weba="; sleep 6;; esac; echo "=== $w, macOS $(sw_vers -productVersion)"
  events "set position of window 1 of $W1 to {0, 30}" > /dev/null; events "set size of window 1 of $W1 to {1000, 700}" > /dev/null; events "set frontmost of $W1 to true" > /dev/null; sleep 1; hands click 500 400; sleep 4
  if [ $w = chrome ]; then echo '    in front'; for kind in browser renderer gpu-process audio; do p=$(chromes $kind); [ -n "$p" ] && about $kind $p; done; pkill -f 'Google Chrome'; sleep 1; continue; fi
  B=$(ps -axo pid=,command= | grep '[h]emo' | grep -v -- ' --\|grep\|bash\|python' | awk '{ print $1 }' | head -1)
  for front in hemo Finder; do [ $front = Finder ] && { events 'set frontmost of process "Finder" to true' > /dev/null; sleep 2; }; echo "    $front is in front"
    sudo fs_usage -w -f filesys -f network -t 10 $B > /tmp/fs-$w-$front.txt 2> /tmp/fs.err & u=$!; /tmp/gaps10 BlackHole 9 600 | sed 's/^/      SOUND /'; wait $u; python3 -I /tmp/late.py /tmp/fs-$w-$front.txt; head -c 300 /tmp/fs.err; [ $front = hemo ] && { echo '      a few lines of fs_usage:'; grep -E 'B=0x18 |B=0x20 |B=0xf08' /tmp/fs-$w-$front.txt | head -4 | cut -c1-150 | sed 's/^/        /'; }
    about browser $B; for kind in cocoa page films; do for p in $(pgrep -f -- "--$kind" | head -3); do about "$kind" $p; done; done; done
  sudo sample $B 5 1 -file /tmp/sample-$w.txt > /dev/null 2>&1; echo '      the browser, 5 s, one look each ms (sample):'; sed -n '/Call graph/,/Total number/p' /tmp/sample-$w.txt | grep -vE '^ *$' | cut -c1-150 | head -40 | sed 's/^/        /'; cp /tmp/sample-$w.txt /tmp/fs-$w-*.txt out/ 2> /dev/null
  events "set frontmost of $US to true" > /dev/null; sleep 0.5; hands key 12 cmd wait 1500; pkill -x hemo; sleep 1; done
/tmp/use-sound Apple > /dev/null; rm -rf site/films /tmp/m "$H" /tmp/c-rk; true
