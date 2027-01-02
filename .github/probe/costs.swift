import Foundation
var base = mach_timebase_info_data_t(); mach_timebase_info(&base)
func words(_ pid: Int32) -> [String] { var name = [CTL_KERN, KERN_PROCARGS2, pid], size = 0; sysctl(&name, 3, nil, &size, nil, 0); if size == 0 { return [] }; var b = [CChar](repeating: 0, count: size); sysctl(&name, 3, &b, &size, nil, 0); return b.dropFirst(4).split(separator: 0).prefix(40).map { String(decoding: $0.map { UInt8(bitPattern: $0) }, as: UTF8.self) } }
func kind(_ pid: Int32) -> String? {
  var p = [CChar](repeating: 0, count: 4096); guard proc_pidpath(pid, &p, 4096) > 0 else { return nil }; let path = String(cString: p)
  if path.hasSuffix("/hemo") { let w = words(pid); return w.contains("--cocoa") ? "ours: window" : w.contains("--page") ? "ours: pages" : w.contains("--films") ? "ours: chip" : "ours: browser" }
  if path.contains("Google Chrome") { let w = words(pid); let t = w.first { $0.hasPrefix("--type=") } ?? "main"; return "Chrome: " + (t.contains("gpu") ? "graphics" : t.contains("renderer") ? "pages" : t == "main" ? "main" : "others") }
  if path.contains("WindowServer") { return "window server" }; if path.contains("VTDecoder") || path.contains("coremedia") || path.contains("mediaserver") { return "films for others" }; if path.contains("coreaudiod") { return "sound" }
  return nil
}
func now() -> [Int32: (String, Double)] { var pids = [Int32](repeating: 0, count: 6000); let n = proc_listallpids(&pids, Int32(4 * pids.count)); var out: [Int32: (String, Double)] = [:]
  for pid in pids.prefix(Int(n)) where pid > 0 { guard let k = kind(pid) else { continue }; var r = rusage_info_v4(); let ok = withUnsafeMutablePointer(to: &r) { $0.withMemoryRebound(to: rusage_info_t?.self, capacity: 1) { proc_pid_rusage(pid, RUSAGE_INFO_V4, $0) } }; if ok == 0 { out[pid] = (k, Double(r.ri_user_time + r.ri_system_time) * Double(base.numer) / Double(base.denom) / 1e6) } }
  return out }
func machine() -> Double { var l = host_cpu_load_info(), n = mach_msg_type_number_t(MemoryLayout<host_cpu_load_info>.size / 4); _ = withUnsafeMutablePointer(to: &l) { $0.withMemoryRebound(to: integer_t.self, capacity: Int(n)) { host_statistics(mach_host_self(), HOST_CPU_LOAD_INFO, $0, &n) } }; return Double(l.cpu_ticks.0 + l.cpu_ticks.1 + l.cpu_ticks.3) * 10 }
let s = Double(CommandLine.arguments[1])!, a = now(), m = machine(), t = Date(); Thread.sleep(forTimeInterval: s); let b = now(), e = machine(), took = Date().timeIntervalSince(t); var sums: [String: Double] = [:]
for (pid, (k, x)) in b { sums[k, default: 0] += x - (a[pid]?.1 ?? 0) }
print("      " + sums.filter { $0.value / took >= 0.5 }.sorted { $0.key < $1.key }.map { "\($0.key) \(Int(($0.value / took).rounded()))" }.joined(separator: ", ") + "; whole machine \(Int(((e - m) / took).rounded())) ms a second")
