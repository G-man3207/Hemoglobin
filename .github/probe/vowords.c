#include <dlfcn.h>
#include <mach-o/dyld.h>
#include <mach-o/getsect.h>
#include <stdio.h>
#include <string.h>
#include <ctype.h>
int main(int n, char **a) {
  for (int i = 1; i < n; i++) if (!dlopen(a[i], RTLD_LAZY)) fprintf(stderr, "  no %s\n", a[i]);
  for (uint32_t k = 0; k < _dyld_image_count(); k++) for (int i = 1; i < n; i++) {
    const char *name = _dyld_get_image_name(k), *base = strrchr(a[i], '/');
    if (!name || !base || !strrchr(name, '/') || strcmp(strrchr(name, '/'), base)) continue;
    const char *parts[] = {"__cstring", "__oslogstring", "__objc_methname"};
    for (int j = 0; j < 1; j++) { unsigned long size = 0; const char *p = (const char *)getsectiondata((const struct mach_header_64 *)_dyld_get_image_header(k), "__TEXT", parts[j], &size), *end = p + size;
      for (; p && p < end; p += strlen(p) + 1) { const char *q = p; while (isalpha((unsigned char)*q)) q++; if (!strncmp(p, "AX", 2) && !*q && q - p > 4) printf("%s\n", p); } }
  }
}
