#include <errno.h>
#include <fcntl.h>
#include <stdio.h>
#include <string.h>
#include <sys/attr.h>
#include <sys/mount.h>
#include <sys/stat.h>
#include <unistd.h>
static void say(const char *when, const char *path) { struct stat s; if (lstat(path, &s)) { printf("    %-34s %s: %s\n", when, path, strerror(errno)); return; }
  printf("    %-34s %s: number %llu, %lld bytes, links %d, changed %ld.%09ld, touched %ld.%09ld\n", when, path, s.st_ino, s.st_size, s.st_nlink, s.st_mtimespec.tv_sec % 1000, s.st_mtimespec.tv_nsec, s.st_ctimespec.tv_sec % 1000, s.st_ctimespec.tv_nsec); }
static int put(const char *path, const char *text, int how) { int f = open(path, how, 0600); if (f < 0) { printf("    open %s: %s\n", path, strerror(errno)); return -1; } if (*text) write(f, text, strlen(text)); return f; }
int main(int n, char **a) { if (chdir(a[1])) return 1; struct statfs f; statfs(".", &f);
  struct { u_int32_t size; vol_capabilities_attr_t c; } __attribute__((packed)) v; struct attrlist l = { ATTR_BIT_MAP_COUNT, 0, 0, ATTR_VOL_INFO | ATTR_VOL_CAPABILITIES }; memset(&v, 0, sizeof v);
  if (getattrlist(".", &l, &v, sizeof v, 0)) perror("getattrlist"); u_int32_t can = v.c.capabilities[VOL_CAPABILITIES_INTERFACES], known = v.c.valid[VOL_CAPABILITIES_INTERFACES];
  printf("  %s: says it can swap %s, rename without replacing %s\n", f.f_fstypename, known & VOL_CAP_INT_RENAME_SWAP ? can & VOL_CAP_INT_RENAME_SWAP ? "yes" : "no" : "?", known & VOL_CAP_INT_RENAME_EXCL ? can & VOL_CAP_INT_RENAME_EXCL ? "yes" : "no" : "?");
  close(put("sea.zip", "", O_CREAT | O_EXCL | O_WRONLY)); close(put("sea.zip.part", "", O_CREAT | O_EXCL | O_WRONLY)); say("empty", "sea.zip"); say("empty", "sea.zip.part");
  int p = put("sea.zip.part", "abc", O_WRONLY); struct stat s; fstat(p, &s); printf("    the same by its handle: number %llu\n", s.st_ino); close(p); say("three bytes in it", "sea.zip.part");
  p = put("sea.zip.part", "defghi", O_RDWR | O_APPEND | O_NOFOLLOW); fsync(p); close(p); say("nine bytes, and on the disk", "sea.zip.part"); usleep(1100000);
  int r = renameatx_np(AT_FDCWD, "sea.zip.part", AT_FDCWD, "sea.zip", RENAME_SWAP); printf("    SWAP: %s\n", r ? strerror(errno) : "done"); say("after it", "sea.zip"); say("after it", "sea.zip.part");
  if (r) { r = rename("sea.zip.part", "sea.zip"); printf("    a plain rename over it: %s\n", r ? strerror(errno) : "done"); say("after that", "sea.zip"); }
  close(put("b", "b", O_CREAT | O_WRONLY)); r = renameatx_np(AT_FDCWD, "b", AT_FDCWD, "sea.zip", RENAME_EXCL); printf("    without replacing, onto a name that is taken: %s\n", r ? strerror(errno) : "done, AND THE OTHER IS GONE");
  r = renameatx_np(AT_FDCWD, "b", AT_FDCWD, "c", RENAME_EXCL); printf("    without replacing, onto a free name: %s\n", r ? strerror(errno) : "done"); return 0; }
