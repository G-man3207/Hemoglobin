import Cocoa
for f in try! String(contentsOfFile: "out/names.txt", encoding: .utf8).split(separator: "\n") {
  guard let d = CTFontDescriptorCreateMatchingFontDescriptor(CTFontDescriptorCreateWithAttributes([kCTFontFamilyNameAttribute: String(f)] as CFDictionary), nil) else { print("\(f)|none"); continue }
  let c = CTFontCreateWithFontDescriptor(d, 20, nil), l = CTLineCreateWithAttributedString(NSAttributedString(string: "Hamburg 1234", attributes: [.font: c])); print("\(f)|\(String(format: "%.2f", CTLineGetTypographicBounds(l, nil, nil, nil)))|\(CTFontCopyPostScriptName(c))|\(String(format: "%.3f/%.3f/%.3f", CTFontGetAscent(c), CTFontGetDescent(c), CTFontGetLeading(c)))")
}
