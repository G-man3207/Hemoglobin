#!/bin/bash
. .github/probe/lab6.sh
tcc() { log show --last "$1" --style compact --predicate 'process == "tccd" OR process == "syspolicyd" OR sender == "Sandbox"' 2>/dev/null | grep -i 'AppBundles\|app management\|modify\|RemovableVolumes' | cut -c1-260 | sort -u | head -${2:-6}; }
size() { df -m "$1" | tail -1 | awk '{ print $4 }'; }

for c in ${CASES:-apps held second links readme killed full older stick}; do case $c in
apps) echo '--- In /Applications'; begin /Applications; update apps && came apps; echo '    a link from another program, before the restart:'; open -b io.hemoglobin.hemo $U/second.html; sleep 3; title '      in front'; echo "      browsers: $(ps -axo command | grep 'MacOS/hemo' | grep -vc 'grep')"; hands key 13 cmd wait 600; events "click menu item \"About Hemoglobin\" of menu 1 of menu bar item \"Hemoglobin\" of menu bar 1 of $US" > /dev/null; sleep 1.5; again apps; open -b io.hemoglobin.hemo $U/second.html; sleep 3; title '      a link after it'; echo '    what macOS wrote down:'; tcc 2m; hands key 12 cmd wait 2500; rm -rf "$A" ;;
held) echo '--- While others hold files open'; begin ~/Applications
  tail -f "$A/Contents/Info.plist" > /dev/null 2>&1 & a=$!; tail -f "$A/Contents/MacOS/hemo" > /dev/null 2>&1 & b=$!
  python3 -c '
import os, sys, time
held, end = {}, time.time() + 60
while time.time() < end:
    for d, _, names in os.walk(sys.argv[1]):
        for n in names:
            p = os.path.join(d, n)
            if p not in held:
                try: held[p] = open(p, "rb"); held[p].read(1)
                except OSError: pass
    open("/tmp/held", "w").write(str(len(held)))
    time.sleep(0.01)' "$A.new" & h=$!
  update held && came held; echo "    files of the new one that were held open: $(cat /tmp/held)"; again held; kill $a $b $h; hands key 12 cmd wait 2500; rm -rf "$A" ;;
second) echo '--- One of two browsers of the same app updates it, and the other goes on'; begin ~/Applications; first=$(pgrep -f -- '^hemo --cocoa' | head -1); rm -rf /tmp/other; mkdir /tmp/other; "$A/Contents/MacOS/hemo" --profile /tmp/other $U/second.html > /dev/null 2>&1 & sleep 5
  was=$US; US='(last process whose name is "hemo" and background only is false)'; events "set position of window 1 of $US to {45, 60}" > /dev/null; events "set size of window 1 of $US to {953, 633}" > /dev/null; sleep 1; title '    the second'; update second && came second; again second; US=$was; echo "    a screen reader, of the first: $(/tmp/axsays $first | tail -1 | sed 's/^ *//')"; events "set frontmost of $US to true" > /dev/null; sleep 1; title '    the first'; hands click $(at 300 200) wait 300 type ' and more' wait 700; title '    and goes on'; hands key 17 cmd wait 500 key 37 cmd wait 300 type $U/second.html key 36 wait 1500; title '    a new tab'; shot 'second-both'; pkill -x hemo; sleep 1; rm -rf "$A" /tmp/other ;;
links) echo '--- Links from other programs, before the update, between it and the restart, and after'; echo '<!doctype html><title>Link</title><script>document.title = `Link ${location.search}`</script>' > site/link.html; rm -rf /tmp/trial; begin ~/Applications
  link() { local w=$1 t0 i n; shift; t0=$(perl -MTime::HiRes=time -e 'print time'); "$@" "$U/link.html?$w" 2>&1 | head -2; for i in $(seq 100); do n=$(events "get name of window 1 of $US"); case $n in *"?$w "*) break;; esac; sleep 0.2; done; echo "    $w: $(perl -MTime::HiRes=time -e 'printf "%.1f s", time - $ARGV[0]' $t0), in front: $(echo "$n" | cut -c1-60), windows: $(events "count windows of $US"), browsers: $(ps -axo ppid,command | grep -c '^ *1 .*[/]hemo'), apps: $(lsappinfo list 2>/dev/null | grep -c '"Hemoglobin"')"; }
  for i in 1 2; do link "before-$i" open -b io.hemoglobin.hemo; done; update links && came links; for i in 1 2; do link "between-$i" open -b io.hemoglobin.hemo; done; link 'between-3' open -a "$A"; shot 'links-between'; ps -axo pid,ppid,etime,command | grep '[/]hemo\|^.* hemo ' | cut -c1-150; lsappinfo list 2>/dev/null | grep -A3 '"Hemoglobin"' | cut -c1-200
  about() { events "click menu item \"About Hemoglobin\" of menu 1 of menu bar item \"Hemoglobin\" of menu bar 1 of $US" > /dev/null; sleep 3; }; about; again links; for i in 1 2; do link "after-$i" open -b io.hemoglobin.hemo; done; shot 'links-after'; hands key 12 cmd wait 2500; rm -rf "$A" ;;
