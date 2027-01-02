#import <Foundation/Foundation.h>
int main(int c, char **v) {
  @autoreleasepool {
    setvbuf(stdout, NULL, _IONBF, 0);
    NSURL *folder = [NSURL fileURLWithPath:[@"~/Downloads" stringByExpandingTildeInPath]];
    __block NSProgress *last = nil;
    id me = [NSProgress addSubscriberForFileURL:folder withPublishingHandler:^NSProgressUnpublishingHandler(NSProgress *p) {
      last = p;
      printf("    said to the Finder: %s, %s, %s, it can%s be stopped there\n", [p.fileURL.lastPathComponent UTF8String] ?: "no file", [p.kind UTF8String] ?: "no kind", [p.fileOperationKind UTF8String] ?: "no operation", p.cancellable ? "" : "not");
      return ^{ printf("    and taken back at %lld of %lld\n", p.completedUnitCount, p.totalUnitCount); last = nil; };
    }];
    for (int i = 0; i < atoi(v[1]); i += 5) {
      [[NSRunLoop currentRunLoop] runUntilDate:[NSDate dateWithTimeIntervalSinceNow:5]];
      if (last && i % 15 == 0) printf("    %lld of %lld, %s\n", last.completedUnitCount, last.totalUnitCount, [last.localizedAdditionalDescription UTF8String] ?: "");
    }
    [NSProgress removeSubscriber:me];
  }
}
