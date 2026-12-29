// What programs with threads do in memory, one kind each. Built twice: for memory of its own, and for shared memory with the instructions of threads.
typedef unsigned int u32;
typedef unsigned long long u64;
typedef unsigned char u8;
#define E(n) __attribute__((export_name(#n), noinline))

E(sum32) u32 sum32(u32 *p, u32 n, u32 rounds) {
  u32 s = 0;
  for (u32 r = 0; r < rounds; r++) for (u32 i = 0; i < n / 4; i++) s = s * 31 + p[i];
  return s;
}
E(copy8) u32 copy8(u8 *p, u32 n, u32 rounds) {
  u32 half = n / 2;
  for (u32 r = 0; r < rounds; r++) for (u32 i = 0; i < half; i++) p[half + i] = p[i] + (u8)r;
  return p[n - 1];
}
E(mix64) u32 mix64(u64 *p, u32 n, u32 rounds) {
  u64 x = 88172645463325252ull;
  for (u32 r = 0; r < rounds; r++) for (u32 i = 0; i < n / 8; i++) { x ^= x << 13; x ^= x >> 7; x ^= x << 17; p[i] = p[i] * 5 + x; }
  return (u32)p[7];
}
E(axpy) u32 axpy(double *p, u32 n, u32 rounds) {
  u32 k = n / 16;
  for (u32 r = 0; r < rounds; r++) for (u32 i = 0; i < k; i++) p[i] = p[i] * 0.5 + p[k + i] * 1.25 + 1.0;
  return (u32)p[3];
}
E(sieve) u32 sieve(u8 *p, u32 n, u32 rounds) {
  u32 c = 0;
  for (u32 r = 0; r < rounds; r++) {
    c = 0;
    for (u32 i = 0; i < n; i++) p[i] = 1;
    for (u32 i = 2; i < n; i++) if (p[i]) { c++; for (u32 k = i + i; k < n; k += i) p[k] = 0; }
  }
  return c;
}
static void sort(u32 *a, int lo, int hi) {
  while (lo < hi) {
    u32 v = a[(lo + hi) >> 1];
    int i = lo, j = hi;
    while (i <= j) {
      while (a[i] < v) i++;
      while (a[j] > v) j--;
      if (i <= j) { u32 t = a[i]; a[i++] = a[j]; a[j--] = t; }
    }
    if (j - lo < hi - i) { sort(a, lo, j); lo = i; } else { sort(a, i, hi); hi = j; }
  }
}
E(quick) u32 quick(u32 *p, u32 n, u32 rounds) {
  u32 s = 0;
  for (u32 r = 0; r < rounds; r++) {
    u32 x = 12345 + r;
    for (u32 i = 0; i < n / 4; i++) { x = x * 1664525 + 1013904223; p[i] = x >> 4; }
    sort(p, 0, (int)(n / 4) - 1);
    s += p[n / 8];
  }
  return s;
}
// No memory at all: what the interpreter does by itself.
E(mandel) u32 mandel(u8 *p, u32 n, u32 rounds) {
  u32 c = 0;
  for (u32 y = 0; y < rounds; y++) for (u32 x = 0; x < 256; x++) {
    double a = 0, b = 0, u = x / 100.0 - 2.0, v = y / 100.0 - 1.0;
    u32 i = 0;
    for (; i < 200 && a * a + b * b < 4.0; i++) { double t = a * a - b * b + u; b = 2 * a * b + v; a = t; }
    c += i;
  }
  return c;
}
typedef u8 v16 __attribute__((vector_size(16), aligned(1)));
E(blur) u32 blur(u8 *p, u32 n, u32 rounds) {
  u32 half = n / 2;
  for (u32 r = 0; r < rounds; r++) for (u32 i = 0; i + 32 <= half; i += 16) {
    v16 a = *(v16 *)(p + i), b = *(v16 *)(p + i + 1), c = *(v16 *)(p + i + 16);
    *(v16 *)(p + half + i) = __builtin_wasm_avgr_u_i8x16(__builtin_wasm_avgr_u_i8x16(a, b), c);
  }
  return p[half + 5];
}
E(move) u32 move(u8 *p, u32 n, u32 rounds) {
  for (u32 r = 0; r < rounds; r++) { p[r & 7] = r; __builtin_memcpy(p + n / 2, p, n / 2); }
  return p[n / 2 + 1];
}
#ifdef THREADS
// A lock as programs make it: taken and given back, and a wait when another one has it. All threads the same one, at 64.
E(lock) u32 lock(u8 *q, u32 n, u32 rounds) {
  u32 *p = (u32 *)64;
  for (u32 r = 0; r < rounds; r++) {
    u32 was = 0;
    if (!__atomic_compare_exchange_n(p, &was, 1, 0, __ATOMIC_SEQ_CST, __ATOMIC_SEQ_CST))
      while (__atomic_exchange_n(p, 2, __ATOMIC_SEQ_CST) != 0) __builtin_wasm_memory_atomic_wait32((int *)p, 2, -1);
    p[1]++;
    if (__atomic_exchange_n(p, 0, __ATOMIC_SEQ_CST) == 2) __builtin_wasm_memory_atomic_notify((int *)p, 1);
  }
  return p[1];
}
#endif
// A stack of its own for each thread.
E(stack) void stack(u32 top) { __asm__ volatile(".globaltype __stack_pointer, i32\nlocal.get %0\nglobal.set __stack_pointer" :: "r"(top)); }
