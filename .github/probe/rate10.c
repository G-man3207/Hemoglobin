#include <CoreAudio/CoreAudio.h>
#include <CoreFoundation/CoreFoundation.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
int main(int argc, char **argv) {
  AudioObjectID all[32]; UInt32 size = sizeof all; AudioObjectPropertyAddress a = { kAudioHardwarePropertyDevices, kAudioObjectPropertyScopeGlobal, 0 };
  if (argc < 3 || AudioObjectGetPropertyData(kAudioObjectSystemObject, &a, 0, 0, &size, all)) return 1;
  for (UInt32 i = 0; i < size / 4; i++) {
    CFStringRef s = 0; UInt32 m = sizeof s, eight = 8; char name[256] = ""; a.mSelector = kAudioObjectPropertyName;
    if (!AudioObjectGetPropertyData(all[i], &a, 0, 0, &m, &s) && s) CFStringGetCString(s, name, sizeof name, kCFStringEncodingUTF8);
    if (!strstr(name, argv[1])) continue;
    Float64 r = atof(argv[2]); a.mSelector = kAudioDevicePropertyNominalSampleRate; OSStatus e = AudioObjectSetPropertyData(all[i], &a, 0, 0, sizeof r, &r); usleep(700000); AudioObjectGetPropertyData(all[i], &a, 0, 0, &eight, &r);
    printf("%s: %.0f a second%s\n", name, r, e ? " (it said no)" : ""); return 0;
  }
  printf("no %s here\n", argv[1]); return 1;
}
