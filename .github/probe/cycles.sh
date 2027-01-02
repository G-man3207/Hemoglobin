#!/bin/bash
. .github/mac-tools.sh; set +u; swiftc -o /tmp/wins .github/probe/wins.swift 2>&1 | grep error; C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'; # A page says in its title which key it got, which should be none here.
for n in Third Fourth; do echo "<!doctype html><title>$n</title><h1>$n</h1><script>onkeydown = e => { if (e.key != 'Meta') document.title = '$n got ' + e.key + ' ' + e.code }</script>" > site/$n.html; done
cat > /tmp/keys.m <<'E'
#import <Carbon/Carbon.h>
#import <Foundation/Foundation.h>
int main(void) { @autoreleasepool { CFArrayRef all = NULL; CopySymbolicHotKeys(&all); NSMutableArray *out = [NSMutableArray new]; for (NSDictionary *d in (__bridge NSArray *)all) if ([d[(id)kHISymbolicHotKeyModifiers] intValue] & cmdKey) [out addObject:[NSString stringWithFormat:@"%@/%@%@", d[(id)kHISymbolicHotKeyCode], d[(id)kHISymbolicHotKeyModifiers], [d[(id)kHISymbolicHotKeyEnabled] boolValue] ? @"" : @" off"]]; printf("    macOS has, key/modifiers: %s\n", [[out componentsJoinedByString:@", "] UTF8String]); } }
E
cc -fobjc-arc -framework Carbon -framework Foundation -o /tmp/keys /tmp/keys.m 2>&1 | grep -A3 error
cat > /tmp/pick.m <<'E'
#import <Carbon/Carbon.h>
#import <Foundation/Foundation.h>
int main(int c, char **v) { @autoreleasepool { NSArray *all = CFBridgingRelease(TISCreateInputSourceList((__bridge CFDictionaryRef)@{(__bridge id)kTISPropertyInputSourceID: @(v[1])}, true)); if (!all.count) { printf("no keyboard %s\n", v[1]); return 1; } TISInputSourceRef s = (__bridge TISInputSourceRef)all[0]; TISEnableInputSource(s); return TISSelectInputSource(s); } }
E
cc -fobjc-arc -framework Carbon -framework Foundation -o /tmp/pick /tmp/pick.m 2>&1 | grep -A3 error
keyboard() { case $1 in *inputmethod*) hands writes $1 > /dev/null;; *) /tmp/pick $1;; esac; }
cat > /tmp/gives.m <<'E'
#import <Cocoa/Cocoa.h>
int main(int c, char **v) { @autoreleasepool { CGEventRef e = CGEventCreateKeyboardEvent(NULL, atoi(v[1]), true); CGEventSetFlags(e, kCGEventFlagMaskCommand); printf("kind %lld:", CGEventGetIntegerValueField(e, kCGKeyboardEventKeyboardType)); int kinds[] = {40, 41, 42, 91, 92, 106, 107}; for (int i = 0; i < 7; i++) { CGEventSetIntegerValueField(e, kCGKeyboardEventKeyboardType, kinds[i]); NSString *s = [NSEvent eventWithCGEvent:e].charactersIgnoringModifiers; printf(" %d '%s'", kinds[i], s.UTF8String); } printf("\n"); } }
E
cc -fobjc-arc -framework Cocoa -o /tmp/gives /tmp/gives.m 2>&1 | grep -A3 error
setting() { defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys -dict-add 27 "<dict><key>enabled</key><true/><key>value</key><dict><key>parameters</key><array><integer>$1</integer><integer>50</integer><integer>1048576</integer></array><key>type</key><string>standard</string></dict></dict>"; /System/Library/PrivateFrameworks/SystemAdministration.framework/Resources/activateSettings -u; sleep 2; }
[ -f /tmp/trial.zip ] || [ ! -f hemo ] || { make_app; ditto -ck --keepParent out/Hemoglobin.app /tmp/trial.zip; rm -rf out/Hemoglobin.app; }; [ "$OLD" = none ] || curl -fsSL -o /tmp/old.zip https://github.com/G-man3207/Hemoglobin/releases/download/v${OLD:-0.6.6}/Hemoglobin-macos-arm64.zip
echo "  macOS' own: $(defaults read com.apple.symbolichotkeys AppleSymbolicHotKeys 2>&1 | tr -d '\n ' | grep -o '[{;]27={.*' | cut -c1-110)"
for which in ${WHO:-old trial chrome textedit}; do
  case $which in chrome) who='Google Chrome'; ("$C" --user-data-dir=/tmp/c-cycles --no-first-run --no-default-browser-check --disable-search-engine-choice-screen "http://127.0.0.1:8765/Fourth.html" > /dev/null 2>&1 < /dev/null) & sleep 10;; textedit) who=TextEdit; open -a TextEdit; sleep 4; events 'key code 45 using command down' > /dev/null; sleep 1;;
    *) [ -f /tmp/$which.zip ] || continue; who=hemo; rm -rf "$HOME/Library/Application Support/hemo" ~/Library/Caches/hemo /tmp/m; mkdir /tmp/m; ditto -xk /tmp/$which.zip /tmp/m; open /tmp/m/Hemoglobin.app; sleep 5; hands key 37 cmd wait 300 type "http://127.0.0.1:8765/Fourth.html" key 36 wait 1500;; esac
  events "set frontmost of process \"$who\" to true" > /dev/null; hands key 45 cmd wait 2500; [ $which = textedit ] || hands key 37 cmd wait 400 type "http://127.0.0.1:8765/Third.html" key 36 wait 1500
  echo "  $which: $(events "get name of every window of process \"$who\""), writes in $(defaults read com.apple.HIToolbox AppleSelectedInputSources | tr -d '\n ' | cut -c1-200)"
  for source in ${SOURCES:-com.apple.keylayout.ABC com.apple.keylayout.ABC-India com.apple.keylayout.Swedish-Pro com.apple.keylayout.German com.apple.keylayout.French com.apple.inputmethod.Kotoeri.RomajiTyping}; do keyboard $source; sleep 1; case $source in *ABC*|*Romaji*) at=96;; *) at=${AT_KEY:-60};; esac; [ -z "$OWN" ] || setting $at; line=; for i in 1 2 3 4; do hands key 50 cmd wait 700; line="$line | $(events "get name of window 1 of process \"$who\"" | sed 's/ — Hemoglobin//; s/ - Google Chrome//')"; done; echo "    ${source##*.}: $line"; [ $which = ${FIRST:-textedit} ] && { echo "      the key gives, $(/tmp/gives 50)"; echo "      the one left of 1 in Europe, $(/tmp/gives 10)"; [ -n "$OWN" ] || /tmp/keys; }; done
  keyboard com.apple.keylayout.ABC; sleep 1; [ -z "$OWN" ] || setting 96; [ $which = textedit ] || { hands key 3 cmd shift wait 700; echo "    Command+Shift+F: $(events "get name of window 1 of process \"$who\"")"; }
  hands key 44 cmd shift wait 1200; /tmp/wins | grep -i 'menu\|Help\| 101 ' | head -3 | sed 's/^/    Command+Shift+question mark: /'; shot "$which-help"; hands key 53 wait 500 key 53 wait 500
  case $which in chrome) pkill -f 'Google Chrome';; textedit) pkill TextEdit;; *) hands key 12 cmd wait 1500; pkill -x hemo;; esac; sleep 2
done; rm -rf /tmp/m "$HOME/Library/Application Support/hemo" ~/Library/Caches/hemo; true
