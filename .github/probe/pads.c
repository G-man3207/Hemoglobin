// Stands in for XInput1_4.dll on a machine without game controllers: it says what lies in the memory "hemo_pads", 20 bytes for each of four: whether it is there, how often it changed, and an XINPUT_GAMEPAD.
#include <windows.h>
#include <string.h>
static const BYTE *all(void) {
    static const BYTE *p;
    if (!p) { HANDLE h = OpenFileMappingA(FILE_MAP_READ, FALSE, "hemo_pads"); if (h) p = (const BYTE *)MapViewOfFile(h, FILE_MAP_READ, 0, 0, 0); }
    return p;
}
DWORD WINAPI XInputGetState(DWORD i, BYTE *to) {
    const BYTE *p = all();
    if (i > 3) return ERROR_BAD_ARGUMENTS;
    if (!p || !p[i * 20]) return ERROR_DEVICE_NOT_CONNECTED;
    memcpy(to, p + i * 20 + 4, 16);
    return ERROR_SUCCESS;
}
DWORD WINAPI XInputSetState(DWORD i, void *v) { const BYTE *p = all(); return i < 4 && p && p[i * 20] ? ERROR_SUCCESS : ERROR_DEVICE_NOT_CONNECTED; }
DWORD WINAPI XInputGetCapabilities(DWORD i, DWORD flags, BYTE *to) {
    const BYTE *p = all();
    if (i > 3 || !p || !p[i * 20]) return ERROR_DEVICE_NOT_CONNECTED;
    memset(to, 0, 20); to[0] = 1; to[1] = 1; memset(to + 4, 0xFF, 12);
    return ERROR_SUCCESS;
}
void WINAPI XInputEnable(BOOL on) {}
DWORD WINAPI XInputGetBatteryInformation(DWORD i, BYTE kind, BYTE *to) { return ERROR_DEVICE_NOT_CONNECTED; }
DWORD WINAPI XInputGetKeystroke(DWORD i, DWORD zero, void *to) { return ERROR_EMPTY; }
DWORD WINAPI XInputGetAudioDeviceIds(DWORD i, void *a, void *b, void *c, void *d) { return ERROR_DEVICE_NOT_CONNECTED; }
