#!/bin/bash
. .github/mac-tools.sh; set +u
pmset -g cap | tail -n +2 | tr '\n' ' '; echo; pmset -g | tail -n +3 | sed 's/^/    /'; pmset -g assertions | head -12
python3 - <<'PY' &
import time
was = (time.time(), time.monotonic())
for _ in range(240):
    time.sleep(0.5); now = (time.time(), time.monotonic()); gone = (now[0] - was[0]) - (now[1] - was[1])
    if abs(gone) > 0.5 or now[1] - was[1] > 2: print(f'    at {time.strftime("%X")}: the clock on the wall is {gone:.1f} s ahead of the one that stands still in sleep, and nobody ran for {now[1] - was[1]:.1f} s', flush=True)
    was = now
print('    the clocks were watched for 120 s', flush=True)
PY
date '+    %X: off to sleep'; sudo pmset relative wake 45; sudo pmset sleepnow; sleep 110; date '+    %X: here again'; pmset -g log | grep -i 'entering sleep\|wake from\|wake request\|DarkWake\|failed' | tail -8 | cut -c1-220; wait %2 2> /dev/null; true
