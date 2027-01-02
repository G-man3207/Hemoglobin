#!/bin/bash
mkdir -p out /tmp/beside; tar xzf .github/probe/beside.tgz -C /tmp/beside; H=$PWD/hemo; O=$PWD/out; chmod +x $H; cd /tmp/beside || exit 1; sw_vers -productVersion; sysctl -n machdep.cpu.brand_string hw.ncpu
: > result.txt; python3 threads-serve.py 8765 & S=$!; sleep 1
for page in 'all.html?name=mac' 'look.html?name=mac' '?scale=0.3&name=mac'; do before=$(wc -l < result.txt)
  perl -e 'alarm 60; exec @ARGV' $H --session beside --size 800x600 open "http://localhost:8765/$page" 2>&1 | head -3
  for i in $(seq 150); do [ $(wc -l < result.txt) -gt $before ] && break; sleep 1; done
  echo "=== $page after $i s"; if [ $(wc -l < result.txt) -gt $before ]; then tail -1 result.txt; else perl -e 'alarm 20; exec @ARGV' $H --session beside snapshot | tail -40; perl -e 'alarm 20; exec @ARGV' $H --session beside console | tail; fi
  ps -axo pid,rss,time,args | grep '[h]emo' | grep -v 'perl\|grep\|bash' | cut -c1-120
done
perl -e 'alarm 20; exec @ARGV' $H --session beside quit; kill $S; cp result.txt $O/; true
