#import <Cocoa/Cocoa.h>
#import <CoreText/CoreText.h>
static double across(CTFontRef f, UniChar u) { CGGlyph g = 0; if (!CTFontGetGlyphsForCharacters(f, &u, &g, 1) || !g) return -1; CGSize a; CTFontGetAdvancesForGlyphs(f, kCTFontOrientationHorizontal, &g, &a, 1); return a.width; }
int main(void) { @autoreleasepool {
    NSString *signs = @"↔⇒∀⊄∈∧⌀★☎日あ한汉→✓";
    printf("  signs: %s\n", signs.UTF8String);
    for (NSString *family in @[@"Hiragino Sans", @"Hiragino Kaku Gothic ProN", @"Hiragino Sans GB", @"PingFang SC", @"Apple SD Gothic Neo", @"Apple Symbols", @"Lucida Grande", @"Zapf Dingbats", @"Menlo", @"STIX Two Math"]) {
        CTFontDescriptorRef d = CTFontDescriptorCreateWithAttributes((__bridge CFDictionaryRef)@{(id)kCTFontFamilyNameAttribute: family});
        for (id x in (__bridge_transfer NSArray *)CTFontDescriptorCreateMatchingFontDescriptors(d, NULL)) {
            CTFontRef f = CTFontCreateWithFontDescriptor((__bridge CTFontDescriptorRef)x, 40, NULL); NSDictionary *t = (__bridge_transfer NSDictionary *)CTFontCopyTraits(f); NSData *os2 = (__bridge_transfer NSData *)CTFontCopyTable(f, kCTFontTableOS2, 0), *post = (__bridge_transfer NSData *)CTFontCopyTable(f, kCTFontTablePost, 0); const unsigned char *b = os2.bytes, *p = post.bytes;
            printf("  %s: trait %.2f, OS/2 %d, one width %d |", [(__bridge_transfer NSString *)CTFontCopyPostScriptName(f) UTF8String], [t[(id)kCTFontWeightTrait] doubleValue], os2.length > 6 ? b[4] << 8 | b[5] : -1, post.length > 16 ? p[15] : -1);
            for (NSUInteger i = 0; i < signs.length; i++) printf(" %.1f", across(f, [signs characterAtIndex:i])); printf("\n"); } }
    for (NSString *base in @[@"Helvetica", @"Helvetica-Bold", @"Helvetica-Light", @"Times-Roman", @"Times-Bold", @"Menlo-Regular"]) { CTFontRef b = CTFontCreateWithName((__bridge CFStringRef)base, 40, NULL); printf("  beside %s:", base.UTF8String);
        for (NSUInteger i = 0; i < signs.length; i++) { CTFontRef f = CTFontCreateForString(b, (__bridge CFStringRef)signs, CFRangeMake(i, 1)); printf(" %s %s", [[signs substringWithRange:NSMakeRange(i, 1)] UTF8String], [(__bridge_transfer NSString *)CTFontCopyPostScriptName(f) UTF8String]); } printf("\n"); }
} return 0; }
