// Which of the locks of a page process this Windows can't live with, for a program made for Intel on a computer with ARM: it starts itself with each of them alone, with all, and with all but one.
#define _WIN32_WINNT 0x0A00
#include <windows.h>
#include <userenv.h>
#include <stdio.h>
#pragma comment(lib, "userenv.lib")
#pragma comment(lib, "advapi32.lib")
static const struct { int bit; const char *what; } all[] = { { 0, "data is no code" }, { 2, "SEHOP" }, { 8, "libraries anywhere" }, { 12, "a broken heap ends it" }, { 16, "memory from the bottom" }, { 20, "with much of chance" }, { 24, "a wrong handle ends it" }, { 28, "no graphics half of the kernel" }, { 32, "no libraries that want to be everywhere" }, { 36, "no new or changed code" }, { 40, "calls only to where calls may go" }, { 44, "only libraries of Microsoft" }, { 48, "no fonts" }, { 52, "none from the network" }, { 56, "none from who has less rights" }, { 60, "those of the system first" } };
#define COUNT (sizeof all / sizeof *all)
static char me[MAX_PATH];
// how: 0 as a usual process, 1 in an AppContainer, 2 in one of the less privileged kind, 3 that and no child processes
static void go(const char *name, DWORD64 policies, int how, const char *child) {
  SIZE_T size = 0; InitializeProcThreadAttributeList(0, 5, 0, &size); LPPROC_THREAD_ATTRIBUTE_LIST list = malloc(size); InitializeProcThreadAttributeList(list, 5, 0, &size);
  if (policies) UpdateProcThreadAttribute(list, 0, 0x20007, &policies, 8, 0, 0);
  SECURITY_CAPABILITIES box = { 0 }; WCHAR id[64]; swprintf(id, 64, L"locks-%lu-%lu", GetCurrentProcessId(), GetTickCount()); DWORD one = 1; HRESULT made = 0;
  if (how) { made = CreateAppContainerProfile(id, id, id, 0, 0, &box.AppContainerSid); UpdateProcThreadAttribute(list, 0, 0x20009, &box, sizeof box, 0, 0); if (how > 1) UpdateProcThreadAttribute(list, 0, 0x2000F, &one, 4, 0, 0); if (how > 2) UpdateProcThreadAttribute(list, 0, 0x2000E, &one, 4, 0, 0); }
  SECURITY_ATTRIBUTES passes = { sizeof passes, 0, 1 }; HANDLE in, out; CreatePipe(&in, &out, &passes, 0); SetHandleInformation(in, HANDLE_FLAG_INHERIT, 0);
  STARTUPINFOEXA s = { { sizeof s } }; s.StartupInfo.dwFlags = STARTF_USESTDHANDLES; s.StartupInfo.hStdOutput = s.StartupInfo.hStdError = out; s.lpAttributeList = list; PROCESS_INFORMATION p = { 0 }; char line[600]; sprintf(line, "\"%s\" %s", me, child);
  BOOL ok = CreateProcessA(me, line, 0, 0, TRUE, EXTENDED_STARTUPINFO_PRESENT | CREATE_NO_WINDOW, 0, "C:\\Windows", &s.StartupInfo, &p); DWORD error = GetLastError(); CloseHandle(out);
  char said[200] = ""; DWORD got = 0, code = 0; if (ok) { if (WaitForSingleObject(p.hProcess, 4000)) TerminateProcess(p.hProcess, 99); GetExitCodeProcess(p.hProcess, &code); DWORD n; while (got < 190 && ReadFile(in, said + got, 190 - got, &n, 0) && n) got += n; said[got] = 0; CloseHandle(p.hProcess); CloseHandle(p.hThread); }
  if (ok) printf("  %-46s %s, ended with %08lx, said '%s'\n", name, code == 7 ? "RIGHT" : "WRONG", code, said); else printf("  %-46s WRONG, never began: %lu\n", name, error); fflush(stdout); CloseHandle(in); if (how) DeleteAppContainerProfile(id);
}
int main(int n, char **a) {
  if (n > 1) { DWORD w; WriteFile(GetStdHandle(STD_OUTPUT_HANDLE), "alive", 5, &w, 0); volatile double x = 1; for (int i = 0; i < 1000000; i++) x = x * 1.0000001 + 1; if (a[1][0] == 's') Sleep(300); ExitProcess(7); }
  GetModuleFileNameA(0, me, MAX_PATH); USHORT process, machine; IsWow64Process2(GetCurrentProcess(), &process, &machine); SYSTEM_INFO i; GetNativeSystemInfo(&i); printf("the machine is %04x, this program was made for %s\n", machine, sizeof(void *) == 8 ?
#ifdef _M_ARM64
    "ARM" :
#else
    "Intel" :
#endif
    "32 bits");
  const DWORD64 whole = 0x1111111111111105; go("nothing", 0, 0, "c"); go("a container", 0, 1, "c"); go("a container with less", 0, 2, "c"); go("that and no children", 0, 3, "c"); go("all policies, no container", whole, 0, "c"); go("everything", whole, 3, "c");
  for (int k = 0; k < COUNT; k++) { char name[80]; sprintf(name, "only: %s", all[k].what); go(name, 1ull << all[k].bit, 0, "c"); }
  for (int k = 0; k < COUNT; k++) { char name[80]; sprintf(name, "all but: %s", all[k].what); go(name, whole & ~(1ull << all[k].bit), 3, "c"); }
  return 0;
}
