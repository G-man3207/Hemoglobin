#!/bin/bash
. .github/mac-tools.sh; set +u; mkdir -p ~/Downloads; echo others > ~/Downloads/of-others.txt; rm -rf /tmp/Looker.app; mkdir -p /tmp/Looker.app/Contents/MacOS
cat > /tmp/looker.m <<'M'
#import <Cocoa/Cocoa.h>
#include <dirent.h>
#include <errno.h>
#include <fcntl.h>
#include <sys/stat.h>
int main(int c, char **v) { @autoreleasepool { NSString *h = NSHomeDirectory(), *what = @(v[1]); const char *other = [h stringByAppendingString:@"/Downloads/of-others.txt"].UTF8String, *own = [h stringByAppendingString:@"/Downloads/of-mine.txt"].UTF8String; FILE *out = fopen([@"/tmp/looker-" stringByAppendingString:what].UTF8String, "w"); setvbuf(out, NULL, _IONBF, 0); char b[9] = {0}; errno = 0; long r = -1; double t = NSProcessInfo.processInfo.systemUptime; struct stat s;
  if ([what isEqual:@"stat"]) r = stat(other, &s); else if ([what isEqual:@"make"]) { int f = open(own, O_CREAT | O_WRONLY | O_TRUNC, 0644); r = f < 0 ? f : write(f, "mine", 4); } else if ([what isEqual:@"own"]) { int f = open(own, O_RDONLY); r = f < 0 ? f : read(f, b, 8); } else if ([what isEqual:@"other"]) { int f = open(other, O_RDONLY); r = f < 0 ? f : read(f, b, 8); } else if ([what isEqual:@"list"]) { DIR *d = opendir([h stringByAppendingString:@"/Downloads"].UTF8String); r = d ? 0 : -1; if (d) while (readdir(d)) r++; }
  fprintf(out, "%ld, errno %d, after %.0f ms", r, errno, (NSProcessInfo.processInfo.systemUptime - t) * 1000); } return 0; }
M
clang -fobjc-arc -framework Cocoa -o /tmp/Looker.app/Contents/MacOS/Looker /tmp/looker.m 2>&1 | grep -A3 error
echo '<?xml version="1.0"?><plist version="1.0"><dict><key>CFBundleIdentifier</key><string>example.looker</string><key>CFBundleName</key><string>Looker</string><key>CFBundleExecutable</key><string>Looker</string><key>CFBundlePackageType</key><string>APPL</string><key>LSUIElement</key><true/></dict></plist>' > /tmp/Looker.app/Contents/Info.plist; codesign --force --sign - /tmp/Looker.app 2>&1 | grep -v replacing
asks() { local p t=; for p in SecurityAgent UserNotificationCenter CoreServicesUIAgent universalAccessAuthWarn; do t+=$(events "tell process \"$p\" to get {value of every static text of window 1, name of every button of window 1}" | grep -v 'rror' | cut -c1-260 | sed "s/^/ ($p) /"); done; echo "${t:-nothing}"; }
echo "  macOS $(sw_vers -productVersion)"; for w in stat make own other list; do rm -f /tmp/looker-$w; open -n /tmp/Looker.app --args $w; sleep 3; echo "  $w: $(cat /tmp/looker-$w 2>/dev/null), macOS asks: $(asks)"; shot "looker-$w"; pkill -x Looker; sleep 0.5; done
sudo sqlite3 "$HOME/Library/Application Support/com.apple.TCC/TCC.db" "select service, client, auth_value from access where service like '%Folder%' or service like '%AllFiles%'" 2>&1 | head -12; sudo sqlite3 "/Library/Application Support/com.apple.TCC/TCC.db" "select service, client, auth_value from access where service like '%Folder%' or service like '%AllFiles%'" 2>&1 | head -12
rm -rf ~/Downloads/of-*.txt /tmp/Looker.app; true
