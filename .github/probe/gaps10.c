#include <CoreAudio/CoreAudio.h>
#include <CoreFoundation/CoreFoundation.h>
#include <math.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
static float *x; static long n, most, missed; static double rate = 48000, due = -1;
static OSStatus io(AudioObjectID d, const AudioTimeStamp *now, const AudioBufferList *in, const AudioTimeStamp *t, AudioBufferList *out, const AudioTimeStamp *o, void *c) {
  if (!in->mNumberBuffers) return 0;
  const float *p = in->mBuffers[0].mData; UInt32 ch = in->mBuffers[0].mNumberChannels ? in->mBuffers[0].mNumberChannels : 1, k = in->mBuffers[0].mDataByteSize / 4 / ch;
  if (due >= 0 && fabs(t->mSampleTime - due) > 1) missed++;
  due = t->mSampleTime + k;
  for (UInt32 i = 0; i < k && n < most; i++) x[n++] = p[i * ch];
  return 0;
}
static int order(const void *a, const void *b) { double d = *(double *)a - *(double *)b; return d < 0 ? -1 : d > 0; }
int main(int argc, char **argv) {
  AudioObjectID all[32], it = 0; UInt32 size = sizeof all;
  AudioObjectPropertyAddress a = { kAudioHardwarePropertyDevices, kAudioObjectPropertyScopeGlobal, 0 };
  if (argc < 4 || AudioObjectGetPropertyData(kAudioObjectSystemObject, &a, 0, 0, &size, all)) return 1;
  for (UInt32 i = 0; i < size / 4; i++) {
    CFStringRef s = 0; UInt32 m = sizeof s, eight = 8; char name[256] = "";
    a.mSelector = kAudioObjectPropertyName;
    if (!AudioObjectGetPropertyData(all[i], &a, 0, 0, &m, &s) && s) CFStringGetCString(s, name, sizeof name, kCFStringEncodingUTF8);
    if (strstr(name, argv[1])) { it = all[i]; a.mSelector = kAudioDevicePropertyNominalSampleRate; AudioObjectGetPropertyData(it, &a, 0, 0, &eight, &rate); }
  }
  if (!it) { printf("no %s here\n", argv[1]); return 1; }
  double seconds = atof(argv[2]), hz = atof(argv[3]); most = (long)(rate * (seconds + 1)); x = calloc(most, sizeof *x);
  AudioDeviceIOProcID p; OSStatus e = AudioDeviceCreateIOProcID(it, io, 0, &p); if (!e) e = AudioDeviceStart(it, p);
  if (e) { printf("can't hear: %d\n", (int)e); return 1; }
  usleep(seconds * 1e6); AudioDeviceStop(it, p); usleep(100000);
  if (getenv("KEEP")) { FILE *f = fopen(getenv("KEEP"), "wb"); if (f) { fwrite(x, sizeof *x, n, f); fclose(f); } }
  long w = (long)(rate * 0.005), parts = n / w; if (parts < 20) { printf("heard nothing\n"); return 0; }
  double *level = calloc(parts, 8), *sorted = calloc(parts, 8);
  for (long i = 0; i < parts; i++) { double s = 0; for (long k = 0; k < w; k++) s += x[i * w + k] * x[i * w + k]; sorted[i] = level[i] = sqrt(s / w); }
  qsort(sorted, parts, 8, order); double usual = sorted[parts * 3 / 4]; if (usual < 1e-4) { printf("silent all the time\n"); return 0; }
  long gaps = 0, run = 0, longest = 0, silent = 0; for (long i = 0; i <= parts; i++) { if (i < parts && level[i] < usual * 0.2) { run++; silent++; } else { if (run) { gaps++; if (run > longest) longest = run; } run = 0; } }
  double c = 2 * cos(2 * M_PI * hz / rate), high = usual * sqrt(2); long jumps = 0, last = -1000000; for (long i = 1; i + 1 < n; i++) if (fabs(x[i + 1] - c * x[i] + x[i - 1]) > high * 0.15) { if (i - last > rate * 0.01) jumps++; last = i; }
  long v = (long)(rate * 0.02), blocks = n / v; double *rest = calloc(blocks, 8), *turns = calloc(blocks, 8), was = 0; for (long b = 0; b < blocks; b++) { const float *q = x + b * v; double s1 = 0, s2 = 0, r = 0, t = 2 * M_PI * hz / rate; for (long k = 0; k < v; k++) { s1 += q[k] * sin(t * k); s2 += q[k] * cos(t * k); }
    double phase = atan2(s2, s1), d = phase - was; turns[b] = b ? d - 2 * M_PI * floor(d / (2 * M_PI) + 0.5) : 0; was = phase;
    s1 *= 2.0 / v; s2 *= 2.0 / v; for (long k = 0; k < v; k++) { double d = q[k] - s1 * sin(t * k) - s2 * cos(t * k); r += d * d; } rest[b] = sqrt(r / v); }
  qsort(turns, blocks, 8, order); double heard = hz + turns[blocks / 2] / (2 * M_PI * 0.02);
  qsort(rest, blocks, 8, order); double low = 20 * log10(rest[blocks / 2] / usual + 1e-9), bad = 20 * log10(rest[blocks * 19 / 20] / usual + 1e-9);
  printf("silent %ld times, %ld ms in all, %ld at the most; %ld jumps; noise %.0f dB, in the worst twentieth %.0f; in %.1f s at %.0f Hz and %.0f dB", gaps, silent * 5, longest * 5, jumps, low, bad, n / rate, rate, 20 * log10(usual)); printf("; the tone is at %.1f Hz", heard); if (missed) printf("; THE LISTENER ITSELF MISSED %ld PIECES", missed); printf("\n"); return 0;
}
