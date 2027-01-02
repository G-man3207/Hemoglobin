import Foundation
import Security
func ms(_ f: () -> Void) -> String { let t = DispatchTime.now(); f(); return String(format: "%.2f ms", Double(DispatchTime.now().uptimeNanoseconds - t.uptimeNanoseconds) / 1e6) }
func ask(_ d: SecTrustSettingsDomain) -> String { var a: CFArray?; var e: OSStatus = 0; let t = ms { e = SecTrustSettingsCopyCertificates(d, &a) }; return "\(t) (\(e), \((a as? [Any])?.count ?? 0))" }
print("  user \(ask(.user)), admin \(ask(.admin)); again user \(ask(.user)), admin \(ask(.admin)); once more \(ask(.user)), \(ask(.admin))")
if CommandLine.arguments.count > 1 {
    for d in [SecTrustSettingsDomain.user, .admin] {
        var a: CFArray?; SecTrustSettingsCopyCertificates(d, &a)
        for c in (a as? [SecCertificate]) ?? [] { var s: CFArray?; let e = SecTrustSettingsCopyTrustSettings(c, d, &s); print("    \(d.rawValue): \(SecCertificateCopySubjectSummary(c) as String? ?? "?"): \(e) \((s as? [[String: Any]] ?? []).map { $0.map { "\($0.key)=\($0.value)" } })") }
    }
}
