#import <Foundation/Foundation.h>
extern int sandbox_init(const char *, uint64_t, char **);
int main(int c, char **v) { @autoreleasepool {
  if (!strcmp(v[1], "lock")) {
    NSString *r = [NSString stringWithContentsOfFile:@"/tmp/lock.sb" encoding:4 error:nil]; r = [[r stringByReplacingOccurrencesOfString:@"HOME" withString:NSHomeDirectory()] stringByReplacingOccurrencesOfString:@"\"APP\"" withString:@"\"/tmp\""];
    char *why = NULL; int e = sandbox_init(r.UTF8String, 0, &why); printf("  locked in: %d %s\n", e, why ?: "");
  }
  NSProgress *p = [[NSProgress alloc] initWithParent:nil userInfo:nil]; int n = atoi(v[3]) * 4;
  p.kind = NSProgressKindFile; p.fileOperationKind = NSProgressFileOperationKindDownloading; p.fileURL = [NSURL fileURLWithPath:@(v[2])]; p.totalUnitCount = n * 1000; p.cancellable = NO; p.pausable = NO;
  [p publish]; printf("  published by %s\n", v[1]); fflush(stdout);
  for (int i = 1; i <= n; i++) { [[NSRunLoop currentRunLoop] runUntilDate:[NSDate dateWithTimeIntervalSinceNow:0.25]]; p.completedUnitCount = i * 1000; }
  [p unpublish]; printf("  and taken back\n");
} }
