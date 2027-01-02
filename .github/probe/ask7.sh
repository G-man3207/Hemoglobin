#!/bin/bash
. .github/mac-tools.sh; set +u; P=.github/probe; C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'; H="$HOME/Library/Application Support/hemo"; U=http://127.0.0.1:8765
python3 - <<'PY'
fill = lambda what, n: ''.join(f'<p>{what} number {i}, of which there are many.</p>' for i in range(n))
open('site/arrive.html', 'w').write('<!doctype html><html lang=en><title>Tea shop</title><style>body { font: 20px/30px system-ui; margin: 30px }</style><h1>Tea shop</h1><p><a href="#prices">To the prices</a></p><p><a href="#story">To the story</a></p><p><a href="#who">To the form</a></p>' + fill('First thing', 40) + '<h2 id=prices>Prices of tea</h2><p>Assam costs three.</p>' + fill('Second thing', 40) + '<p id=story>The story begins in a harbour.</p><p>Then came the rain.</p>' + fill('Third thing', 40) + '<p><label>Your name <input id=who></label></p><p>The end.</p>' + fill('Last thing', 20))
PY
echo '<!doctype html><title>Before</title><p><a href="arrive.html#prices">Prices in the shop</a><p><a href="arrive.html">The shop</a>' > site/before.html
cat > /tmp/asks.d <<'D'
#pragma D option quiet
#pragma D option bufsize=16m
#pragma D option strsize=80
pid$target:HIServices:AXUIElementCopyAttributeValue:entry, pid$target:HIServices:AXUIElementCopyParameterizedAttributeValue:entry, pid$target:HIServices:AXUIElementPerformAction:entry, pid$target:HIServices:AXUIElementSetAttributeValue:entry, pid$target:HIServices:AXUIElementIsAttributeSettable:entry
{ self->n = arg1; self->x = arg0; self->t = timestamp; }
pid$target:HIServices:AXUIElementCopyAttributeValue:return, pid$target:HIServices:AXUIElementCopyParameterizedAttributeValue:return, pid$target:HIServices:AXUIElementPerformAction:return, pid$target:HIServices:AXUIElementSetAttributeValue:return, pid$target:HIServices:AXUIElementIsAttributeSettable:return
/self->n/ { this->p = (self->n >> 60) ? 0 : *(uint64_t *)copyin(self->n + 16, 8); printf("%d %s %x %s = %d\n", walltimestamp / 1000000, substr(probefunc, 9), self->x, this->p ? copyinstr(this->p) : "(another text)", (int)arg1); self->n = 0; }
pid$target:HIServices:AXUIElementCopyMultipleAttributeValues:entry { printf("%d CopyMultiple %x\n", walltimestamp / 1000000, arg0); }
D
limit() { perl -e 'alarm shift; exec @ARGV' "$@"; }; vo() { limit 10 osascript -e "tell application \"VoiceOver\" to $1" 2>&1; }; last() { vo 'get content of last phrase' | cut -c1-170; }
defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys -dict-add 164 '{ enabled = 0; }'; defaults write com.apple.HIToolbox AppleDictationAutoEnable -int 0; defaults write com.apple.VoiceOver4/default SCREnableAppleScript -bool YES
for d in com.apple.VoiceOverTraining com.apple.VoiceOver4/default; do defaults write $d doNotShowSplashScreen -bool true; done
sudo -n bash -c 'mkdir -p /private/var/db/Accessibility; printf a > /private/var/db/Accessibility/.VoiceOverAppleScriptEnabled'
said() { local code=${1%% *} held=; for m in ${1#"$code"}; do case $m in ctrl) held+=', control down';; alt) held+=', option down';; cmd) held+=', command down';; shift) held+=', shift down';; esac; done
  for ((i = 0; i < ${2:-1}; i++)); do events "key code $code using {${held:2}}" > /dev/null; sleep 1.3; echo "        $(last)"; done; }
under() { vo 'tell vo cursor to get text under cursor' | cut -c1-120; }
into() { hands click 700 150 wait 900; said '125 ctrl alt shift' > /dev/null; said '115 ctrl alt' > /dev/null; }
asks() { sudo -n dtrace -p "$(pgrep -x VoiceOver)" -s /tmp/asks.d -o "out/$1.asks" > "/tmp/$1.err" 2>&1 & sleep 4; local at=$(python3 -c 'import time; print(int(time.time() * 1000))'); events 'key code 49 using {control down, option down}' > /dev/null; sleep "$2"; sudo -n pkill -TERM dtrace; sleep 1.5
  echo "        $(head -c 300 "/tmp/$1.err" | tr '\n' ' ')$(last) | under its cursor: $(under)"
  python3 - "out/$1.asks" "$at" <<'PY'
import sys, re
at, out, last, names = int(sys.argv[2]), [], None, {}
for line in open(sys.argv[1], errors='replace'):
    m = re.match(r'(\d+) (\w+) (\w+) ?(.*)', line)
    if not m or int(m[1]) < at: continue
    x = names.setdefault(m[3], f'e{len(names) + 1}')
    text = f'{m[2].replace("Copy", "").replace("AttributeValue", "")} {m[4]}'.strip().replace(' = 0', '')
    if last and last[0] == x: last[2].append(text)
    else: last = (x, int(m[1]) - at, [text]); out.append(last)
print(f'        {len(names)} things, {sum(len(o[2]) for o in out)} questions')
for x, ms, all in out[:90]: print(f'          {ms} ms {x}: ' + ', '.join(all[:40]))
PY
}
for which in ${WHO:-chrome safari trial}; do
  case $which in chrome) W1='process "Google Chrome"'; ("$C" --user-data-dir=/tmp/c-ar --no-first-run --no-default-browser-check --disable-search-engine-choice-screen --force-renderer-accessibility "$U/arrive.html" > /dev/null 2>&1 < /dev/null) & sleep 9;;
    safari) W1='process "Safari"'; open -a Safari "$U/arrive.html"; sleep 9;;
    *) [ -f /tmp/$which.zip ] || continue; W1=$US; rm -rf "$H" /tmp/m; mkdir /tmp/m; ditto -xk /tmp/$which.zip /tmp/m; open -a /tmp/m/Hemoglobin.app $U/arrive.html; sleep 7;; esac
  echo "=== $which"; events "set position of window 1 of $W1 to {5, 30}" > /dev/null; events "set size of window 1 of $W1 to {1000, 700}" > /dev/null
  pgrep -x VoiceOver > /dev/null || { /System/Library/CoreServices/VoiceOver.app/Contents/MacOS/VoiceOverStarter > /dev/null 2>&1 & (for i in $(seq 160); do events 'tell process "UserNotificationCenter" to click button "Allow" of window 1' > /dev/null; sleep 2.5; done) & yes=$!; sleep 14; }
  events "set frontmost of $W1 to true" > /dev/null; sleep 1.5; shot "$which"
  hands key 37 cmd wait 300 type "$U/arrive.html?1" key 36 wait 3500; into; echo "    link 1:"; said '37 ctrl alt cmd'; asks $which-1 4
  hands key 37 cmd wait 300 type "$U/before.html" key 36 wait 3000; into; echo '    from another page:'; said '37 ctrl alt cmd' 2; asks $which-2 5; shot "$which-end"
  case $which in chrome) pkill -f 'Google Chrome'; sleep 1; rm -rf /tmp/c-ar;; safari) pkill -x Safari;; *) hands key 12 cmd wait 2000; pkill -x hemo;; esac; sleep 2; done
kill $yes; vo quit; sleep 2; pkill -x VoiceOver; rm -rf /tmp/m "$H"; true