readme) echo '--- The line of the README once more, while it runs'; begin ~/Applications; sed 's#https://github.com/G-man3207/Hemoglobin/releases#http://127.0.0.1:41267/only-on-this-mac/releases#g' install.sh > $L/install.sh; sh $L/install.sh 2>&1 | grep -v '^ *$\|[#%]' | tail -2 | sed 's/^/    /'; sleep 1; asks; state readme; hands key 12 cmd wait 2500; echo "    left after Quit: $(pgrep hemo | wc -l | tr -d ' ')"; enter; echo "    kept: [$(ls $C/running/*/ 2>/dev/null | tr '\n' ' ')], runs: $(ps -axo command | grep '[h]emo --session\|[M]acOS/hemo' | wc -l | tr -d ' ')"; shot 'readme-again'; hands key 12 cmd wait 2500; rm -rf "$A" ~/.local/bin/hemo ;;
killed) echo '--- Killed while it unpacks'; begin ~/Applications; update killed; for i in $(seq 2000); do [ -d "$A.new/Hemoglobin.app" ] && break; sleep 0.005; done; pkill -9 -x hemo; pkill -9 ditto; echo "    killed after $(took)"; sleep 1.5; state killed; enter; m=$(/tmp/things tree 40 | grep 'Reopen the last' | sed -n 's/.* at \([0-9]*\),\([0-9]*\) \([0-9]*\)x\([0-9]*\)$/\1 \2 \3 \4/p' | head -1 | awk '{ print int($1 + $3 / 2), int($2 + $4 / 2) }'); echo "    Reopen is at [$m]"; [ -n "$m" ] && hands click $m wait 3000; title '    after that'; update killed && came killed-then; again killed; hands key 12 cmd wait 2500; rm -rf "$A" ;;
full) echo '--- With a full disk'; hdiutil create -quiet -size 220m -fs APFS -volname Small /tmp/small.dmg && hdiutil attach -quiet /tmp/small.dmg; begin /Volumes/Small
  for left in 8 30 45; do rm -f /Volumes/Small/fill*; sleep 1; n=$(($(size /Volumes/Small) - left)); dd if=/dev/zero of=/Volumes/Small/fill bs=1m count=$n 2> /dev/null; sync; sleep 1; echo "    $(size /Volumes/Small) MB are left"; update "full-$left" && { sleep 6; state "full-$left"; }; done
  rm -f /Volumes/Small/fill*; sleep 1; echo "    room again: $(size /Volumes/Small) MB"; update full && came full; again full; hands key 12 cmd wait 2500; hdiutil detach -quiet -force /Volumes/Small; rm -f /tmp/small.dmg ;;
older|stick) [ $c = older ] && { v=Older; f=HFS+J; } || { v=Stick; f=ExFAT; }; echo "--- On a disk of the kind $f"; hdiutil create -quiet -size 300m -fs $f -volname $v /tmp/$v.dmg && hdiutil attach -quiet /tmp/$v.dmg; ls /Volumes | tr '\n' ' '; echo; begin /Volumes/$v; update $c && came $c; again $c; hands key 12 cmd wait 2500; ls -a /Volumes/$v | tr '\n' ' '; echo; hdiutil detach -quiet -force /Volumes/$v; rm -f /tmp/$v.dmg ;;
esac; ls ~/Library/Logs/DiagnosticReports 2>/dev/null | grep -i hemo; done
security delete-generic-password -s 'Hemoglobin: the key for saved passwords' > /dev/null 2>&1; rm -rf "$H" $C $L; true
