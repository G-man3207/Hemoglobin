#import <Cocoa/Cocoa.h>
#import <CoreText/CoreText.h>
static const int BLOCKS[][2] = {{0x2010, 0x2027}, {0x2030, 0x205E}, {0x2070, 0x209C}, {0x20A0, 0x20C0}, {0x2100, 0x218B}, {0x2190, 0x21FF}, {0x2200, 0x22FF}, {0x2300, 0x23FF}, {0x2400, 0x244A}, {0x2460, 0x24FF}, {0x2500, 0x257F}, {0x2580, 0x25FF}, {0x2600, 0x26FF}, {0x2700, 0x27BF}, {0x27C0, 0x27FF}, {0x2800, 0x28FF}, {0x2900, 0x29FF}, {0x2A00, 0x2AFF}, {0x2B00, 0x2BFF}, {0x2E00, 0x2E5D}, {0x3000, 0x303F}, {0x1F100, 0x1F1AD}, {0x1F650, 0x1F67F}, {0x1F780, 0x1F7EB}, {0x1F800, 0x1F8B1}};
int main(int c, char **v) { @autoreleasepool {
    FILE *out = fopen(v[1], "w");
    NSArray *bases = @[(__bridge_transfer id)CTFontCreateWithName(CFSTR("Helvetica"), 40, NULL), (__bridge_transfer id)CTFontCreateWithName(CFSTR("Menlo-Regular"), 40, NULL), (__bridge_transfer id)CTFontCreateUIFontForLanguage(kCTFontUIFontSystem, 40, NULL), (__bridge_transfer id)CTFontCreateWithName(CFSTR("Times-Roman"), 40, NULL)];
    CTFontCollectionRef all = CTFontCollectionCreateFromAvailableFonts(NULL);
    NSArray *list = (__bridge_transfer NSArray *)CTFontCollectionCreateMatchingFontDescriptors(all);
    NSMutableDictionary *best = [NSMutableDictionary dictionary], *how = [NSMutableDictionary dictionary];
    for (id d in list) {
        CTFontDescriptorRef x = (__bridge CTFontDescriptorRef)d;
        NSString *family = (__bridge_transfer NSString *)CTFontDescriptorCopyAttribute(x, kCTFontFamilyNameAttribute); NSDictionary *traits = (__bridge_transfer NSDictionary *)CTFontDescriptorCopyAttribute(x, kCTFontTraitsAttribute);
        if (!family) continue;
        double far = fabs([traits[(id)kCTFontWeightTrait] doubleValue]) + 2 * fabs([traits[(id)kCTFontSlantTrait] doubleValue]) + fabs([traits[(id)kCTFontWidthTrait] doubleValue]);
        if (!how[family] || far < [how[family] doubleValue]) { how[family] = @(far); best[family] = (__bridge_transfer id)CTFontCreateWithFontDescriptor(x, 40, NULL); }
    }
    for (NSString *name in @[@".SFNS-Regular", @".AppleSymbolsFB", @".LastResort", @".SFNSSymbols-Regular"]) { id f = (__bridge_transfer id)CTFontCreateWithName((__bridge CFStringRef)name, 40, NULL); NSString *family = (__bridge_transfer NSString *)CTFontCopyFamilyName((__bridge CTFontRef)f); if (!best[family]) best[family] = f; }
    NSArray *families = [best.allKeys sortedArrayUsingSelector:@selector(compare:)];
    for (int b = 0; b < sizeof BLOCKS / sizeof BLOCKS[0]; b++) for (int u = BLOCKS[b][0]; u <= BLOCKS[b][1]; u++) { @autoreleasepool {
        UniChar s[2]; int n = 1; if (u > 0xFFFF) { s[0] = 0xD800 + ((u - 0x10000) >> 10); s[1] = 0xDC00 + ((u - 0x10000) & 0x3FF); n = 2; } else s[0] = u;
        NSString *text = [NSString stringWithCharacters:s length:n]; fprintf(out, "U+%X", u);
        for (id base in bases) { id f = (__bridge_transfer id)CTFontCreateForString((__bridge CTFontRef)base, (__bridge CFStringRef)text, CFRangeMake(0, n)); CGGlyph g[2] = {0, 0}; CTFontGetGlyphsForCharacters((__bridge CTFontRef)f, s, g, n); CGSize a = {0, 0}; CTFontGetAdvancesForGlyphs((__bridge CTFontRef)f, kCTFontOrientationHorizontal, g, &a, 1); NSString *ps = (__bridge_transfer NSString *)CTFontCopyPostScriptName((__bridge CTFontRef)f); fprintf(out, " %s=%.1f", ps.UTF8String, a.width); }
        fprintf(out, " |");
        for (NSString *family in families) { CTFontRef f = (__bridge CTFontRef)best[family]; CGGlyph g[2] = {0, 0}; if (!CTFontGetGlyphsForCharacters(f, s, g, n) || !g[0]) continue; CGSize a = {0, 0}; CTFontGetAdvancesForGlyphs(f, kCTFontOrientationHorizontal, g, &a, 1); fprintf(out, ";%s=%.1f", family.UTF8String, a.width); }
        fprintf(out, "\n"); } }
    fclose(out); printf("  %lu families, %lu faces\n", (unsigned long)families.count, (unsigned long)list.count);
} return 0; }
