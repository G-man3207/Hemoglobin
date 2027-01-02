#!/bin/bash
. .github/mac-tools.sh; set +u
P=$PWD/.github/probe; clang -O2 -fobjc-arc -dynamiclib -Wno-deprecated-declarations -framework Foundation -framework GameController -o /tmp/padstand.dylib $P/padstand.m 2>&1 | grep -A3 error
cat > site/pads.html <<'H'
<!doctype html><title>Pads</title><p id=p></p><script>
let down = [], last = [], sticks = '', who = 'nobody', came = 0, went = 0, slow = ''
addEventListener('gamepadconnected', e => { came++; who = e.gamepad.id + ' ' + e.gamepad.mapping + ' ' + e.gamepad.buttons.length + '/' + e.gamepad.axes.length }); addEventListener('gamepaddisconnected', () => went++)
const look = () => { const g = navigator.getGamepads()[0]; if (g) { g.buttons.forEach((b, i) => { if (b.pressed && !last[i]) { down.push(i + (b.value < 1 ? '@' + b.value.toFixed(2) : '')); down = down.slice(-17) } last[i] = b.pressed }); if (g.axes.some(a => Math.abs(a) > .5)) sticks = g.axes.map(a => a.toFixed(1)).join(' ') } document.title = `Pads ${who} | came ${came} went ${went} | ${down.join(' ')} | ${sticks}` }
if (location.search === '?look') setInterval(look, 16); else document.title = 'Pads, not looking'
</script>
H
rm -rf "$HOME/Library/Application Support/hemo"; make_app; A=$PWD/out/Hemoglobin.app; codesign --force --sign - $A 2>/dev/null
now() { sleep ${2:-1}; echo "  $1: $(events "get name of (first window of $US whose name contains \"Pads\")" | sed 's/ — Hemoglobin//')"; }
said() { log show --last 3m --style compact --predicate 'eventMessage CONTAINS "stand-in"' 2>/dev/null | grep 'hemo' | sed 's/.*stand-in/stand-in/'; }
go() { hands key 37 cmd wait 300 type "$1" key 36 wait ${2:-1500}; }
open --env DYLD_INSERT_LIBRARIES=/tmp/padstand.dylib --stderr $PWD/out/said-pads.txt $A; sleep 5; go http://127.0.0.1:8765/pads.html 3000; now 'a page that does not look'; echo "  asked so far: $(said | grep -c asks)"
go 'http://127.0.0.1:8765/pads.html?look' 500; hands key 15 cmd wait 1200; now 'it looks'; now 'three seconds later' 3; now 'after all' 5; now 'once more' 4; shot pads
hands key 17 cmd wait 1500; echo "  with another tab, of its window: $(events "get name of window 1 of $US")"; hands key 13 cmd wait 2500; now 'back'; hands key 12 cmd wait 2500; echo "so many are left: $(pgrep hemo | wc -l)"; said | tail -8; rm -rf out/Hemoglobin.app; true
