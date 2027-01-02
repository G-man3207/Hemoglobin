import Cocoa
let words = CommandLine.arguments, seconds = Double(words[1])!, names = Array(words.dropFirst(2))
var base = mach_timebase_info_data_t(); mach_timebase_info(&base)
struct Sum { var wakes = 0.0, idle = 0.0, ms = 0.0, energy = 0.0, memory = 0.0, count = 0 }
func now(_ name: String) -> [Int32: Sum] {
    var pids = [Int32](repeating: 0, count: 4000)
    let n = proc_listallpids(&pids, Int32(MemoryLayout<Int32>.size * pids.count))
    var out: [Int32: Sum] = [:]
    for pid in pids.prefix(Int(n)) where pid > 0 {
        var path = [CChar](repeating: 0, count: 4096)
        guard proc_pidpath(pid, &path, 4096) > 0, String(cString: path).contains(name) else { continue }
        var r = rusage_info_v4()
        let ok = withUnsafeMutablePointer(to: &r) { $0.withMemoryRebound(to: rusage_info_t?.self, capacity: 1) { proc_pid_rusage(pid, RUSAGE_INFO_V4, $0) } }
        guard ok == 0 else { continue }
        let ms = Double(r.ri_user_time + r.ri_system_time) * Double(base.numer) / Double(base.denom) / 1e6
        out[pid] = Sum(wakes: Double(r.ri_interrupt_wkups), idle: Double(r.ri_pkg_idle_wkups), ms: ms, energy: Double(r.ri_billed_energy) / 1e6, memory: Double(r.ri_phys_footprint) / 1048576, count: 1)
    }
    return out
}
func switches(_ pid: Int32) -> (Int32, Int32) { var t = proc_taskinfo(); let n = Int32(MemoryLayout<proc_taskinfo>.size); return proc_pidinfo(pid, PROC_PIDTASKINFO, 0, &t, n) == n ? (t.pti_csw, t.pti_threadnum) : (0, 0) }
func kind(_ pid: Int32) -> String {
    var name = [CTL_KERN, KERN_PROCARGS2, pid], size = 0
    sysctl(&name, 3, nil, &size, nil, 0); var b = [CChar](repeating: 0, count: size); sysctl(&name, 3, &b, &size, nil, 0)
    let words = b.dropFirst(4).split(separator: 0).prefix(4).map { String(decoding: $0.map { UInt8(bitPattern: $0) }, as: UTF8.self) }
    return words.contains("--cocoa") ? "window" : words.contains("--page") ? "page" : "browser"
}
let ours = names.contains("hemo") ? now("hemo").keys.sorted() : [], begun = ours.map(switches)
let before = names.map(now); Thread.sleep(forTimeInterval: seconds); let after = names.map(now)
for (i, name) in names.enumerated() {
    var s = Sum()
    for (pid, b) in after[i] { let a = before[i][pid] ?? Sum(); s.wakes += b.wakes - a.wakes; s.idle += b.idle - a.idle; s.ms += b.ms - a.ms; s.energy += b.energy - a.energy; s.memory += b.memory; s.count += 1 }
    print(String(format: "    %@: %.0f wakes, %.0f of them from idle, %.0f ms of the processor, %.0f mJ, %.0f MB, %d processes, in %.0f s", name as NSString, s.wakes, s.idle, s.ms, s.energy, s.memory, s.count, seconds))
}
for (i, pid) in ours.enumerated() { let e = switches(pid); if e.1 > 0 { print("      hemo \(kind(pid)) \(pid): \(e.0 - begun[i].0) switches, \(e.1) threads") } }
