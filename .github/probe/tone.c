#include <AudioToolbox/AudioToolbox.h>
#include <CoreAudio/CoreAudio.h>
#include <CoreFoundation/CoreFoundation.h>
#include <math.h>
#include <libgen.h>
#include <spawn.h>
#include <stdlib.h>
#include <stddef.h>
#include <stdio.h>
#include <string.h>
#include <unistd.h>
static long at;
static void fill(short *x, int frames) { for (int i = 0; i < frames; i++, at++) x[2 * i] = x[2 * i + 1] = (short)(9000 * sin(2 * M_PI * 600 * at / 48000)); }
static void more(void *c, AudioQueueRef q, AudioQueueBufferRef b) { b->mAudioDataByteSize = 3840; fill(b->mAudioData, 960); AudioQueueEnqueueBuffer(q, b, 0, 0); }
static OSStatus render(void *c, AudioUnitRenderActionFlags *f, const AudioTimeStamp *t, UInt32 bus, UInt32 n, AudioBufferList *l) { fill(l->mBuffers[0].mData, n); return 0; }
static OSStatus io(AudioObjectID d, const AudioTimeStamp *now, const AudioBufferList *in, const AudioTimeStamp *it, AudioBufferList *out, const AudioTimeStamp *ot, void *c) {
  for (UInt32 b = 0; b < out->mNumberBuffers; b++) { float *x = out->mBuffers[b].mData; UInt32 ch = out->mBuffers[b].mNumberChannels, n = out->mBuffers[b].mDataByteSize / 4 / (ch ? ch : 1); for (UInt32 i = 0; i < n; i++, at++) for (UInt32 k = 0; k < ch; k++) x[i * ch + k] = 0.27f * (float)sin(2 * M_PI * 600 * at / 48000); } return 0; }
