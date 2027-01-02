import CoreText
import Foundation
var all: [[String: Any]] = []
let letters = Array("的一是不了人我在有他这中大来上国个到说们为子和你地出道也时年得就那要下以生会自着去之过家学对可里后小么心多天而能好都然没日于起还发成事只作当想看文无开手十用主行方又如前所本见经头面公同三已老从动两长知民样现分将外但身些与高意进把法此实回二理美点月明其种声全工己话儿者向情部正名定女问力机给等几很业最间新什打便位因重被走电四第门相次东政海口使教西再平真听世气信北少关并内加化由却代军产入先山五太水万市眼体别处总才场师书比住员九笑性通目华报立马命张活难神数件安表原车白应路期叫死常提感金何更反合放做系计或司利受光王果亲界及今京务制解各任至清物台象记边共风战干接它许八特觉望直服毛林题建南度统色字请交爱让认算论百吃义科怎元社术结六功指思非流每青管夫连远资队跟带花快条院变联言权往展该领传近留红治决周保达办运武半候七必城父强步完革深区即求品士转量空甚众技轻程告江语英基派满式李息写呢识极令黄德收脸钱党倒未持取设始版双历越史商千片容研像找友孩站广改议形委早房音火际则首单据导影失拿网香似斯专石若兵弟谁校读志飞观争究包组造落视济喜离虽坏兴拉队鬱龘ABCxyzg&@".utf16)
func spots(_ p: CGPath) -> [[Double]] {
    var out: [[Double]] = [], at = CGPoint.zero, begin = CGPoint.zero
    func line(_ a: CGPoint, _ b: CGPoint) { for t in [0.0, 0.25, 0.5, 0.75] { out.append([Double(a.x) * (1 - t) + Double(b.x) * t, Double(a.y) * (1 - t) + Double(b.y) * t]) } }
    p.applyWithBlock { e in let q = e.pointee.points
        switch e.pointee.type {
        case .moveToPoint: at = q[0]; begin = at
        case .addLineToPoint: line(at, q[0]); at = q[0]
        case .addQuadCurveToPoint: for t in [0.0, 0.25, 0.5, 0.75] { let s = 1 - t; out.append([s * s * Double(at.x) + 2 * t * s * Double(q[0].x) + t * t * Double(q[1].x), s * s * Double(at.y) + 2 * t * s * Double(q[0].y) + t * t * Double(q[1].y)]) }; at = q[1]
        case .addCurveToPoint: for t in [0.0, 0.25, 0.5, 0.75] { let s = 1 - t; let a = s * s * s, b = 3 * t * s * s, c = 3 * t * t * s, d = t * t * t
            out.append([a * Double(at.x) + b * Double(q[0].x) + c * Double(q[1].x) + d * Double(q[2].x), a * Double(at.y) + b * Double(q[0].y) + c * Double(q[1].y) + d * Double(q[2].y)]) }; at = q[2]
        case .closeSubpath: line(at, begin); at = begin
        @unknown default: break } }
    return out
}
func raw(_ p: CGPath) -> [[[Double]]] {
    var out: [[[Double]]] = []
    p.applyWithBlock { e in let q = e.pointee.points
        switch e.pointee.type {
        case .moveToPoint: out.append([[Double(q[0].x), Double(q[0].y)]])
        case .addLineToPoint: out[out.count - 1].append([Double(q[0].x), Double(q[0].y)])
        case .addQuadCurveToPoint: out[out.count - 1].append([Double(q[0].x), Double(q[0].y), Double(q[1].x), Double(q[1].y)])
        case .addCurveToPoint: out[out.count - 1].append([Double(q[0].x), Double(q[0].y), Double(q[1].x), Double(q[1].y), Double(q[2].x), Double(q[2].y)])
        default: break } }
    return out
}
var file = ""
for name in ["PingFangSC-Medium", "PingFangSC-Ultralight", "PingFangSC-Thin", "PingFangSC-Light", "PingFangSC-Regular", "PingFangSC-Semibold"] {
    let f = CTFontCreateWithName(name as CFString, 1000, nil); let units = Double(CTFontGetUnitsPerEm(f))
    let g = CTFontCreateCopyWithAttributes(f, CGFloat(units), nil, nil); file = (CTFontCopyAttribute(g, kCTFontURLAttribute) as! URL).path
    var chars = letters, ids = [CGGlyph](repeating: 0, count: letters.count); CTFontGetGlyphsForCharacters(g, &chars, &ids, letters.count)
    let where_ = (CTFontCopyVariation(g) as? [NSNumber: NSNumber]) ?? [:]
    let axes = (CTFontCopyVariationAxes(g) as? [[String: Any]]) ?? []
    let coords: [Double] = axes.map { a in let id = a[kCTFontVariationAxisIdentifierKey as String] as! NSNumber, lo = (a[kCTFontVariationAxisMinimumValueKey as String] as! NSNumber).doubleValue, hi = (a[kCTFontVariationAxisMaximumValueKey as String] as! NSNumber).doubleValue, d = (a[kCTFontVariationAxisDefaultValueKey as String] as! NSNumber).doubleValue, v = where_[id]?.doubleValue ?? d
        return v == d ? 0 : v < d ? (v - d) / (d - lo) : (v - d) / (hi - d) }
    FileHandle.standardError.write("\(name) is \(CTFontCopyPostScriptName(g)) of \(file), \(units) units, axes \(axes.map { "\($0[kCTFontVariationAxisNameKey as String] ?? "") \($0[kCTFontVariationAxisMinimumValueKey as String] ?? "")..\($0[kCTFontVariationAxisDefaultValueKey as String] ?? "")..\($0[kCTFontVariationAxisMaximumValueKey as String] ?? "")" }) at \(where_)\n".data(using: .utf8)!)
    all.append(["name": name, "coords": coords, "glyphs": ids.enumerated().compactMap { i, id -> [String: Any]? in guard id != 0, let p = CTFontCreatePathForGlyph(g, id, nil) else { return nil }; return ["id": Int(id), "char": Int(letters[i]), "spots": spots(p), "raw": raw(p)] }])
}
FileHandle.standardOutput.write(try! JSONSerialization.data(withJSONObject: all)); FileHandle.standardError.write("FILE \(file)\n".data(using: .utf8)!)
