// How much of the cage of a page process the emulator of Windows on ARM can live with: the container of the strict kind with each capability that lets it at something, the lock on new code put on by the process itself, and what is really shut then.
#define _WIN32_WINNT 0x0A00
#include <winsock2.h>
#include <windows.h>
#include <userenv.h>
#include <sddl.h>
#include <stdio.h>
#pragma comment(lib, "userenv.lib")
#pragma comment(lib, "advapi32.lib")
#pragma comment(lib, "ws2_32.lib")
static char me[MAX_PATH]; static WCHAR kept[MAX_PATH];
typedef BOOL (WINAPI *Derive)(LPCWSTR, PSID **, DWORD *, PSID **, DWORD *);
// As less_rights in appcontainer.blood: no privilege, and refused what is allowed to the user alone or to a group that not everybody is in.
static HANDLE less(void) {
  HANDLE t, made = 0; OpenProcessToken(GetCurrentProcess(), TOKEN_ASSIGN_PRIMARY | TOKEN_DUPLICATE | TOKEN_QUERY, &t); static BYTE user[256], groups[65536]; DWORD n; GetTokenInformation(t, TokenUser, user, 256, &n); GetTokenInformation(t, TokenGroups, groups, 65536, &n);
  static SID_AND_ATTRIBUTES off[600]; int k = 0; off[k++].Sid = ((TOKEN_USER *)user)->User.Sid; TOKEN_GROUPS *g = (void *)groups; PSID all, users; ConvertStringSidToSidA("S-1-1-0", &all); ConvertStringSidToSidA("S-1-5-32-545", &users);
  for (DWORD i = 0; i < g->GroupCount; i++) { DWORD a = g->Groups[i].Attributes; if (a & SE_GROUP_INTEGRITY || (a & SE_GROUP_LOGON_ID) == SE_GROUP_LOGON_ID || EqualSid(g->Groups[i].Sid, all) || EqualSid(g->Groups[i].Sid, users)) continue; off[k].Attributes = 0; off[k++].Sid = g->Groups[i].Sid; }
  if (!CreateRestrictedToken(t, DISABLE_MAX_PRIVILEGE, k, off, 0, 0, 0, 0, &made)) printf("no token: %lu\n", GetLastError()); return made;
}
// how: 1 in an AppContainer, 2 in one of the less privileged kind; caps: names, with commas between
static DWORD go(const char *name, DWORD64 policies, int how, const char *caps, const char *child, BOOL one_child) {
  SIZE_T size = 0; InitializeProcThreadAttributeList(0, 6, 0, &size); LPPROC_THREAD_ATTRIBUTE_LIST list = malloc(size); InitializeProcThreadAttributeList(list, 6, 0, &size);
  if (policies) UpdateProcThreadAttribute(list, 0, 0x20007, &policies, 8, 0, 0);
  HANDLE job = CreateJobObjectW(0, 0); JOBOBJECT_EXTENDED_LIMIT_INFORMATION l = { 0 }; l.BasicLimitInformation.LimitFlags = JOB_OBJECT_LIMIT_ACTIVE_PROCESS | JOB_OBJECT_LIMIT_PROCESS_MEMORY | JOB_OBJECT_LIMIT_DIE_ON_UNHANDLED_EXCEPTION | JOB_OBJECT_LIMIT_KILL_ON_JOB_CLOSE; l.BasicLimitInformation.ActiveProcessLimit = 1; l.ProcessMemoryLimit = 4ull << 30; SetInformationJobObject(job, 9, &l, sizeof l); DWORD ui = 0xFF; SetInformationJobObject(job, 4, &ui, 4); UpdateProcThreadAttribute(list, 0, 0x2000D, &job, 8, 0, 0);
  SECURITY_CAPABILITIES box = { 0 }; WCHAR id[64]; static int turn; swprintf(id, 64, L"cage-%lu-%d", GetCurrentProcessId(), turn++); DWORD one = 1; static SID_AND_ATTRIBUTES has[64]; int n = 0;
  if (caps) { Derive derive = (Derive)GetProcAddress(GetModuleHandleA("kernelbase.dll"), "DeriveCapabilitySidsFromName"); char all[1500]; strcpy(all, caps); for (char *c = strtok(all, ","); c; c = strtok(0, ",")) { WCHAR w[100]; MultiByteToWideChar(CP_UTF8, 0, c, -1, w, 100); PSID *g, *s; DWORD gn, sn; if (derive && derive(w, &g, &gn, &s, &sn) && sn) { has[n].Sid = s[0]; has[n++].Attributes = SE_GROUP_ENABLED; } else printf("  no such capability: %s\n", c); } }
  CreateAppContainerProfile(id, id, id, 0, 0, &box.AppContainerSid); box.Capabilities = n ? has : 0; box.CapabilityCount = n; UpdateProcThreadAttribute(list, 0, 0x20009, &box, sizeof box, 0, 0); if (how > 1) UpdateProcThreadAttribute(list, 0, 0x2000F, &one, 4, 0, 0); if (one_child) UpdateProcThreadAttribute(list, 0, 0x2000E, &one, 4, 0, 0);
  SECURITY_ATTRIBUTES passes = { sizeof passes, 0, 1 }; HANDLE in, out; CreatePipe(&in, &out, &passes, 0); SetHandleInformation(in, HANDLE_FLAG_INHERIT, 0); HANDLE token = less();
  STARTUPINFOEXA s = { { sizeof s } }; s.StartupInfo.dwFlags = STARTF_USESTDHANDLES; s.StartupInfo.hStdOutput = s.StartupInfo.hStdError = out; s.lpAttributeList = list; PROCESS_INFORMATION p = { 0 }; char line[900]; sprintf(line, "\"%s\" %s \"%ls\" %lu", me, child, kept, GetCurrentProcessId());
  char env[600]; int e = sprintf(env, "LOCALAPPDATA=C:\\") + 1; e += sprintf(env + e, "SystemRoot=C:\\Windows") + 1; env[e] = 0;
  BOOL ok = CreateProcessAsUserA(token, me, line, 0, 0, TRUE, EXTENDED_STARTUPINFO_PRESENT | DETACHED_PROCESS, env, "C:\\Windows", &s.StartupInfo, &p); DWORD error = GetLastError(); CloseHandle(out);
  static char said[4000]; said[0] = 0; DWORD got = 0, code = 0; if (ok) { if (WaitForSingleObject(p.hProcess, 8000)) TerminateProcess(p.hProcess, 99); GetExitCodeProcess(p.hProcess, &code); DWORD r; while (got < 3900 && ReadFile(in, said + got, 3900 - got, &r, 0) && r) got += r; said[got] = 0; CloseHandle(p.hProcess); CloseHandle(p.hThread); }
  if (ok) printf("  %-58s %s, ended with %08lx%s%s\n", name, code == 7 ? "RIGHT" : "WRONG", code, got ? ", says: " : "", said); else printf("  %-58s WRONG, never began: %lu\n", name, error); fflush(stdout); CloseHandle(in); DeleteAppContainerProfile(id); CloseHandle(token); CloseHandle(job); return ok ? code : ~0u;
}
static char says[3900]; static void say(const char *a, ...) { va_list v; va_start(v, a); vsprintf(says + strlen(says), a, v); va_end(v); }
static int less_of(const void *a, const void *b) { double x = *(double *)a, y = *(double *)b; return x < y ? -1 : x > y; }
static void work(void) { static double v[50000]; for (int i = 0; i < 50000; i++) v[i] = (i * 7919) % 50021 * 0.5; qsort(v, 50000, 8, less_of); char s[200]; sprintf(s, "%.3f %s %d", v[100], "x", (int)v[4000]); HMODULE b = LoadLibraryExA("bcrypt.dll", 0, LOAD_LIBRARY_SEARCH_SYSTEM32); if (!b) say("no bcrypt %lu ", GetLastError()); else { typedef LONG (WINAPI *Gen)(void *, BYTE *, ULONG, ULONG); BYTE r[16]; LONG k = ((Gen)GetProcAddress(b, "BCryptGenRandom"))(0, r, 16, 2); if (k) say("no chance %08lx ", k); } }
static DWORD WINAPI threads(void *x) { work(); return 5; }
// What a page process tries that was taken over.
static void tries(WCHAR *kept_file, DWORD browser) {
  void *w = VirtualAlloc(0, 4096, MEM_COMMIT | MEM_RESERVE, PAGE_EXECUTE_READWRITE); say("rwx memory %s; ", w ? "GOT" : "refused"); void *x = VirtualAlloc(0, 4096, MEM_COMMIT | MEM_RESERVE, PAGE_READWRITE); DWORD was; if (x) *(BYTE *)x = 0xC3; say("runs what it wrote %s; ", x && VirtualProtect(x, 4096, PAGE_EXECUTE_READ, &was) ? "GOT" : "refused");
  HANDLE f = CreateFileW(kept_file, GENERIC_READ, 7, 0, OPEN_EXISTING, 0, 0); say("the user's file %s; ", f != INVALID_HANDLE_VALUE ? "GOT" : "refused");
  const char *folders[] = { "C:\\*", "C:\\Users\\*", "C:\\Users\\Public\\*", "C:\\Windows\\*", "C:\\Program Files\\*", "C:\\Windows\\Temp\\*", "C:\\ProgramData\\*", 0 }; for (int i = 0; folders[i]; i++) { WIN32_FIND_DATAA d; HANDLE h = FindFirstFileA(folders[i], &d); say("%s %s; ", folders[i], h != INVALID_HANDLE_VALUE ? "GOT" : "refused"); }
  const char *writes[] = { "C:\\Users\\Public\\cage", "C:\\Windows\\Temp\\cage", "C:\\ProgramData\\cage", "C:\\cage", 0 }; for (int i = 0; writes[i]; i++) { HANDLE h = CreateFileA(writes[i], GENERIC_WRITE, 0, 0, CREATE_ALWAYS, FILE_FLAG_DELETE_ON_CLOSE, 0); say("writes %s %s; ", writes[i], h != INVALID_HANDLE_VALUE ? "GOT" : "refused"); }
  HKEY k; say("the user's registry %s; ", RegOpenKeyExA(HKEY_CURRENT_USER, "Software", 0, KEY_READ, &k) ? "refused" : "GOT"); say("the computer's registry %s; ", RegOpenKeyExA(HKEY_LOCAL_MACHINE, "Software", 0, KEY_READ, &k) ? "refused" : "GOT"); say("writes the user's registry %s; ", RegOpenKeyExA(HKEY_CURRENT_USER, "Software", 0, KEY_WRITE, &k) ? "refused" : "GOT");
  say("the browser's process %s; ", OpenProcess(PROCESS_QUERY_LIMITED_INFORMATION, 0, browser) ? "GOT" : "refused"); HMODULE u = LoadLibraryExA("user32.dll", 0, LOAD_LIBRARY_SEARCH_SYSTEM32); say("windows %s; ", u ? "GOT" : "refused");
  STARTUPINFOA s = { sizeof s }; PROCESS_INFORMATION p; char c[] = "C:\\Windows\\System32\\cmd.exe /c exit"; say("another program %s; ", CreateProcessA(0, c, 0, 0, 0, 0, 0, 0, &s, &p) ? "GOT" : "refused");
  WSADATA d; int ws = WSAStartup(0x202, &d); SOCKET so = ws ? INVALID_SOCKET : socket(AF_INET, SOCK_STREAM, 0); struct sockaddr_in a = { 0 }; a.sin_family = AF_INET; a.sin_port = htons(80); a.sin_addr.s_addr = htonl(0x01010101); say("the network %s (%d); ", so != INVALID_SOCKET && !connect(so, (void *)&a, sizeof a) ? "GOT" : "refused", ws ? ws : WSAGetLastError());
}
int main(int n, char **a) {
  if (n > 1) {
    char how = a[1][0]; static WCHAR file[MAX_PATH]; if (n > 2) MultiByteToWideChar(CP_ACP, 0, a[2], -1, file, MAX_PATH); DWORD browser = n > 3 ? strtoul(a[3], 0, 10) : 0;
    if (how == 'p' || how == 'q') { PROCESS_MITIGATION_DYNAMIC_CODE_POLICY y = { 0 }; y.ProhibitDynamicCode = 1; y.AllowThreadOptOut = how == 'q'; if (a[1][1] == 'w') work(); say("puts the lock on: %s ", SetProcessMitigationPolicy(ProcessDynamicCodePolicy, &y, sizeof y) ? "yes;" : "NO;"); DWORD q; WriteFile(GetStdHandle(STD_OUTPUT_HANDLE), says, (DWORD)strlen(says), &q, 0); says[0] = 0; }
    work(); HANDLE t = CreateThread(0, 0, threads, 0, 0, 0); DWORD code = 0; WaitForSingleObject(t, 5000); GetExitCodeThread(t, &code); if (code != 5) say("no thread %lu ", code); say("works; "); if (a[1][1] == 't' || a[1][2 * !!a[1][1]] == 't') tries(file, browser);
    DWORD q; WriteFile(GetStdHandle(STD_OUTPUT_HANDLE), says, (DWORD)strlen(says), &q, 0); ExitProcess(7);
  }
  GetModuleFileNameA(0, me, MAX_PATH); GetTempPathW(MAX_PATH, kept); wcscat(kept, L"cage-kept.txt"); HANDLE f = CreateFileW(kept, GENERIC_WRITE, 0, 0, CREATE_ALWAYS, 0, 0); CloseHandle(f);
  const DWORD64 whole = 0x1111111111111105, code = 1ull << 36, no_code = whole & ~code;
  puts("--- the strict kind"); go("everything as today", whole, 2, 0, "c", 1); go("without the lock on new code", no_code, 2, 0, "c", 1); go("that lock with a way out for threads", no_code | 3 * code, 2, 0, "c", 1); go("only watched", no_code | 2 * code, 2, 0, "c", 1);
  const char *caps[] = { "registryRead", "lpacAppExperience", "lpacAppServices", "lpacClipboard", "lpacCom", "lpacCryptoServices", "lpacDeviceAccess", "lpacEnterprisePolicyChangeNotifications", "lpacIdentityServices", "lpacIME", "lpacInstrumentation", "lpacMedia", "lpacPackageManagerOperation", "lpacPayments", "lpacPnPNotifications", "lpacPrinting", "lpacServicesManagement", "lpacSessionManagement", "lpacWebPlatform", "permissiveLearningMode", "learningModeLogging", 0 }; char every[1500] = "";
  for (int i = 0; caps[i]; i++) { char name[100]; sprintf(name, "and with %s", caps[i]); go(name, no_code, 2, caps[i], "c", 1); if (i < 19) { if (i) strcat(every, ","); strcat(every, caps[i]); } } go("and with all of them", no_code, 2, every, "c", 1); go("and with all of them, and children", no_code, 2, every, "c", 0);
  puts("--- the usual kind"); go("everything as today", whole, 1, 0, "c", 1); go("without the lock on new code", no_code, 1, 0, "c", 1); go("that lock with a way out for threads", no_code | 3 * code, 1, 0, "c", 1); go("it puts that lock on itself", no_code, 1, 0, "p", 1); go("it puts it on once it has worked", no_code, 1, 0, "pw", 1); go("with a way out for threads", no_code, 1, 0, "q", 1); go("with that, once it has worked", no_code, 1, 0, "qw", 1);
  puts("--- what is shut"); go("the strict kind as today", whole, 2, 0, "ct", 1); go("the strict kind without that lock", no_code, 2, 0, "ct", 1); go("the usual kind without that lock", no_code, 1, 0, "ct", 1); go("the usual kind, puts it on itself", no_code, 1, 0, "pwt", 1);
  return 0;
}
