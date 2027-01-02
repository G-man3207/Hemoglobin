#include <CoreAudio/CoreAudio.h>
#include <CoreFoundation/CoreFoundation.h>
#include <math.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
static double sum; static long n, turns; static float last; static double rate = 48000;
static OSStatus io(AudioObjectID d, const AudioTimeStamp *now, const AudioBufferList *in, const AudioTimeStamp *t, AudioBufferList *out, const AudioTimeStamp *o, void *c) {
  if (!in->mNumberBuffers) return 0;
  const float *x = in->mBuffers[0].mData; UInt32 ch = in->mBuffers[0].mNumberChannels ? in->mBuffers[0].mNumberChannels : 1, k = in->mBuffers[0].mDataByteSize / 4 / ch;
  for (UInt32 i = 0; i < k; i++) { float v = x[i * ch]; sum += v * v; if ((v > 0) != (last > 0)) turns++; last = v; n++; }
  return 0;
}
int main(int argc, char **argv) {
  AudioObjectID all[32], it = 0; UInt32 size = sizeof all;
  AudioObjectPropertyAddress a = { kAudioHardwarePropertyDevices, kAudioObjectPropertyScopeGlobal, 0 };
  if (AudioObjectGetPropertyData(kAudioObjectSystemObject, &a, 0, 0, &size, all)) return 1;
  for (UInt32 i = 0; i < size / 4; i++) {
    CFStringRef s = 0; UInt32 m = sizeof s, eight = 8; char name[256] = "";
    a.mSelector = kAudioObjectPropertyName;
    if (!AudioObjectGetPropertyData(all[i], &a, 0, 0, &m, &s) && s) CFStringGetCString(s, name, sizeof name, kCFStringEncodingUTF8);
    if (strstr(name, argv[1])) { it = all[i]; a.mSelector = kAudioDevicePropertyNominalSampleRate; AudioObjectGetPropertyData(it, &a, 0, 0, &eight, &rate); }
  }
  if (!it) { printf("  no %s here\n", argv[1]); return 1; }
  AudioDeviceIOProcID p; OSStatus e = AudioDeviceCreateIOProcID(it, io, 0, &p); if (!e) e = AudioDeviceStart(it, p);
  if (e) { printf("  can't hear: %d\n", (int)e); return 1; }
  printf(" ");
  for (int i = 0; i < atof(argv[2]) * 4; i++) {
    sum = n = turns = 0; usleep(250000);
    double level = n ? 10 * log10(sum / n + 1e-12) : 0;
    if (!n) printf(" gone"); else if (level < -90) printf(" -"); else printf(" %.0f/%.0f", turns / 2.0 / (n / rate), level);
    fflush(stdout);
  }
  printf("  (Hz/dB, each a quarter of a second)\n"); return 0;
}
