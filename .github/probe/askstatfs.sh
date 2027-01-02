#!/bin/bash
echo "=== statfs"; sw_vers | tail -2; cat > /tmp/s.c <<'C'
#include <stddef.h>
#include <stdio.h>
#include <sys/mount.h>
#include <sys/param.h>
int main(int n, char **a) { printf("  sizeof %zu, f_flags at %zu, f_fstypename at %zu (%zu bytes), f_mntonname at %zu (%zu bytes), f_mntfromname at %zu\n", sizeof(struct statfs), offsetof(struct statfs, f_flags), offsetof(struct statfs, f_fstypename), sizeof(((struct statfs *)0)->f_fstypename), offsetof(struct statfs, f_mntonname), sizeof(((struct statfs *)0)->f_mntonname), offsetof(struct statfs, f_mntfromname));
  for (int i = 1; i < n; i++) { struct statfs f; if (statfs(a[i], &f)) perror(a[i]); else printf("  %s: \"%s\", mounted on %s\n", a[i], f.f_fstypename, f.f_mntonname); } }
C
for x in arm64 x86_64; do echo "  $x"; cc -arch $x -w -o /tmp/s-$x /tmp/s.c && { [ $x = arm64 ] || arch -x86_64 true 2> /dev/null; } && /tmp/s-$x / /tmp /private/tmp "$HOME" "$HOME/Downloads" /Applications; done
hdiutil create -quiet -size 8m -fs 'Case-sensitive APFS' -volname CASES /tmp/c.dmg; hdiutil attach -quiet /tmp/c.dmg; /tmp/s-arm64 /Volumes/CASES; hdiutil detach -quiet /Volumes/CASES; echo "=== statfs ended: 0"; mkdir -p out; date > out/date.txt
