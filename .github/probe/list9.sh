#!/bin/bash
. .github/mac-tools.sh; set +u
echo '--- files of its own that name a browser'; for d in /System/Library/PrivateFrameworks/ScreenReader*.framework /System/Library/CoreServices/VoiceOver.app /System/Library/PrivateFrameworks/Accessibility*.framework /System/Library/Accessibility /System/Library/PrivateFrameworks/VoiceOver*; do [ -e "$d" ] && grep -rl -a "org.mozilla.firefox\|com.google.Chrome\|com.apple.Safari" "$d" 2>/dev/null; done | sort -u | tee /tmp/found | head -40
ls /System/Library/PrivateFrameworks/ScreenReader.framework/Versions/A/Resources 2>/dev/null | tr '\n' ' ' | cut -c1-3000; echo
grep -i '\.plist$\|\.json$' /tmp/found | while read -r f; do echo "=== $f"; plutil -p "$f" 2>/dev/null | cut -c1-200 | head -400; done
echo '--- by the names of files'; find /System/Library/PrivateFrameworks/ScreenReader*.framework /System/Library/CoreServices/VoiceOver.app -name '*hrome*' -o -name '*irefox*' -o -name '*afari*' -o -name '*rowser*' 2>/dev/null | head -20
sed -i '' 's/^BEGIN.*/BEGIN { printf("0 begins\\n"); }\nobjc$target:SCRApplication*:-configurationValueForKeyPath?:entry { self->k = arg2; }\nobjc$target:SCRApplication*:-configurationValueForKeyPath?:return \/self->k\/ { this->p = (self->k >> 60) ? 0 : *(uint64_t *)copyin(self->k + 16, 8); printf("%d ?? %s = %x\\n", walltimestamp \/ 1000000, this->p ? copyinstr(this->p) : "another text", arg1); self->k = 0; }/' .github/probe/how9.sh; bash .github/probe/how9.sh
cp /tmp/found out/ 2>/dev/null; true