static UInt32 ask(AudioObjectID o, UInt32 what, UInt32 scope, void *to, UInt32 size) { AudioObjectPropertyAddress a = { what, scope, 0 }; memset(to, 0, size); return AudioObjectGetPropertyData(o, &a, 0, 0, &size, to); }
extern char **environ; extern int responsibility_spawnattrs_setdisclaim(posix_spawnattr_t *a, int on); static double sum; static long heard;
static void came(void *c, AudioQueueRef q, AudioQueueBufferRef b, const AudioTimeStamp *t, UInt32 n, const AudioStreamPacketDescription *d) { short *x = b->mAudioData; for (UInt32 i = 0; i < b->mAudioDataByteSize / 2; i++) { sum += (double)x[i] * x[i]; heard++; } AudioQueueEnqueueBuffer(q, b, 0, 0); }
static void says(const char *who, const char *text, double x) { char path[99]; snprintf(path, 99, "/tmp/tone.%s", who); FILE *f = fopen(path, "w"); if (f) { fprintf(f, "%s %.1f\n", text, x); fclose(f); } }
int main(int argc, char **argv) {
  const char *mode = argc > 1 ? argv[1] : "queue";
  if (!strcmp(mode, "child") || !strcmp(mode, "both") || !strcmp(mode, "alone")) {
    char path[1024]; snprintf(path, 1024, "%s/helper", dirname(strdup(argv[0]))); char *args[] = { path, argv[2], 0 }; pid_t p; posix_spawnattr_t a; posix_spawnattr_init(&a); if (!strcmp(mode, "alone")) responsibility_spawnattrs_setdisclaim(&a, 1); int r = posix_spawn(&p, path, 0, &a, args, environ); says("spawn", "begun", r); if (strcmp(mode, "both")) { sleep(60); return 0; } mode = "queue";
  }
  if (!strcmp(mode, "hears")) {
    AudioStreamBasicDescription in = { 48000, kAudioFormatLinearPCM, 12, 4, 1, 4, 2, 16, 0 }; AudioQueueRef q; OSStatus r = AudioQueueNewInput(&in, came, 0, 0, 0, 0, &q);
    for (int i = 0; i < 4 && !r; i++) { AudioQueueBufferRef b; AudioQueueAllocateBuffer(q, 3840, &b); AudioQueueEnqueueBuffer(q, b, 0, 0); }
    if (!r) r = AudioQueueStart(q, 0); says("hears", "started", r);
    for (int i = 0; i < 30; i++) { sum = heard = 0; sleep(1); says("hears", heard ? "dB" : "nothing came", heard ? 10 * log10(sum / heard / 32768 / 32768 + 1e-12) : 0); } return 0;
  } AudioStreamBasicDescription how = { 48000, kAudioFormatLinearPCM, 12, 4, 1, 4, 2, 16, 0 }; OSStatus e = 0;
  AudioObjectID device = 0; ask(kAudioObjectSystemObject, kAudioHardwarePropertyDefaultOutputDevice, kAudioObjectPropertyScopeGlobal, &device, 4);
  if (!strcmp(mode, "device") || !strcmp(mode, "deaf")) {
    AudioDeviceIOProcID p; e = AudioDeviceCreateIOProcID(device, io, 0, &p);
    if (!strcmp(mode, "deaf")) {
      AudioObjectPropertyAddress streams = { kAudioDevicePropertyStreams, kAudioObjectPropertyScopeInput, 0 }, use = { kAudioDevicePropertyIOProcStreamUsage, kAudioObjectPropertyScopeInput, 0 }; UInt32 bytes = 0; AudioObjectGetPropertyDataSize(device, &streams, 0, 0, &bytes);
      UInt32 n = bytes / 4, size = offsetof(AudioHardwareIOProcStreamUsage, mStreamIsOn) + 4 * (n ? n : 1); AudioHardwareIOProcStreamUsage *u = calloc(1, size); u->mIOProc = (void *)p; u->mNumberStreams = n; OSStatus r = n ? AudioObjectSetPropertyData(device, &use, 0, 0, size, u) : 0; says("spawn", "streams for hearing switched off", n); says("off", "answer", r);
    }
    if (!e) e = AudioDeviceStart(device, p);
  } else if (!strcmp(mode, "unit") || !strcmp(mode, "hal")) {
    AudioComponentDescription d = { kAudioUnitType_Output, !strcmp(mode, "hal") ? kAudioUnitSubType_HALOutput : kAudioUnitSubType_DefaultOutput, kAudioUnitManufacturer_Apple, 0, 0 }; AudioUnit u; UInt32 off = 0;
    e = AudioComponentInstanceNew(AudioComponentFindNext(0, &d), &u);
    if (!strcmp(mode, "hal")) { AudioUnitSetProperty(u, kAudioOutputUnitProperty_EnableIO, kAudioUnitScope_Input, 1, &off, 4); AudioUnitSetProperty(u, kAudioOutputUnitProperty_CurrentDevice, kAudioUnitScope_Global, 0, &device, 4); }
    AURenderCallbackStruct r = { render, 0 }; AudioUnitSetProperty(u, kAudioUnitProperty_StreamFormat, kAudioUnitScope_Input, 0, &how, sizeof how); AudioUnitSetProperty(u, kAudioUnitProperty_SetRenderCallback, kAudioUnitScope_Input, 0, &r, sizeof r);
    if (!e) e = AudioUnitInitialize(u); if (!e) e = AudioOutputUnitStart(u);
  } else {
    AudioQueueRef q; e = AudioQueueNewOutput(&how, more, 0, 0, 0, 0, &q);
    if (!strcmp(mode, "named")) { CFStringRef name = 0; ask(device, kAudioDevicePropertyDeviceUID, kAudioObjectPropertyScopeGlobal, &name, sizeof name); AudioQueueSetProperty(q, kAudioQueueProperty_CurrentDevice, &name, sizeof name); }
    for (int i = 0; i < 4 && !e; i++) { AudioQueueBufferRef b; AudioQueueAllocateBuffer(q, 3840, &b); more(0, q, b); }
    if (!e) e = AudioQueueStart(q, 0);
    if (!strcmp(mode, "asks")) for (int i = 0; i < 60; i++) { UInt32 a, s, l; double r; ask(device, 'ltnc', 'outp', &a, 4); ask(device, 'stm#', 'outp', &s, 4); ask(s, 'ltnc', 'glob', &l, 4); ask(device, 'nsrt', 'glob', &r, 8); sleep(1); }
  }
  FILE *f = fopen("/tmp/tone.said", "w"); if (f) { fprintf(f, "%s: %d\n", mode, (int)e); fclose(f); }
  sleep(60); return 0;
}
