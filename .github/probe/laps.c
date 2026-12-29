// How long each call takes by which the browser starts the process of a page (processes/appcontainer.blood, `launch`): laps PROGRAM ARGUMENTS TIMES HOW. HOW: today (a container with a profile for each, deleted right after), derived (its number alone, without a profile), shared (one profile for all).
#define _WIN32_WINNT 0x0A00
#include <windows.h>
#include <userenv.h>
#include <sddl.h>
#include <stdio.h>
#include <stdlib.h>
#pragma comment(lib, "userenv.lib")
#pragma comment(lib, "advapi32.lib")
// As less_rights in appcontainer.blood: no privilege, and refused what is allowed to the user alone or to a group that not everybody is in.
static HANDLE less(void) {
  HANDLE t, made = 0; OpenProcessToken(GetCurrentProcess(), TOKEN_ASSIGN_PRIMARY | TOKEN_DUPLICATE | TOKEN_QUERY, &t); static BYTE user[256], groups[65536]; DWORD n; GetTokenInformation(t, TokenUser, user, 256, &n); GetTokenInformation(t, TokenGroups, groups, 65536, &n);
  static SID_AND_ATTRIBUTES off[600]; int k = 0; off[k++].Sid = ((TOKEN_USER *)user)->User.Sid; TOKEN_GROUPS *g = (void *)groups; PSID all, users; ConvertStringSidToSidA("S-1-1-0", &all); ConvertStringSidToSidA("S-1-5-32-545", &users);
  for (DWORD i = 0; i < g->GroupCount; i++) { DWORD a = g->Groups[i].Attributes; if (a & SE_GROUP_INTEGRITY || (a & SE_GROUP_LOGON_ID) == SE_GROUP_LOGON_ID || EqualSid(g->Groups[i].Sid, all) || EqualSid(g->Groups[i].Sid, users)) continue; off[k].Attributes = 0; off[k++].Sid = g->Groups[i].Sid; }
  if (!CreateRestrictedToken(t, DISABLE_MAX_PRIVILEGE, k, off, 0, 0, 0, 0, &made)) printf("no token: %lu\n", GetLastError()); return made;
}

static double now(void) { LARGE_INTEGER t, f; QueryPerformanceCounter(&t); QueryPerformanceFrequency(&f); return t.QuadPart * 1000.0 / f.QuadPart; }
static int by_size(const void *a, const void *b) { double x = *(double *)a, y = *(double *)b; return x < y ? -1 : x > y; }
int main(int n, char **a) {
  int times = atoi(a[3]), failed = 0; char how = a[4][0]; static double t[6][1000]; DWORD error = 0, code = 0; PSID kept = 0; WCHAR all[64]; swprintf(all, 64, L"laps-all-%lu", GetCurrentProcessId()); if (how == 's') CreateAppContainerProfile(all, all, all, 0, 0, &kept);
  for (int i = 0; i < times; i++) {
    SIZE_T size = 0; InitializeProcThreadAttributeList(0, 6, 0, &size); LPPROC_THREAD_ATTRIBUTE_LIST list = malloc(size); InitializeProcThreadAttributeList(list, 6, 0, &size); DWORD64 policies = 0x1111111111111105; DWORD one = 1; UpdateProcThreadAttribute(list, 0, 0x20007, &policies, 8, 0, 0);
    HANDLE job = CreateJobObjectW(0, 0); JOBOBJECT_EXTENDED_LIMIT_INFORMATION l = { 0 }; l.BasicLimitInformation.LimitFlags = JOB_OBJECT_LIMIT_ACTIVE_PROCESS | JOB_OBJECT_LIMIT_PROCESS_MEMORY | JOB_OBJECT_LIMIT_DIE_ON_UNHANDLED_EXCEPTION | JOB_OBJECT_LIMIT_KILL_ON_JOB_CLOSE; l.BasicLimitInformation.ActiveProcessLimit = 1; l.ProcessMemoryLimit = 9ull << 30; SetInformationJobObject(job, 9, &l, sizeof l); DWORD ui = 0xFF; SetInformationJobObject(job, 4, &ui, 4); UpdateProcThreadAttribute(list, 0, 0x2000D, &job, 8, 0, 0);
    SECURITY_CAPABILITIES box = { 0 }; WCHAR id[64]; swprintf(id, 64, L"laps-%lu-%d", GetCurrentProcessId(), i); double t0 = now(); HRESULT r = 0;
    if (how == 't') r = CreateAppContainerProfile(id, id, id, 0, 0, &box.AppContainerSid); else if (how == 'd') r = DeriveAppContainerSidFromAppContainerName(id, &box.AppContainerSid); else box.AppContainerSid = kept;
    double t1 = now(); HANDLE token = less(); double t2 = now(); if (r) error = r;
    UpdateProcThreadAttribute(list, 0, 0x20009, &box, sizeof box, 0, 0); UpdateProcThreadAttribute(list, 0, 0x2000F, &one, 4, 0, 0); UpdateProcThreadAttribute(list, 0, 0x2000E, &one, 4, 0, 0);
    STARTUPINFOEXA s = { { sizeof s } }; s.lpAttributeList = list; PROCESS_INFORMATION p = { 0 }; char line[900]; sprintf(line, "\"%s\" %s", a[1], a[2]); char env[600]; int e = sprintf(env, "LOCALAPPDATA=C:\\") + 1; e += sprintf(env + e, "SystemRoot=C:\\Windows") + 1; env[e] = 0;
    BOOL ok = CreateProcessAsUserA(token, a[1], line, 0, 0, FALSE, EXTENDED_STARTUPINFO_PRESENT | DETACHED_PROCESS, env, "C:\\Windows", &s.StartupInfo, &p); double t3 = now(); if (!ok) { failed++; error = GetLastError(); }
    if (how == 't') DeleteAppContainerProfile(id); double t4 = now(); if (ok) { WaitForSingleObject(p.hProcess, 20000); GetExitCodeProcess(p.hProcess, &code); CloseHandle(p.hProcess); CloseHandle(p.hThread); } double t5 = now();
    t[0][i] = t1 - t0; t[1][i] = t2 - t1; t[2][i] = t3 - t2; t[3][i] = t4 - t3; t[4][i] = t5 - t3; t[5][i] = t4 - t0; CloseHandle(token); CloseHandle(job); free(list);
  }
  if (kept) DeleteAppContainerProfile(all); const char *names[] = { "container", "rights", "process", "delete", "runs", "ALL OF IT" }; printf("  %-8s", a[4]);
  for (int k = 0; k < 6; k++) { double first = t[k][0]; qsort(t[k], times, 8, by_size); printf("%s %.1f/%.1f/%.1f  ", names[k], first, t[k][times / 2], t[k][times - 1]); } printf("%d of %d failed, last error %08lx, ended with %08lx\n", failed, times, error, code); return 0;
}
