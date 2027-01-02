#!/bin/bash
. .github/mac-tools.sh; set +u
P=.github/probe; swiftc -o /tmp/things .github/mac-things.swift 2>&1 | grep error; make_app; A=$PWD/out/Hemoglobin.app; rm -rf "$HOME/Library/Application Support/hemo"
go() { hands key 37 cmd wait 300 type "$1" key 36 wait ${2:-1500}; }
now() { sleep 0.3; echo "  $1: $(events "get name of window 1 of $US" | sed 's/ — Hemoglobin//' | cut -c1-200)"; }
cat > site/online.html <<'H'
<!doctype html><title>.</title><h1>Is there a network?</h1><script>
const heard = [], from = performance.now()
for (const e of ['online', 'offline']) addEventListener(e, () => heard.push(`${e} ${((performance.now() - from) / 1000).toFixed(1)}`))
navigator.connection?.addEventListener?.('change', () => heard.push('change'))
setInterval(() => document.title = `${navigator.onLine ? 'online' : 'OFFLINE'} at ${((performance.now() - from) / 1000).toFixed(1)} heard: ${heard.join(', ') || 'nothing'}`, 100)
</script>
H
D=$(route -n get default | awk '/interface/ {print $2}'); echo "  the network is at $D: $(ifconfig $D | awk '/inet / {print $2}')"; down() { (sleep 60; sudo ifconfig $D up) & guard=$!; sudo ifconfig $D down; echo "  $D is down"; }; up() { sudo ifconfig $D up; echo "  $D is up"; kill $guard 2>/dev/null; }
open -a $A http://127.0.0.1:8765/online.html; sleep 6; now 'at the start'; echo "  processor at rest: $(ps -o time= -p $(pgrep -x hemo | tr '\n' ',' | sed 's/,$//') | tr '\n' ' ')"
echo '--- Away for twelve seconds'; down; sleep 2; now 'two seconds later'; shot 'away'; go http://127.0.0.1:8765/second.html; now 'a page of this computer'; hands key 33 cmd wait 1200; now 'and back'
up; for i in $(seq 40); do route -n get default > /dev/null 2>&1 && break; sleep 0.5; done; echo "  the way out was there again after $i halves of a second"; sleep 2; now 'and then'; shot 'again'
echo '--- What somebody looks at'; down; sleep 1.5; go https://example.com/ 5000; now 'an address out there'; shot 'cannot'; up; for i in $(seq 60); do case $(events "get name of window 1 of $US") in *Example*) echo "  it came by itself after $i halves of a second"; break;; esac; sleep 0.5; done; now 'in the end'; shot 'came'
echo '--- One that never answers for a short while'; go http://127.0.0.1:8765/online.html; for i in 1 2 3; do sudo ifconfig $D down; sleep 0.2; sudo ifconfig $D up; sleep 0.2; done; sleep 6; now 'three short breaks'
sleep 10; echo "  processor at rest: $(ps -o time= -p $(pgrep -x hemo | tr '\n' ',' | sed 's/,$//') | tr '\n' ' ')"; hands key 12 cmd wait 2500; echo "so many are left: $(pgrep hemo | wc -l)"; ls ~/Library/Logs/DiagnosticReports 2>/dev/null | grep -i hemo; rm -rf out/Hemoglobin.app; true
