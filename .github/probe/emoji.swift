import Cocoa
import WebKit
setvbuf(stdout, nil, _IONBF, 0)
let sizes: [CGFloat] = [8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 28, 30, 32, 36, 40, 48, 64, 96]
for name in ["AppleColorEmoji", "Helvetica", "Times-Roman", "Courier", ".AppleSystemUIFont"] {
  print("CoreText \(name)|" + sizes.map { z -> String in
    let f = CTFontCreateWithName(name as CFString, z, nil); var c: [UniChar] = name == "AppleColorEmoji" ? Array("😀".utf16) : Array("x".utf16), g = [CGGlyph](repeating: 0, count: c.count), a = CGSize.zero
    CTFontGetGlyphsForCharacters(f, &c, &g, c.count); CTFontGetAdvancesForGlyphs(f, .horizontal, &g, &a, 1); let r = CTFontGetBoundingRectsForGlyphs(f, .horizontal, &g, nil, 1)
    return String(format: "%g: %.2f [%.2f %.2f %.2f %.2f] %.2f/%.2f/%.2f", z, a.width, r.minX, r.minY, r.width, r.height, CTFontGetAscent(f), CTFontGetDescent(f), CTFontGetLeading(f)) }.joined(separator: "|"))
}
for by in [CGFloat(1), 2] { print("drawn at \(by)|" + sizes.map { z -> String in
  let w = 400, g = CGContext(data: nil, width: w, height: w, bitsPerComponent: 8, bytesPerRow: w * 4, space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
  g.scaleBy(x: by, y: by); let f = CTFontCreateWithName("AppleColorEmoji" as CFString, z, nil); var c = Array("😀".utf16), id = [CGGlyph](repeating: 0, count: 2); CTFontGetGlyphsForCharacters(f, &c, &id, 2); var at = CGPoint(x: 40, y: 40); CTFontDrawGlyphs(f, &id, &at, 1, g)
  let d = g.data!.assumingMemoryBound(to: UInt8.self); var x0 = 9999, x1 = -1, y0 = 9999, y1 = -1
  for y in 0..<w { for x in 0..<w where d[(y * w + x) * 4 + 3] > 60 { x0 = min(x0, x); x1 = max(x1, x + 1); y0 = min(y0, y); y1 = max(y1, y + 1) } }
  let p = { (v: Int) in Double(v) / Double(by) }; return String(format: "%g: %.1f %.1f %.1f %.1f", z, p(x0) - 40, p(x1) - 40, p(w - y0) - 40, p(w - y1) - 40) }.joined(separator: "|")) }
class Look: NSObject, WKNavigationDelegate {
  func webView(_ v: WKWebView, didFinish n: WKNavigation!) { DispatchQueue.main.asyncAfter(deadline: .now() + 3) { v.evaluateJavaScript("document.getElementById('out').textContent + '\\nscale|' + devicePixelRatio") { r, e in print("=== WebKit"); print(r ?? e ?? "nothing"); exit(0) } } }
}
if CommandLine.arguments.count > 1 {
  let app = NSApplication.shared; app.setActivationPolicy(.accessory); let look = Look(), v = WKWebView(frame: NSRect(x: 0, y: 0, width: 900, height: 700)); v.navigationDelegate = look
  let w = NSWindow(contentRect: v.frame, styleMask: [.titled], backing: .buffered, defer: false); w.contentView = v; w.orderFront(nil); let u = URL(fileURLWithPath: CommandLine.arguments[1]); v.loadFileURL(u, allowingReadAccessTo: u.deletingLastPathComponent())
  DispatchQueue.main.asyncAfter(deadline: .now() + 60) { print("WebKit said nothing"); exit(1) }; app.run()
}
