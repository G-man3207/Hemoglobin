using System; using System.Collections.Generic; using System.Diagnostics; using System.Runtime.InteropServices; using System.Text; using System.Threading;
/// Types a text at once, as password managers and little keys for signing in do, and writes down which window had the keyboard, every millisecond.
public static class Typist {
    [StructLayout(LayoutKind.Explicit, Size = 40)] struct Input { [FieldOffset(0)] public uint kind; [FieldOffset(8)] public ushort key; [FieldOffset(10)] public ushort scan; [FieldOffset(12)] public uint flags; }
    [DllImport("user32", SetLastError = true)] static extern uint SendInput(uint n, Input[] all, int size);
    [DllImport("user32", CharSet = CharSet.Unicode)] static extern short VkKeyScanW(char c);
    [DllImport("user32")] static extern uint MapVirtualKeyW(uint key, uint how);
    [DllImport("user32")] static extern IntPtr GetForegroundWindow();
    [DllImport("user32", CharSet = CharSet.Unicode)] static extern int GetClassNameW(IntPtr w, StringBuilder s, int n);
    [DllImport("user32")] static extern uint GetWindowThreadProcessId(IntPtr w, out int id);
    [DllImport("winmm")] static extern uint timeBeginPeriod(uint ms);
    static void Add(List<Input> all, uint key, uint scan, uint flags) { all.Add(new Input { kind = 1, key = (ushort)key, scan = (ushort)scan, flags = flags }); all.Add(new Input { kind = 1, key = (ushort)key, scan = (ushort)scan, flags = flags | 2 }); }
    public static string Once(string text, bool keys) {
        var all = new List<Input>();
        foreach (var c in text) {
            if (!keys) { Add(all, 0, c, 4); continue; }
            int k = VkKeyScanW(c); uint key = (uint)k & 0xFF; bool shift = (k & 0x100) != 0;
            if (shift) all.Add(new Input { kind = 1, key = 0x10, scan = 0x2A }); Add(all, key, MapVirtualKeyW(key, 0), 0); if (shift) all.Add(new Input { kind = 1, key = 0x10, scan = 0x2A, flags = 2 });
        }
        Add(all, 0x0D, 0x1C, 0); uint n = SendInput((uint)all.Count, all.ToArray(), 40);
        return n == all.Count ? "" : "Windows took " + n + " of " + all.Count + ", error " + Marshal.GetLastWin32Error();
    }
    static readonly List<string> seen = new List<string>(); static readonly Stopwatch clock = Stopwatch.StartNew();
    static string About(IntPtr w) {
        if (w == IntPtr.Zero) return "nobody"; var s = new StringBuilder(100); GetClassNameW(w, s, 100); int id; GetWindowThreadProcessId(w, out id); string who = "gone"; try { who = Process.GetProcessById(id).ProcessName; } catch { }
        return s + " of " + who;
    }
    public static void Watch() {
        timeBeginPeriod(1); var t = new Thread(() => { var last = new IntPtr(-1); while (true) { var w = GetForegroundWindow(); if (w != last) { last = w; var at = clock.ElapsedMilliseconds; var line = at + " ms " + About(w); lock (seen) seen.Add(line); } Thread.Sleep(1); } });
        t.IsBackground = true; t.Priority = ThreadPriority.AboveNormal; t.Start();
    }
    public static int Count() { lock (seen) return seen.Count; }
    public static string Since(int n) { lock (seen) return string.Join(", ", seen.GetRange(n, seen.Count - n).ToArray()); }
    public static long Now() { return clock.ElapsedMilliseconds; }
}
