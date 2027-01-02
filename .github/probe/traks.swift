import Cocoa
let sizes: [CGFloat] = [6, 9, 12, 14, 17, 20, 28, 40, 80]
for (name, text) in [(".AppleSystemUIFont", "Hamburg 1234"), ("HoeflerText-Regular", "Hamburg 1234"), ("Apple-Chancery", "Hamburg 1234"), ("Skia-Regular", "Hamburg 1234"), (".NewYork-Regular", "Hamburg 1234"), (".SFArabic-Regular", "متصفح ويب سريع"), (".SFHebrew-Regular", "דפדפן אינטרנט"), (".SFGeorgian-Regular", "ბრაუზერი"), (".SFArmenian-Regular", "զննարկիչ"), (".SFDevanagari-Regular", "वेब ब्राउज़र"), (".PingFangUITextSC-Regular", "中文网页浏览器"), ("PingFangSC-Regular", "中文网页浏览器"), ("AppleMyungjo", "한국어"), ("Helvetica", "Hamburg 1234")] {
  print("CoreText \(name)|" + sizes.map { z in let f = CTFontCreateWithName(name as CFString, z, nil); if CTFontCopyPostScriptName(f) as String != name && !name.hasPrefix(".Apple") { return "?" + (CTFontCopyPostScriptName(f) as String) }
    return String(format: "%.4f", CTLineGetTypographicBounds(CTLineCreateWithAttributedString(NSAttributedString(string: text, attributes: [.font: f])), nil, nil, nil) / z) }.joined(separator: "|"))
}
