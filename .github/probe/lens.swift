import Cocoa
@_silgen_name("CGSMainConnectionID") func connection() -> Int32
@_silgen_name("CGSGetZoomParameters") func zoom(_ c: Int32, _ origin: UnsafeMutablePointer<CGPoint>, _ factor: UnsafeMutablePointer<Double>, _ smooth: UnsafeMutablePointer<Bool>) -> Int32
var p = CGPoint.zero, f = 0.0, s = false
let e = zoom(connection(), &p, &f, &s)
print("  the lens is \(UAZoomEnabled() ? "on" : "off"), \(f) times at \(Int(p.x)),\(Int(p.y)) (error \(e))")
