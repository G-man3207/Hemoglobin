#include <CoreAudio/CoreAudio.h>
#include <CoreFoundation/CoreFoundation.h>
#include <stdio.h>
#include <string.h>
static AudioObjectPropertyAddress at(UInt32 what, UInt32 scope) { return (AudioObjectPropertyAddress){ what, scope, 0 }; }
static UInt32 streams(AudioObjectID d, UInt32 scope) { AudioObjectPropertyAddress a = at(kAudioDevicePropertyStreams, scope); UInt32 n = 0; AudioObjectGetPropertyDataSize(d, &a, 0, 0, &n); return n / 4; }
int main(int argc, char **argv) {
  AudioObjectID all[32], usual[2] = { 0, 0 };
  UInt32 size = sizeof all, four = 4, kinds[2] = { kAudioHardwarePropertyDefaultOutputDevice, kAudioHardwarePropertyDefaultInputDevice };
  AudioObjectPropertyAddress a = at(kAudioHardwarePropertyDevices, kAudioObjectPropertyScopeGlobal);
  if (AudioObjectGetPropertyData(kAudioObjectSystemObject, &a, 0, 0, &size, all)) { printf("no devices\n"); return 1; }
  for (UInt32 i = 0; i < size / 4; i++) {
    CFStringRef s = 0; UInt32 n = sizeof s; char name[256] = "?"; Float64 rate = 0; UInt32 eight = 8;
    a = at(kAudioObjectPropertyName, kAudioObjectPropertyScopeGlobal);
    if (!AudioObjectGetPropertyData(all[i], &a, 0, 0, &n, &s) && s) CFStringGetCString(s, name, sizeof name, kCFStringEncodingUTF8);
    a = at(kAudioDevicePropertyNominalSampleRate, kAudioObjectPropertyScopeGlobal); AudioObjectGetPropertyData(all[i], &a, 0, 0, &eight, &rate);
    UInt32 out = streams(all[i], kAudioObjectPropertyScopeOutput), in = streams(all[i], kAudioObjectPropertyScopeInput);
    if (argc > 1 && strstr(name, argv[1])) for (int k = 0; k < 2; k++) if (k ? in : out) { a = at(kinds[k], kAudioObjectPropertyScopeGlobal); AudioObjectSetPropertyData(kAudioObjectSystemObject, &a, 0, 0, 4, &all[i]); }
    printf("  %u %s: plays by %u, hears by %u, %.0f Hz\n", all[i], name, out, in, rate);
  }
  for (int k = 0; k < 2; k++) { a = at(kinds[k], kAudioObjectPropertyScopeGlobal); four = 4; AudioObjectGetPropertyData(kAudioObjectSystemObject, &a, 0, 0, &four, &usual[k]); }
  printf("  the usual ones: %u plays, %u hears\n", usual[0], usual[1]);
  return 0;
}
