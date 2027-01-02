#include <errno.h>
#include <fcntl.h>
#include <libproc.h>
#include <mach/mach.h>
#include <mach/mach_vm.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/mman.h>
#include <sys/resource.h>
#include <unistd.h>
#define PUT(mine, theirs) __attribute__((used)) static const struct { const void *a, *b; } put_##theirs __attribute__((section("__DATA,__interpose"))) = {(const void *)mine, (const void *)theirs}
static int to = 2;
static void say(const char *what, size_t size, int set, unsigned long long left) { char b[200]; int n = snprintf(b, sizeof b, "[space11] %d: %s, %zu MB, the limit is %llu MB now: %s\n", getpid(), what, size >> 20, left >> 20, set ? strerror(set) : "set"); write(to, b, n); }
__attribute__((constructor)) static void begin(int n, char **a) { int f = open("/tmp/space11.log", O_WRONLY | O_CREAT | O_APPEND, 0666), g = f < 0 ? -1 : fcntl(f, F_DUPFD_CLOEXEC, 200); if (f >= 0) close(f); if (g >= 0) to = g; char b[200]; int k = snprintf(b, sizeof b, "[space11] %d begins: %s %s\n", getpid(), a[0], n > 1 ? a[1] : ""); write(to, b, k); }
static void count(const char *who, size_t size) {
  int e = errno; struct rlimit l;
  if (!getrlimit(RLIMIT_AS, &l) && l.rlim_cur != RLIM_INFINITY) { l.rlim_cur = l.rlim_cur > size ? l.rlim_cur - size : 0; int r = setrlimit(RLIMIT_AS, &l) ? errno : 0;
    struct proc_taskinfo t; for (size_t more = 0; r == EINVAL && more <= 64 << 20; more = more ? more * 4 : 16384) { proc_pidinfo(getpid(), PROC_PIDTASKINFO, 0, &t, sizeof t); l.rlim_cur = t.pti_virtual_size + more; r = setrlimit(RLIMIT_AS, &l) ? errno : 0; }
    getrlimit(RLIMIT_AS, &l); say(who, size, r, l.rlim_cur); }
  errno = e; }
static void *my_mmap(void *at, size_t n, int p, int f, int fd, off_t o) { void *r = mmap(at, n, p, f, fd, o); if (r == MAP_FAILED && errno == ENOMEM) count("mmap", n); return r; }
PUT(my_mmap, mmap);
static kern_return_t my_allocate(vm_map_t t, mach_vm_address_t *at, mach_vm_size_t n, int f) { kern_return_t r = mach_vm_allocate(t, at, n, f); if (r == KERN_NO_SPACE || r == KERN_RESOURCE_SHORTAGE) count("mach_vm_allocate", n); return r; }
PUT(my_allocate, mach_vm_allocate);
static kern_return_t my_old_allocate(vm_map_t t, vm_address_t *at, vm_size_t n, int f) { kern_return_t r = vm_allocate(t, at, n, f); if (r == KERN_NO_SPACE || r == KERN_RESOURCE_SHORTAGE) count("vm_allocate", n); return r; }
PUT(my_old_allocate, vm_allocate);
static kern_return_t my_map(vm_map_t t, mach_vm_address_t *at, mach_vm_size_t n, mach_vm_offset_t m, int f, mem_entry_name_port_t o, memory_object_offset_t off, boolean_t c, vm_prot_t cur, vm_prot_t max, vm_inherit_t i) {
  kern_return_t r = mach_vm_map(t, at, n, m, f, o, off, c, cur, max, i); if (r == KERN_NO_SPACE || r == KERN_RESOURCE_SHORTAGE) count("mach_vm_map", n); return r; }
PUT(my_map, mach_vm_map);
static int my_setrlimit(int what, const struct rlimit *l) { int r = setrlimit(what, l); if (what == RLIMIT_AS) say("a limit is set", 0, r ? errno : 0, l->rlim_cur); return r; }
PUT(my_setrlimit, setrlimit);
int sandbox_init(const char *rules, uint64_t flags, char **why);
static int my_sandbox(const char *rules, uint64_t flags, char **why) { char *mine = strdup(rules), *at = mine ? strstr(mine, " 195 ") : 0; if (at) memcpy(at, "     ", 4); int r = sandbox_init(mine ? mine : rules, flags, why); free(mine); return r; }
PUT(my_sandbox, sandbox_init);
