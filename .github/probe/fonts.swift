import Cocoa
var by: [String: Set<String>] = [:]
for u in CTFontManagerCopyAvailableFontURLs() as! [URL] {
  let names = (CTFontManagerCreateFontDescriptorsFromURL(u as CFURL) as? [CTFontDescriptor] ?? []).compactMap { CTFontDescriptorCopyAttribute($0, kCTFontFamilyNameAttribute) as? String }
  by[u.deletingLastPathComponent().path, default: []].formUnion(names)
}
for (k, v) in by.sorted(by: { $0.key < $1.key }) { print(k, v.count, v.sorted().joined(separator: ", ").prefix(900)) }
for (what, s, l) in [("Chinese", "中文网页", "zh-Hans"), ("Taiwan", "中文網頁", "zh-Hant"), ("Hong Kong", "中文網頁", "zh-HK"), ("Japanese", "日本語カナ", "ja"), ("Korean", "한국어", "ko"), ("Arabic", "متصفح", "ar"), ("Hebrew", "דפדפן", "he"), ("Thai", "เว็บ", "th"), ("Hindi", "वेब", "hi"), ("Bengali", "ওয়েব", "bn"), ("Tamil", "வலை", "ta"), ("Signs", "✓★→⌘", "en"), ("Emoji", "😀", "en"), ("Armenian", "Վեբ", "hy"), ("Georgian", "ვებ", "ka"), ("Khmer", "គេហ", "km"), ("Myanmar", "ဝဘ်", "my"), ("Ethiopic", "ድር", "am")] {
  let a = NSAttributedString(string: s, attributes: [.font: NSFont.systemFont(ofSize: 16), NSAttributedString.Key(kCTLanguageAttributeName as String): l]); let line = CTLineCreateWithAttributedString(a)
  let names = (CTLineGetGlyphRuns(line) as! [CTRun]).map { r -> String in let f = (CTRunGetAttributes(r) as NSDictionary)[kCTFontAttributeName] as! CTFont; let u = CTFontCopyAttribute(f, kCTFontURLAttribute) as? URL; return "\(CTFontCopyPostScriptName(f)) in \(u?.path ?? "?")" }
  print("  \(what): \(names.joined(separator: "; ")) \(String(format: "%.2f", CTLineGetTypographicBounds(line, nil, nil, nil)))")
}
