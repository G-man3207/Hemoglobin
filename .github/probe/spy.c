// spy.dll writes down what windows hear at a sign-out (0x11 the question, 0x16 the end) and what they answer, in all programs of the session. spyhost.exe (/DHOST) puts it there, and writes down when our processes and Edge's begin and end, until it is the last one.
#include <windows.h>
#include <stdio.h>
#include <string.h>
static void line(const char *text) {
    char all[1200]; SYSTEMTIME t; DWORD n; HANDLE f = CreateFileA("C:\\remote\\out\\spy.txt", FILE_APPEND_DATA, FILE_SHARE_READ | FILE_SHARE_WRITE, 0, OPEN_ALWAYS, 0, 0);
    if (f == INVALID_HANDLE_VALUE) return;
    GetLocalTime(&t); n = (DWORD)_snprintf(all, sizeof all - 1, "%02d:%02d:%02d.%03d %s\r\n", t.wHour, t.wMinute, t.wSecond, t.wMilliseconds, text); WriteFile(f, all, n, &n, 0); CloseHandle(f);
}
#ifndef HOST
static void say(const char *what, HWND w, UINT m, WPARAM a, LPARAM b, LRESULT r) {
    char text[700], kind[100] = "", path[MAX_PATH] = "", *name; GetClassNameA(w, kind, sizeof kind); GetModuleFileNameA(0, path, sizeof path); name = strrchr(path, '\\');
    _snprintf(text, sizeof text - 1, "%s 0x%x %llx %llx = %lld in %s %lu, thread %lu, window %llx (%s)", what, m, (unsigned long long)a, (unsigned long long)b, (long long)r, name ? name + 1 : path, GetCurrentProcessId(), GetCurrentThreadId(), (unsigned long long)(size_t)w, kind); text[sizeof text - 1] = 0; line(text);
}
__declspec(dllexport) LRESULT CALLBACK Before(int code, WPARAM a, LPARAM b) { if (code == HC_ACTION) { CWPSTRUCT *m = (CWPSTRUCT *)b; if (m->message == 0x11 || m->message == 0x16) say("hears", m->hwnd, m->message, m->wParam, m->lParam, 0); } return CallNextHookEx(0, code, a, b); }
__declspec(dllexport) LRESULT CALLBACK After(int code, WPARAM a, LPARAM b) { if (code == HC_ACTION) { CWPRETSTRUCT *m = (CWPRETSTRUCT *)b; if (m->message == 0x11 || m->message == 0x16) say("answers", m->hwnd, m->message, m->wParam, m->lParam, m->lResult); } return CallNextHookEx(0, code, a, b); }
#else
#include <tlhelp32.h>
typedef LONG (NTAPI *Ask)(HANDLE, int, void *, ULONG, ULONG *);
typedef struct { USHORT length, most; WCHAR *text; } Words;
static struct { DWORD id; HANDLE h; char what[200]; } all[400]; static int many;
int WINAPI WinMain(HINSTANCE i, HINSTANCE j, LPSTR k, int l) {
    HMODULE d = LoadLibraryA("C:\\remote\\spy.dll"); Ask ask = (Ask)(void *)GetProcAddress(GetModuleHandleA("ntdll.dll"), "NtQueryInformationProcess"); DWORD mine = 0, session = 0; int turn = 0; char text[600]; MSG m;
    ProcessIdToSessionId(GetCurrentProcessId(), &mine); SetProcessShutdownParameters(0x100, 1);
    _snprintf(text, sizeof text, "=== the spy is here: %d %d", SetWindowsHookExA(WH_CALLWNDPROC, (HOOKPROC)GetProcAddress(d, "Before"), d, 0) != 0, SetWindowsHookExA(WH_CALLWNDPROCRET, (HOOKPROC)GetProcAddress(d, "After"), d, 0) != 0); line(text);
    for (;; turn++) {
        while (PeekMessageA(&m, 0, 0, 0, PM_REMOVE)) DispatchMessageA(&m);
        if (turn % 20 == 0) {
            HANDLE s = CreateToolhelp32Snapshot(TH32CS_SNAPPROCESS, 0); PROCESSENTRY32W p; p.dwSize = sizeof p;
            if (Process32FirstW(s, &p)) do {
                int n, known = 0; if (_wcsicmp(p.szExeFile, L"hemo.exe") && _wcsicmp(p.szExeFile, L"Hemoglobin.exe") && _wcsicmp(p.szExeFile, L"msedge.exe")) continue;
                for (n = 0; n < many; n++) if (all[n].id == p.th32ProcessID) known = 1;
                if (known || many == 400 || !ProcessIdToSessionId(p.th32ProcessID, &session) || session != mine) continue;
                all[many].id = p.th32ProcessID; all[many].h = OpenProcess(SYNCHRONIZE | PROCESS_QUERY_LIMITED_INFORMATION, 0, p.th32ProcessID);
                { static BYTE room[70000]; ULONG got = 0; DWORD level = 0; int at = 0, x; Words *w = (Words *)room; memset(room, 0, sizeof room); if (all[many].h && ask(all[many].h, 60, room, sizeof room - 2, &got) == 0 && w->text) for (x = 0; x < w->length / 2 && at < 150; x++) all[many].what[at++] = (char)w->text[x]; }
                _snprintf(text, sizeof text - 1, "begins %lu of %lu: %s%s", p.th32ProcessID, p.th32ParentProcessID, all[many].what, all[many].h ? "" : " (closed to us)"); if (_wcsicmp(p.szExeFile, L"msedge.exe")) line(text); many++;
            } while (Process32NextW(s, &p));
            CloseHandle(s);
        }
        for (l = 0; l < many; l++) if (all[l].h && WaitForSingleObject(all[l].h, 0) == 0) { DWORD code = 0; GetExitCodeProcess(all[l].h, &code); _snprintf(text, sizeof text - 1, "ends %lu with 0x%lx: %s", all[l].id, code, all[l].what); line(text); CloseHandle(all[l].h); all[l].h = 0; }
        Sleep(10);
    }
}
#endif
