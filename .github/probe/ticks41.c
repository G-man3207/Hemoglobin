// How late a wait of 3.3 ms ends, by who asks for the fine clock of Windows and when. ticks41.exe WAY MS KEEP: WAY 0 nobody asks, 1 once for all of the time, 2 the thread that waits, before each wait, and gives it back
// after it (Hemoglobin 0.6.7), 3 another thread, which is told so just before the wait and just after it (0.7.0 to 0.7.4), 4 nobody: a thread that waits for an exact timer rings, and the one that waits sets that timer (for 0.8). KEEP 1: this process says as ours do that Windows may not leave it out.
#define _WIN32_WINNT 0x0A00
#include <windows.h>
#include <stdio.h>
#include <stdlib.h>
#pragma comment(lib, "winmm.lib")
#pragma comment(lib, "synchronization.lib")
#define TIMES 600
static double hz; static double now(void) { LARGE_INTEGER t; QueryPerformanceCounter(&t); return t.QuadPart * 1000.0 / hz; }
static volatile LONG gate = 0; static LONG never = 0;
static double told_at, asked_at; static double behind[TIMES * 2]; static volatile LONG n_behind = 0;
static DWORD WINAPI helper(void *x) {
  LONG seen = 0;
  for (;;) {
    LONG g = gate;
    if (g == seen) { WaitOnAddress(&gate, &seen, 4, INFINITE); continue; }
    while (seen != g) { seen++; if (seen & 1) { timeBeginPeriod(1); if (n_behind < TIMES * 2) behind[n_behind++] = now() - told_at; } else timeEndPeriod(1); }
  }
}
static void tell(void) { told_at = now(); InterlockedIncrement(&gate); WakeByAddressSingle((void *)&gate); }
// The word of the browser, for which a page waits without an end: from a thread that sleeps by an exact timer, as the one does that waits for the beat.
static volatile LONG word = 0; static volatile LONG wanted = 0;
static DWORD WINAPI beats(void *x) {
  HANDLE exact = CreateWaitableTimerExW(0, 0, CREATE_WAITABLE_TIMER_HIGH_RESOLUTION, TIMER_ALL_ACCESS); LONG seen = 0;
  for (;;) {
    LONG g = wanted; if (g == seen) { WaitOnAddress(&wanted, &seen, 4, INFINITE); continue; } seen = g;
    LARGE_INTEGER t; t.QuadPart = -(LONGLONG)((1.0 + rand() % 4000 / 1000.0) * 1e4); if (exact) { SetWaitableTimer(exact, &t, 0, 0, 0, 0); WaitForSingleObject(exact, INFINITE); } else Sleep(2);
    InterlockedIncrement(&word); WakeByAddressSingle((void *)&word);
  }
}
static HANDLE rings; static volatile LONG door = 0;
static DWORD WINAPI ringer(void *x) { for (;;) { WaitForSingleObject(rings, INFINITE); InterlockedIncrement(&door); WakeByAddressSingle((void *)&door); } }
static int by(const void *a, const void *b) { double x = *(double *)a, y = *(double *)b; return x < y ? -1 : x > y; }
int main(int n, char **a) {
  LARGE_INTEGER f; QueryPerformanceFrequency(&f); hz = (double)f.QuadPart; int way = atoi(a[1]); double each = atof(a[2]); static double late[TIMES]; double cost = 0;
  if (n > 3 && atoi(a[3])) { PROCESS_POWER_THROTTLING_STATE s = { 1, PROCESS_POWER_THROTTLING_EXECUTION_SPEED | 4, 0 }; if (!SetProcessInformation(GetCurrentProcess(), ProcessPowerThrottling, &s, sizeof s)) printf("(refused %lu) ", GetLastError()); }
  if (way == 4) { rings = CreateWaitableTimerExW(0, 0, CREATE_WAITABLE_TIMER_HIGH_RESOLUTION, TIMER_ALL_ACCESS); if (!rings) { printf("no such timer: %lu\n", GetLastError()); return 0; } CreateThread(0, 0, ringer, 0, 0, 0); } CreateThread(0, 0, helper, 0, 0, 0); CreateThread(0, 0, beats, 0, 0, 0); if (way == 1) timeBeginPeriod(1); Sleep(300);
  for (int i = 0; i < TIMES; i++) {
    LONG was = word; InterlockedIncrement(&wanted); WakeByAddressSingle((void *)&wanted); while (word == was) WaitOnAddress(&word, &was, 4, INFINITE);
    double t0 = now(); if (way == 2) timeBeginPeriod(1); else if (way == 3) tell(); cost += now() - t0;
    double until = t0 + each, t; if (way == 4) { LONG before = door; double left = until - now(); LARGE_INTEGER d; d.QuadPart = -(LONGLONG)(left * 1e4 + 0.999); double c = now(); SetWaitableTimer(rings, &d, 0, 0, 0, 0); cost += now() - c; while (door == before) WaitOnAddress(&door, &before, 4, INFINITE); }
    while ((t = now()) < until) { DWORD ms = (DWORD)(until - t); if (ms < until - t) ms++; LONG zero = 0; WaitOnAddress(&never, &zero, 4, ms); }
    late[i] = t - until; t0 = now(); if (way == 2) timeEndPeriod(1); else if (way == 3) tell(); cost += now() - t0;
  }
  double sum = 0; int over[4] = { 0 }; for (int i = 0; i < TIMES; i++) { sum += late[i]; over[0] += late[i] > 1; over[1] += late[i] > 2; over[2] += late[i] > 4; over[3] += late[i] > 8; } qsort(late, TIMES, sizeof(double), by);
  printf("late by %.2f ms in the middle, a tenth by %.2f, the most %.2f, mean %.2f; over 1 | 2 | 4 | 8 ms: %d | %d | %d | %d of %d; the thread itself pays %.3f ms a time", late[TIMES / 2], late[TIMES * 9 / 10], late[TIMES - 1], sum / TIMES, over[0], over[1], over[2], over[3], TIMES, cost / TIMES);
  if (way == 3 && n_behind) { int k = n_behind; qsort(behind, k, sizeof(double), by); printf("; the other one has asked %.3f ms after it was told, a tenth %.3f", behind[k / 2], behind[k * 9 / 10]); }
  printf("\n"); return 0;
}
