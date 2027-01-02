#include <ApplicationServices/ApplicationServices.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
static void key(CGKeyCode code, const UniChar *u, int n) { for (int down = 1; down >= 0; down--) { CGEventRef e = CGEventCreateKeyboardEvent(NULL, code, down); CGEventSetFlags(e, 0); if (n) CGEventKeyboardSetUnicodeString(e, n, u); CGEventPost(kCGHIDEventTap, e); CFRelease(e); usleep(3000); } }
int main(int c, char **v) {
    int i = 1; if (c > 3 && !strcmp(v[1], "back")) { for (int k = atoi(v[2]); k > 0; k--) key(51, NULL, 0); i = 3; }
    int chunk = atoi(v[i]); CFStringRef s = CFStringCreateWithCString(NULL, v[i + 1], kCFStringEncodingUTF8); CFIndex n = CFStringGetLength(s); UniChar *u = malloc(n * 2 + 2); CFStringGetCharacters(s, CFRangeMake(0, n), u);
    for (CFIndex at = 0; at < n;) { int k = chunk < n - at ? chunk : (int)(n - at); if (k > 0 && at + k < n && u[at + k - 1] >= 0xD800 && u[at + k - 1] < 0xDC00) k++; key(0, u + at, k); at += k; usleep(4000); }
    return 0; }
