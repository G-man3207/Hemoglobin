import Cocoa
let said = "Hemoglobin is a web browser, 1 234 567 € in Fünf große Bäume"
for w in [NSFont.Weight.regular, .semibold, .bold] {
  print("CoreText", w.rawValue, [8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 24, 26, 28, 32, 36, 40, 48, 64, 96].map { z -> String in
    let l = CTLineCreateWithAttributedString(NSAttributedString(string: said, attributes: [.font: NSFont.systemFont(ofSize: CGFloat(z), weight: w)])); return String(format: "%.2f", CTLineGetTypographicBounds(l, nil, nil, nil)) }.joined(separator: "|"))
}
