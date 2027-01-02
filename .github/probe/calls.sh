#!/bin/bash
. .github/mac-tools.sh; set +u; P=.github/probe; C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'
for k in alert print; do echo "<!doctype html><title>calls</title><h1>calls</h1><script>setTimeout(() => $k('Your session ends'), 7000)</script>" > site/calls-$k.html; done
cat > /tmp/dock.m <<'E'
#import <Cocoa/Cocoa.h>
#import <dlfcn.h>
static id get(AXUIElementRef x, CFStringRef n) { CFTypeRef o = NULL; AXUIElementCopyAttributeValue(x, n, &o); return CFBridgingRelease(o); }
typedef CGImageRef (*Shot)(CGRect, uint32_t, uint32_t, uint32_t);
static NSData *look(Shot shot, CGRect r) { CGImageRef i = shot(r, 1, 0, 1 << 4); if (!i) return nil; NSData *d = CFBridgingRelease(CGDataProviderCopyData(CGImageGetDataProvider(i))); CGImageRelease(i); return d; }
int main(int c, char **v) { @autoreleasepool {
  pid_t dock = [NSRunningApplication runningApplicationsWithBundleIdentifier:@"com.apple.dock"].firstObject.processIdentifier; AXUIElementRef app = AXUIElementCreateApplication(dock); CGRect spot = CGRectZero;
  for (id i in get((__bridge AXUIElementRef)[get(app, CFSTR("AXChildren")) firstObject], CFSTR("AXChildren"))) if ([get((__bridge AXUIElementRef)i, CFSTR("AXTitle")) isEqual:@(v[1])]) { AXValueGetValue((__bridge AXValueRef)get((__bridge AXUIElementRef)i, CFSTR("AXPosition")), kAXValueCGPointType, &spot.origin); AXValueGetValue((__bridge AXValueRef)get((__bridge AXUIElementRef)i, CFSTR("AXSize")), kAXValueCGSizeType, &spot.size); }
  if (spot.size.width == 0) { printf("  no icon called %s\n", v[1]); return 0; }
  Shot shot = (Shot)dlsym(RTLD_DEFAULT, "CGWindowListCreateImage"); CGRect above = CGRectMake(spot.origin.x + 4, spot.origin.y - 50, spot.size.width - 8, 40); NSData *still = look(shot, above); if (!still) { printf("  no picture\n"); return 0; }
  int ups = 0, last = 0, n = 0, high = 0; double begun = CFAbsoluteTimeGetCurrent(), end = begun + atof(v[2]), first = 0; size_t row = still.length / 40; const uint8_t *a = still.bytes;
  while (CFAbsoluteTimeGetCurrent() < end) { NSData *d = look(shot, above); const uint8_t *b = d.bytes; int up = 0; if (d.length == still.length) for (int r = 0; r < 40; r++) { long s = 0; for (size_t k = r * row; k < (r + 1) * row; k++) s += abs(a[k] - b[k]); if (s > (long)row * 4) { up = 40 - r; break; } } n++; if (up > high) high = up; if (up > 5 && last <= 5) { ups++; if (!first) first = CFAbsoluteTimeGetCurrent() - begun; } last = up; usleep(20000); }
  printf("  %s: %d times up, first after %.1f s, %d points at most, in %d looks\n", v[1], ups, first, high, n);
} }
E
cc -O2 -fobjc-arc -framework Cocoa -o /tmp/dock /tmp/dock.m 2>&1 | grep -A3 error; [ "$OLD" = none ] || curl -fsSL -o /tmp/old.zip https://github.com/G-man3207/Hemoglobin/releases/download/v${OLD:-0.6.6}/Hemoglobin-macos-arm64.zip
[ -f /tmp/trial.zip ] || [ ! -f hemo ] || { make_app; ditto -ck --keepParent out/Hemoglobin.app /tmp/trial.zip; rm -rf out/Hemoglobin.app; }
for which in ${WHO:-old trial chrome safari}; do for k in alert print; do
  case $which in chrome) who='Google Chrome'; icon='Google Chrome'; ("$C" --user-data-dir=/tmp/c-calls-$k --no-first-run --no-default-browser-check --disable-search-engine-choice-screen "http://127.0.0.1:8765/second.html" > /dev/null 2>&1 < /dev/null) & sleep 10;; safari) who=Safari; icon=Safari; open -a Safari "http://127.0.0.1:8765/second.html"; sleep 8;;
    *) [ -f /tmp/$which.zip ] || continue; who=hemo; icon=Hemoglobin; rm -rf "$HOME/Library/Application Support/hemo" /tmp/m; mkdir /tmp/m; ditto -xk /tmp/$which.zip /tmp/m; open /tmp/m/Hemoglobin.app; sleep 5;; esac
  events "set frontmost of process \"$who\" to true" > /dev/null; hands key 37 cmd wait 400 type "http://127.0.0.1:8765/calls-$k.html" key 36 wait 1500; open -a TextEdit; sleep 2; echo "$which, $k:"; /tmp/dock "$icon" 8; screencapture -x out/$which-$k.png
  pkill TextEdit; case $which in chrome) pkill -f 'Google Chrome';; safari) pkill Safari;; *) pkill -x hemo;; esac; sleep 3
done; done; rm -rf /tmp/m "$HOME/Library/Application Support/hemo"; true
