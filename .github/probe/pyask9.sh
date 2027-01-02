#!/bin/bash
. .github/mac-tools.sh; set +u; mkdir -p /tmp/py; echo '<title>From Python</title>' > /tmp/py/index.html; which python3; python3 --version
asked() { events 'tell process "UserNotificationCenter" to get value of every static text of window 1' | grep -v rror | cut -c1-160; }
try() { curl -s -m 2 -o /dev/null -w 'the page: %{http_code} after %{time_total} s' $1; }
for port in 8000 8001; do t=$(date +%s); (cd /tmp/py && exec python3 -m http.server $port) > /tmp/py.log 2>&1 & s=$!; for i in 1 2 3 4 5; do sleep 1; echo "  $port, $(($(date +%s) - t)) s: macOS asks [$(asked)], $(try http://localhost:$port/)"; done; shot "py-$port"
  [ -n "$(asked)" ] && { events 'tell process "UserNotificationCenter" to click (first button of window 1 whose name starts with "Don")' | cut -c1-90; for i in 1 2 3; do sleep 1; echo "  after Don't Allow, $i s: [$(asked)], $(try http://localhost:$port/)"; done; }; cat /tmp/py.log | head -3; kill $s; done; true
