#!/bin/bash
mkdir -p out; sw_vers; chmod +x hemo; ./hemo --version; : > out/said.txt; python3 .github/probe/px-serve.py out/said.txt > /dev/null 2>&1 & S=$!; sleep 2; G='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'; "$G" --version
for k in 1 1.25 2; do n=$(python3 -c "print(round($k * 100))")
  "$G" --headless=new --user-data-dir=/tmp/c-len-$k --no-first-run --force-device-scale-factor=$k --window-size=2600,1400 "http://127.0.0.1:8765/px-len-all.html?chrome-$n" > /dev/null 2>&1 & C=$!; sleep 25; kill $C; pkill -f c-len-$k
  ./hemo resize 2600x1400@$k > /dev/null; ./hemo open "http://127.0.0.1:8765/px-len-all.html?ours-$n" > /dev/null; sleep 12
done
grep '^###' out/said.txt; kill $S; true
