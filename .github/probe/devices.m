#import <AVFoundation/AVFoundation.h>
#include <dlfcn.h>
int main(void) { @autoreleasepool {
  for (AVMediaType kind in @[AVMediaTypeVideo, AVMediaTypeAudio]) {
    printf("%s: may we? %ld, the usual one: %s\n", kind.UTF8String, (long)[AVCaptureDevice authorizationStatusForMediaType:kind], [AVCaptureDevice defaultDeviceWithMediaType:kind].localizedName.UTF8String ?: "none");
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
    for (AVCaptureDevice *d in [AVCaptureDevice devicesWithMediaType:kind]) {
      printf("  %s | %s | %s | connected %d suspended %d\n", d.uniqueID.UTF8String, d.localizedName.UTF8String, d.deviceType.UTF8String, d.isConnected, d.isSuspended);
      for (AVCaptureDeviceFormat *f in d.formats) printf("    %s\n", f.description.UTF8String);
    }
  }
  for (NSString *s in @[AVMediaTypeVideo, AVMediaTypeAudio, AVFormatIDKey, AVSampleRateKey, AVNumberOfChannelsKey, AVLinearPCMBitDepthKey, AVLinearPCMIsFloatKey, AVLinearPCMIsBigEndianKey, AVLinearPCMIsNonInterleaved, (__bridge NSString *)kCVPixelBufferPixelFormatTypeKey, (__bridge NSString *)kCVPixelBufferWidthKey, (__bridge NSString *)kCVImageBufferYCbCrMatrixKey, (__bridge NSString *)kCVImageBufferYCbCrMatrix_ITU_R_709_2]) printf("%s ", s.UTF8String);
  printf("\n");
  const char *names[] = { "CMSampleBufferGetImageBuffer", "CMSampleBufferGetDataBuffer", "CMBlockBufferGetDataLength", "CMBlockBufferCopyDataBytes", "CMVideoFormatDescriptionGetDimensions", "CVPixelBufferLockBaseAddress", "CVPixelBufferGetBaseAddressOfPlane", "CVBufferCopyAttachment", "AVMediaTypeVideo", "responsibility_spawnattrs_setdisclaim", "sandbox_init" };
  for (int i = 0; i < 11; i++) if (!dlsym(RTLD_DEFAULT, names[i])) printf("NOT FOUND: %s\n", names[i]);
  AVCaptureVideoDataOutput *o = [AVCaptureVideoDataOutput new];
  o.videoSettings = @{ (id)kCVPixelBufferPixelFormatTypeKey: @(kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange), (id)kCVPixelBufferWidthKey: @1280, (id)kCVPixelBufferHeightKey: @720 };
  printf("settings for pictures: %s\n", o.videoSettings.description.UTF8String);
  AVCaptureAudioDataOutput *a = [AVCaptureAudioDataOutput new];
  a.audioSettings = @{ AVFormatIDKey: @(kAudioFormatLinearPCM), AVSampleRateKey: @48000ull, AVNumberOfChannelsKey: @1ull, AVLinearPCMBitDepthKey: @16ull, AVLinearPCMIsFloatKey: @0ull, AVLinearPCMIsBigEndianKey: @0ull, AVLinearPCMIsNonInterleaved: @0ull };
  printf("settings for sound: %s\n", a.audioSettings.description.UTF8String);
} return 0; }
