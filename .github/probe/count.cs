// How often the threads of a program and of all that it started were switched to, and how much of the processor they took: [Count]::Of(PID, SECONDS).
using System; using System.Collections.Generic; using System.Diagnostics; using System.Linq; using System.Runtime.InteropServices; using System.Threading;
public static class Count {
    [DllImport("ntdll")] static extern int NtQuerySystemInformation(int what, IntPtr into, int size, out int need);
    [DllImport("kernel32")] static extern IntPtr OpenProcess(int access, bool inherits, int pid);
    [DllImport("kernel32")] static extern bool CloseHandle(IntPtr h);
    [DllImport("kernel32")] static extern bool QueryProcessCycleTime(IntPtr h, out ulong cycles);
    [DllImport("kernel32")] static extern bool QueryThreadCycleTime(IntPtr h, out ulong cycles);
    [DllImport("kernel32")] static extern IntPtr GetCurrentThread();
    [DllImport("kernel32")] static extern bool GetProcessTimes(IntPtr h, out long a, out long b, out long kernel, out long user);
    class Proc { public int parent; public Dictionary<string, uint> threads = new Dictionary<string, uint>(); public ulong cycles; public double ms; }
    static Dictionary<int, Proc> All() {
        int size = 1 << 22, need; IntPtr at = Marshal.AllocHGlobal(size); while (NtQuerySystemInformation(5, at, size, out need) != 0) { Marshal.FreeHGlobal(at); size = need + (1 << 20); at = Marshal.AllocHGlobal(size); }
        var all = new Dictionary<int, Proc>(); long p = at.ToInt64();
        while (true) {
            var o = (IntPtr)p; int next = Marshal.ReadInt32(o), count = Marshal.ReadInt32(o, 4), pid = (int)Marshal.ReadInt64(o, 0x50); var x = new Proc { parent = (int)Marshal.ReadInt64(o, 0x58) };
            for (int i = 0; i < count; i++) { int t = 0x100 + i * 0x50; x.threads[Marshal.ReadInt64(o, t + 48) + "/" + Marshal.ReadInt64(o, t + 16)] = (uint)Marshal.ReadInt32(o, t + 64); }
            all[pid] = x; if (next == 0) break; p += next;
        }
        Marshal.FreeHGlobal(at); return all;
    }
    static Dictionary<int, Proc> Tree(int root) {
        var all = All(); var mine = new Dictionary<int, Proc>(); var next = new Queue<int>(); next.Enqueue(root);
        while (next.Count > 0) { int id = next.Dequeue(); if (!all.ContainsKey(id) || mine.ContainsKey(id)) continue; mine[id] = all[id]; foreach (var x in all) if (x.Value.parent == id && x.Key != id) next.Enqueue(x.Key); }
        foreach (var x in mine) { var h = OpenProcess(0x1000, false, x.Key); if (h == IntPtr.Zero) continue; QueryProcessCycleTime(h, out x.Value.cycles); long a, b, k, u; GetProcessTimes(h, out a, out b, out k, out u); x.Value.ms = (k + u) / 1e4; CloseHandle(h); }
        return mine;
    }
    /// The threads of all these processes that woke most: how often in a minute, by their numbers.
    public static string[] Threads(int root, int seconds) {
        var a = Tree(root); Thread.Sleep(seconds * 1000); var b = Tree(root); var out_ = new List<string>();
        foreach (var x in b) { Proc was; if (!a.TryGetValue(x.Key, out was)) continue; foreach (var t in x.Value.threads) { uint before; was.threads.TryGetValue(t.Key, out before); if (t.Value - before > 0) out_.Add(string.Format("{0} thread {1:x}: {2:0} a minute", x.Key, long.Parse(t.Key.Split('/')[0]), (t.Value - before) * 60.0 / seconds)); } }
        return out_.ToArray();
    }
    static double perMs;
    /// Cycles in a millisecond: what a thread that does nothing else gets.
    static double PerMs() { if (perMs == 0) { ulong a, b; for (int i = 0; i < 5; i++) { QueryThreadCycleTime(GetCurrentThread(), out a); var t = Stopwatch.StartNew(); while (t.ElapsedMilliseconds < 100) { } QueryThreadCycleTime(GetCurrentThread(), out b); perMs = Math.Max(perMs, (b - a) / t.Elapsed.TotalMilliseconds); } } return perMs; }
    public static string Of(int root, int seconds, Func<int, string> role) {
        PerMs(); var a = Tree(root); var t = Stopwatch.StartNew(); Thread.Sleep(seconds * 1000); var b = Tree(root); double took = t.Elapsed.TotalSeconds;
        long all = 0; double ms = 0, times = 0; int gone = 0; var by = new SortedDictionary<string, double[]>();
        foreach (var x in b) {
            Proc was; if (!a.TryGetValue(x.Key, out was)) was = new Proc(); long n = 0; foreach (var th in x.Value.threads) { uint before; was.threads.TryGetValue(th.Key, out before); n += th.Value - before; }
            gone += was.threads.Keys.Count(k => !x.Value.threads.ContainsKey(k)); double c = (x.Value.cycles - was.cycles) / perMs; all += n; ms += c; times += x.Value.ms - was.ms;
            var r = role(x.Key); double[] sum; if (!by.TryGetValue(r, out sum)) by[r] = sum = new double[3]; sum[0]++; sum[1] += n; sum[2] += c;
        }
        double k60 = 60 / took;
        return string.Format("switches {0:0}, processor {1:0} ms a minute (by the clock of Windows {2:0}); processes {3}, ended {4}, threads that ended {5}; {6}", all * k60, ms * k60, times * k60, b.Count, a.Keys.Count(k => !b.ContainsKey(k)), gone, string.Join(", ", by.Select(x => string.Format("{0} {1}: {2:0} / {3:0} ms", x.Value[0], x.Key, x.Value[1] * k60, x.Value[2] * k60))));
    }
}
