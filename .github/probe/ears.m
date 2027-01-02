#import <AVFoundation/AVFoundation.h>
#import <AppKit/AppKit.h>
#include <AudioToolbox/AudioToolbox.h>
#include <CoreAudio/CoreAudio.h>
#include <spawn.h>
#include <sys/wait.h>
#include <time.h>
extern char **environ; extern int responsibility_spawnattrs_setdisclaim(posix_spawnattr_t *a, int on);
static double now(void) { return clock_gettime_nsec_np(CLOCK_UPTIME_RAW) / 1e6; }
static void say(const char *what, ...) { const char *path = getenv("EARS_SAY"); FILE *f = fopen(path ? path : "/tmp/ears.said", "a"); if (!f) return; fprintf(f, "%.0f ", now()); va_list a; va_start(a, what); vfprintf(f, what, a); va_end(a); fputc('\n', f); fclose(f); }
static long at; static double sum; static long count, blocks;
static void more(void *c, AudioQueueRef q, AudioQueueBufferRef b) { short *x = b->mAudioData; for (int i = 0; i < 960; i++, at++) x[2 * i] = x[2 * i + 1] = (short)(9000 * sin(2 * M_PI * 600 * at / 48000)); b->mAudioDataByteSize = 3840; AudioQueueEnqueueBuffer(q, b, 0, 0); }
@interface Ear : NSObject <AVCaptureAudioDataOutputSampleBufferDelegate> @end
@implementation Ear
- (void)captureOutput:(AVCaptureOutput *)o didOutputSampleBuffer:(CMSampleBufferRef)s fromConnection:(AVCaptureConnection *)c {
  if (!blocks++) say("the first of it is here"); CMBlockBufferRef b = CMSampleBufferGetDataBuffer(s); size_t n = 0; char *p = 0; if (CMBlockBufferGetDataPointer(b, 0, 0, &n, &p)) return;
  for (size_t i = 0; i + 1 < n; i += 2) { double v = *(short *)(p + i); sum += v * v; count++; }
}
@end
int main(int argc, char **argv) { @autoreleasepool {
  NSString *mode = argc > 1 ? @(argv[1]) : @"plays"; int seconds = argc > 2 ? atoi(argv[2]) : 10;
  say("%s begins, bundle %s", argv[1], NSBundle.mainBundle.bundleIdentifier.UTF8String ?: "none");
  if ([mode isEqual:@"starts"] || [mode isEqual:@"alone"]) {
    posix_spawnattr_t a; posix_spawnattr_init(&a); int e = [mode isEqual:@"alone"] ? responsibility_spawnattrs_setdisclaim(&a, 1) : 0; pid_t p; NSString *path = @(argv[2]);
    if (![path hasPrefix:@"/"]) path = [NSBundle.mainBundle.bundlePath stringByAppendingPathComponent:path];
    say("starts %s", path.UTF8String); char *old = argv[2]; argv[2] = (char *)path.UTF8String; int r = posix_spawn(&p, argv[2], 0, &a, argv + 2, environ); argv[2] = old; if (e || r) { say("disclaim %d, spawn %d", e, r); return 1; } int s; waitpid(p, &s, 0); say("it ended with %d", s); return 0;
  }
  if ([mode isEqual:@"opens"]) {
    NSMutableArray *words = [NSMutableArray new]; for (int i = 3; i < argc; i++) [words addObject:@(argv[i])]; NSWorkspaceOpenConfiguration *how = NSWorkspaceOpenConfiguration.configuration; how.arguments = words; how.activates = NO; how.addsToRecentItems = NO; how.createsNewApplicationInstance = YES;
    how.environment = NSProcessInfo.processInfo.environment; NSString *path = @(argv[2]); if (![path hasPrefix:@"/"]) path = [NSBundle.mainBundle.bundlePath stringByAppendingPathComponent:path]; say("opens %s", path.UTF8String); __block BOOL done = NO;
    [NSWorkspace.sharedWorkspace openApplicationAtURL:[NSURL fileURLWithPath:path] configuration:how completionHandler:^(NSRunningApplication *app, NSError *e) { say("opened %d %s", app.processIdentifier, e.localizedDescription.UTF8String ?: ""); done = YES; }];
    while (!done) [NSRunLoop.currentRunLoop runUntilDate:[NSDate dateWithTimeIntervalSinceNow:0.05]]; sleep(seconds ? 30 : 0); return 0;
  }
  if ([mode isEqual:@"hears"]) {
    AVAuthorizationStatus s = [AVCaptureDevice authorizationStatusForMediaType:AVMediaTypeAudio]; say("macOS says %ld at first", (long)s); __block BOOL may = s == AVAuthorizationStatusAuthorized, said = s != AVAuthorizationStatusNotDetermined;
    if (!said) [AVCaptureDevice requestAccessForMediaType:AVMediaTypeAudio completionHandler:^(BOOL yes) { may = yes; said = YES; say("the user says %d", yes); }];
    while (!said) [NSRunLoop.currentRunLoop runUntilDate:[NSDate dateWithTimeIntervalSinceNow:0.02]]; if (!may) return 1;
    AVCaptureSession *session = [AVCaptureSession new]; AVCaptureDevice *d = [AVCaptureDevice defaultDeviceWithMediaType:AVMediaTypeAudio]; NSError *e; AVCaptureDeviceInput *in = d ? [AVCaptureDeviceInput deviceInputWithDevice:d error:&e] : nil; if (!in) { say("no device: %s", e.localizedDescription.UTF8String ?: "none"); return 1; }
    AVCaptureAudioDataOutput *out = [AVCaptureAudioDataOutput new]; Ear *ear = [Ear new]; [session addInput:in]; [session addOutput:out]; out.audioSettings = @{ AVFormatIDKey: @(kAudioFormatLinearPCM), AVSampleRateKey: @48000, AVNumberOfChannelsKey: @1, AVLinearPCMBitDepthKey: @16, AVLinearPCMIsFloatKey: @NO, AVLinearPCMIsBigEndianKey: @NO, AVLinearPCMIsNonInterleaved: @NO };
    [out setSampleBufferDelegate:ear queue:dispatch_queue_create("ears", 0)]; [session startRunning]; say("listens to %s", d.localizedName.UTF8String);
    for (int i = 0; i < seconds * 2; i++) { sum = count = 0; usleep(500000); say("heard %ld, %.0f dB", count, count ? 10 * log10(sum / count / 32768 / 32768 + 1e-12) : 0); } return 0;
  }
  if ([mode isEqual:@"engine"]) {
    AVAudioEngine *e = [AVAudioEngine new]; AVAudioPlayerNode *n = [AVAudioPlayerNode new]; NSError *w = nil; AVAudioFile *f = [[AVAudioFile alloc] initForReading:[NSURL fileURLWithPath:@"/tmp/hum.wav"] error:&w]; [e attachNode:n]; [e connect:n to:e.mainMixerNode format:f.processingFormat];
    [n scheduleFile:f atTime:nil completionHandler:nil]; BOOL ok = [e startAndReturnError:&w]; [n play]; say("engine: %d %s", ok, w.localizedDescription.UTF8String ?: ""); sleep(seconds); return 0;
  }
  if ([mode isEqual:@"player"]) { NSError *w = nil; AVAudioPlayer *p = [[AVAudioPlayer alloc] initWithContentsOfURL:[NSURL fileURLWithPath:@"/tmp/hum.wav"] error:&w]; BOOL ok = [p play]; say("player: %d %s", ok, w.localizedDescription.UTF8String ?: ""); [NSRunLoop.currentRunLoop runUntilDate:[NSDate dateWithTimeIntervalSinceNow:seconds]]; return 0; }
  if ([mode isEqual:@"renderer"]) {
    AVSampleBufferAudioRenderer *r = [AVSampleBufferAudioRenderer new]; AVSampleBufferRenderSynchronizer *s = [AVSampleBufferRenderSynchronizer new]; [s addRenderer:r]; AudioStreamBasicDescription h = { 48000, kAudioFormatLinearPCM, 12, 4, 1, 4, 2, 16, 0 }; CMAudioFormatDescriptionRef d; CMAudioFormatDescriptionCreate(0, &h, 0, 0, 0, 0, 0, &d); __block long done = 0;
    [r requestMediaDataWhenReadyOnQueue:dispatch_queue_create("r", 0) usingBlock:^{ while (r.readyForMoreMediaData && done < 48000L * 20) { size_t n = 4800 * 4; short *x = malloc(n); for (int i = 0; i < 4800; i++, at++) x[2 * i] = x[2 * i + 1] = (short)(9000 * sin(2 * M_PI * 600 * at / 48000));
      CMBlockBufferRef b; CMBlockBufferCreateWithMemoryBlock(0, x, n, kCFAllocatorMalloc, 0, 0, n, 0, &b); CMSampleBufferRef one; CMAudioSampleBufferCreateReadyWithPacketDescriptions(0, b, d, 4800, CMTimeMake(done, 48000), 0, &one); [r enqueueSampleBuffer:one]; CFRelease(one); CFRelease(b); done += 4800; } }];
    [s setRate:1 time:kCMTimeZero]; say("renderer"); [NSRunLoop.currentRunLoop runUntilDate:[NSDate dateWithTimeIntervalSinceNow:seconds]]; return 0;
  }
  if ([mode isEqual:@"part"]) {
    AudioObjectID device = 0, made = 0; UInt32 size = 4; AudioObjectPropertyAddress a = { kAudioHardwarePropertyDefaultOutputDevice, kAudioObjectPropertyScopeGlobal, 0 }; AudioObjectGetPropertyData(kAudioObjectSystemObject, &a, 0, 0, &size, &device); CFStringRef uid = 0; size = sizeof uid; a.mSelector = kAudioDevicePropertyDeviceUID; AudioObjectGetPropertyData(device, &a, 0, 0, &size, &uid);
    NSDictionary *d = @{ @kAudioAggregateDeviceUIDKey: [NSString stringWithFormat:@"try.%d", getpid()], @kAudioAggregateDeviceNameKey: @"Only outputs", @kAudioAggregateDeviceIsPrivateKey: @1, @kAudioAggregateDeviceMainSubDeviceKey: (__bridge id)uid, @kAudioAggregateDeviceSubDeviceListKey: @[ @{ @kAudioSubDeviceUIDKey: (__bridge id)uid, @kAudioSubDeviceInputChannelsKey: @0, @kAudioSubDeviceOutputChannelsKey: @2 } ] };
    OSStatus r = AudioHardwareCreateAggregateDevice((__bridge CFDictionaryRef)d, &made); usleep(300000); UInt32 in = 0, out = 0; AudioObjectPropertyAddress x = { kAudioDevicePropertyStreams, kAudioObjectPropertyScopeInput, 0 }; AudioObjectGetPropertyDataSize(made, &x, 0, 0, &in); x.mScope = kAudioObjectPropertyScopeOutput; AudioObjectGetPropertyDataSize(made, &x, 0, 0, &out);
    say("made: %d, device %u, hears by %u streams, plays by %u", (int)r, made, in / 4, out / 4); AudioStreamBasicDescription h = { 48000, kAudioFormatLinearPCM, 12, 4, 1, 4, 2, 16, 0 }; AudioQueueRef q; OSStatus e = AudioQueueNewOutput(&h, more, 0, 0, 0, 0, &q); CFStringRef name = (__bridge_retained CFStringRef)[NSString stringWithFormat:@"try.%d", getpid()];
    OSStatus s = AudioQueueSetProperty(q, kAudioQueueProperty_CurrentDevice, &name, sizeof name); for (int i = 0; i < 4 && !e; i++) { AudioQueueBufferRef b; AudioQueueAllocateBuffer(q, 3840, &b); more(0, q, b); } if (!e) e = AudioQueueStart(q, 0); say("set: %d, plays: %d", (int)s, (int)e); sleep(seconds); AudioHardwareDestroyAggregateDevice(made); return 0;
  }
  AudioStreamBasicDescription how = { 48000, kAudioFormatLinearPCM, 12, 4, 1, 4, 2, 16, 0 }; AudioQueueRef q; OSStatus e = AudioQueueNewOutput(&how, more, 0, 0, 0, 0, &q); for (int i = 0; i < 4 && !e; i++) { AudioQueueBufferRef b; AudioQueueAllocateBuffer(q, 3840, &b); more(0, q, b); }
  if (!e) e = AudioQueueStart(q, 0); say("plays: %d", (int)e); sleep(seconds); return 0;
} }
