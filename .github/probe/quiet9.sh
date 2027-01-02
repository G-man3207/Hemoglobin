#!/bin/bash
. .github/mac-tools.sh; set +u; P=.github/probe; H="$HOME/Library/Application Support/hemo"; U=http://127.0.0.1:8765
python3 - <<'PY'
kinds = ['<a href=y>Link {n}</a>', '<button>Button {n}</button>', '<label>Field {n} <input value=ab></label>', '<label><input type=checkbox> Box {n}</label>', '<details><summary>More {n}</summary>x</details>', '<label>Kind {n} <select><option>Red<option>Blue</select></label>']
for i in range(24):
    k = kinds[i % 6].replace('{n}', str(i)); more = ''.join(f'<p>Line {j} of page {i} has some words.</p>' for j in range(3 + i % 5 * 8))
    open(f'site/l{i}.html', 'w').write(f'<!doctype html><html lang=en><meta charset=utf-8><title>page {i}</title><style>body {{ font: 18px sans-serif; padding: 60px 30px }}</style><p>Words of page {i}.</p><p>{k}</p>{more}')
PY
cat > /tmp/focus.d <<'D'
#pragma D option quiet
BEGIN { printf("0 begins\n"); }
objc$target:SCRApplication*:-_keyboardFocusDidChange?speakUpdatedItem?:entry { self->in = 1; self->deep = 0; printf("%d >>> focus did change, speak %d\n", walltimestamp / 1000000, (int)arg3); }
objc$target:SCRApplication*:-_keyboardFocusDidChange?speakUpdatedItem?:return { self->in = 0; printf("%d <<<\n", walltimestamp / 1000000); }
objc$target:SCRApplication*::entry, objc$target:SCRWebArea*::entry, objc$target:SCRElement*::entry, objc$target:SCRFocusManager*::entry /self->in && self->deep < 9/ { printf("%d %d [%s %s]\n", walltimestamp / 1000000, self->deep, probemod, probefunc); }
objc$target:SCRApplication*::entry, objc$target:SCRWebArea*::entry, objc$target:SCRElement*::entry, objc$target:SCRFocusManager*::entry /self->in/ { self->deep++; }
objc$target:SCRApplication*::return, objc$target:SCRWebArea*::return, objc$target:SCRElement*::return, objc$target:SCRFocusManager*::return /self->in/ { self->deep--; }
objc$target:SCRApplication*::return, objc$target:SCRWebArea*::return, objc$target:SCRElement*::return, objc$target:SCRFocusManager*::return /self->in && self->deep < 9/ { printf("%d %d = %x\n", walltimestamp / 1000000, self->deep, arg1); }
pid$target::AXUIElementCopyAttributeValue:entry, pid$target::AXUIElementCopyMultipleAttributeValues:entry, pid$target::AXUIElementCopyParameterizedAttributeValue:entry /self->in/ { self->what = arg1; self->of = arg0; }
pid$target::AXUIElementCopyAttributeValue:return, pid$target::AXUIElementCopyMultipleAttributeValues:return, pid$target::AXUIElementCopyParameterizedAttributeValue:return /self->in/ { printf("%d ax %s of %x %x = %d\n", walltimestamp / 1000000, probefunc, self->of, self->what, (int)arg1); }
objc$target:SCR*UIElement*::entry /self->in/ { printf("%d ui [%s %s] %x %x\n", walltimestamp / 1000000, probemod, probefunc, arg0, arg2); }
objc$target:SCR*UIElement*::return /self->in/ { printf("%d ui = %x\n", walltimestamp / 1000000, arg1); }
objc$target:SCR*:*ocus*:entry /!self->in/ { printf("%d . [%s %s]\n", walltimestamp / 1000000, probemod, probefunc); }
D
for d in com.apple.VoiceOverTraining com.apple.VoiceOver4/default; do defaults write $d doNotShowSplashScreen -bool true; done; defaults write com.apple.VoiceOver4/default SCREnableAppleScript -bool YES; defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys -dict-add 164 '{ enabled = 0; }'; defaults write com.apple.HIToolbox AppleDictationAutoEnable -int 0
[ -n "$LONG" ] && { defaults write com.apple.VoiceOver4/default SCRCategories_SCRCategorySystemWide_SCRSpeechComponentSettings_SCRSpeakHints -bool false; defaults write com.apple.VoiceOver4/default SCRSpeakHintsEnabled -bool false; defaults write com.apple.VoiceOver4/default SCRVerbosityHintsEnabled -bool false; }
sudo -n bash -c 'mkdir -p /private/var/db/Accessibility; printf a > /private/var/db/Accessibility/.VoiceOverAppleScriptEnabled'
which=${WHO:-trial}; W1=$US; rm -rf "$H" /tmp/m; mkdir /tmp/m; ditto -xk /tmp/$which.zip /tmp/m; : > /tmp/hemo-asked; (/tmp/m/Hemoglobin.app/Contents/MacOS/hemo "$U/l0.html" > /dev/null 2>&1 < /dev/null) & sleep 7
events "set position of window 1 of $W1 to {5, 30}" > /dev/null; events "set size of window 1 of $W1 to {1000, 700}" > /dev/null
/System/Library/CoreServices/VoiceOver.app/Contents/MacOS/VoiceOverStarter > /dev/null 2>&1 & (for i in $(seq 900); do events 'tell process "UserNotificationCenter" to click button "Allow" of window 1' > /dev/null; sleep 2.5; done) & yes=$!; sleep 12; osascript -e 'tell application "VoiceOver" to get content of last phrase' > /dev/null 2>&1; sleep 4
events "set frontmost of $W1 to true" > /dev/null; sleep 1.5; csrutil status
sudo -n dtrace -l -n 'objc$target:*UIElement*::entry' -p "$(pgrep -x VoiceOver)" 2>&1 | awk 'NR > 1 { print $3 }' | sort | uniq -c | sort -rn | head -12
sudo -n dtrace -x bufsize=64m -x switchrate=10hz -x strsize=120 -p "$(pgrep -x VoiceOver)" -s /tmp/focus.d -o out/quiet.how > /tmp/quiet.err 2>&1 & for i in $(seq 120); do sleep 1; [ -s out/quiet.how ] && break; done; sleep 2; echo "  tracing after $i s: $(head -c 300 /tmp/quiet.err)"
now() { perl -MTime::HiRes=time -e 'printf "%d", time * 1000'; }; bad=0; all=0; : > out/rounds
for r in $(seq ${ROUNDS:-110}); do i=$((r * 5 % 24)); [ -n "$LONG" ] && a="$U/l$i.html" || a="127.0.0.1:8765/l$i.html"
  hands key 37 cmd wait 400 type "$a" key 36 wait $([ -n "$LONG" ] && echo 2300 || echo 1800) click 700 620 wait 400; at=$(now); t=$(osascript -l JavaScript $P/phrases.js 1.1 48 2>&1); all=$((all + 1)); s=heard; [[ $t == nothing\ new* ]] && { s=SILENT; bad=$((bad + 1)); }
  echo "$r $i $at $s $t" >> out/rounds; done
echo "=== $which: silent $bad of $all"; grep SILENT out/rounds | cut -c1-160; sudo -n pkill -TERM dtrace; sleep 3; sudo -n chmod a+r out/quiet.how; wc -c out/quiet.how; gzip out/quiet.how; cp /tmp/hemo-asked out/quiet.asked
hands key 12 cmd wait 1500; pkill -x hemo; kill $yes; osascript -e 'tell application "VoiceOver" to quit'; sleep 2; pkill -x VoiceOver; rm -rf /tmp/m "$H"; true
