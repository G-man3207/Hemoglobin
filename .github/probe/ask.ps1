# Why does a window that filled the screen come back to -32000 after it was put away?
$ErrorActionPreference = 'Continue'
mkdir out -Force | Out-Null
Add-Type -IgnoreWarnings -TypeDefinition @'
using System; using System.Collections.Generic; using System.Runtime.InteropServices; using System.Threading;
public static class T {
    [StructLayout(LayoutKind.Sequential)] public struct R { public int l, t, r, b; public override string ToString() { return l + "," + t + " " + (r - l) + "x" + (b - t); } }
    [StructLayout(LayoutKind.Sequential)] struct P { public int size, flags, shows, a, b, c, d; public R usual; }
    [StructLayout(LayoutKind.Sequential)] struct M { public IntPtr w; public uint m; public IntPtr a, b; public uint t; public int x, y; }
    [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)] struct C { public int size; public uint style; public Proc p; public int e, f; public IntPtr i, icon, cur, back; public string menu, name; public IntPtr sm; }
    delegate IntPtr Proc(IntPtr w, uint m, IntPtr a, IntPtr b);
    [DllImport("user32", CharSet = CharSet.Unicode)] static extern ushort RegisterClassExW(ref C c);
    [DllImport("user32", CharSet = CharSet.Unicode)] static extern IntPtr CreateWindowExW(uint ex, string c, string n, uint style, int x, int y, int w, int h, IntPtr p, IntPtr m, IntPtr i, IntPtr q);
    [DllImport("user32", CharSet = CharSet.Unicode)] static extern IntPtr DefWindowProcW(IntPtr w, uint m, IntPtr a, IntPtr b);
    [DllImport("user32")] static extern bool ShowWindow(IntPtr w, int how);
    [DllImport("user32")] static extern bool SetWindowPos(IntPtr w, IntPtr z, int x, int y, int cx, int cy, uint f);
    [DllImport("user32", CharSet = CharSet.Unicode)] static extern IntPtr GetWindowLongPtrW(IntPtr w, int i);
    [DllImport("user32", CharSet = CharSet.Unicode)] static extern IntPtr SetWindowLongPtrW(IntPtr w, int i, IntPtr v);
    [DllImport("user32")] static extern bool GetWindowRect(IntPtr w, out R r);
    [DllImport("user32")] static extern bool GetWindowPlacement(IntPtr w, ref P p);
    [DllImport("user32")] static extern bool DestroyWindow(IntPtr w);
    [DllImport("user32")] static extern bool PeekMessageW(out M m, IntPtr w, uint a, uint b, uint r);
    [DllImport("user32")] static extern IntPtr DispatchMessageW(ref M m);
    [DllImport("user32")] static extern bool IsIconic(IntPtr w);
    [DllImport("user32")] static extern bool SetProcessDpiAwarenessContext(IntPtr c);
    static Proc keep; static bool own, logs, activate; static List<string> log = new List<string>();
    static IntPtr Run(IntPtr w, uint m, IntPtr a, IntPtr b) {
        if (logs) log.Add(m.ToString("x") + (m == 0x83 ? "(" + Marshal.PtrToStructure(b, typeof(R)) + ")" : m == 0x46 || m == 0x47 ? "(" + Marshal.ReadInt32(b, 16) + "," + Marshal.ReadInt32(b, 20) + " " + Marshal.ReadInt32(b, 24) + "x" + Marshal.ReadInt32(b, 28) + " f" + Marshal.ReadInt32(b, 32).ToString("x") + ")" : ""));
        if (own && m == 0x83 && a != IntPtr.Zero) { int top = Marshal.ReadInt32(b, 4); var x = DefWindowProcW(w, m, a, b); Marshal.WriteInt32(b, 4, top); return x; }
        if (activate && m == 0x86) return DefWindowProcW(w, m, a, (IntPtr)(-1));
        return DefWindowProcW(w, m, a, b);
    }
    static void Pump(int ms) { var until = DateTime.Now.AddMilliseconds(ms); while (DateTime.Now < until) { M m; while (PeekMessageW(out m, IntPtr.Zero, 0, 0, 1)) DispatchMessageW(ref m); Thread.Sleep(5); } }
    static string State(IntPtr w) { R r; GetWindowRect(w, out r); var p = new P { size = 44 }; GetWindowPlacement(w, ref p); return r + " usually " + p.usual + " shows " + p.shows + " flags " + p.flags; }
    public static void Go() {
        SetProcessDpiAwarenessContext((IntPtr)(-4));
        keep = Run; var c = new C { size = Marshal.SizeOf(typeof(C)), p = keep, name = "T" }; RegisterClassExW(ref c);
        foreach (var how in new[] { "plain", "full", "own frame", "own frame, full", "own frame and activate, full", "full, all but the caption", "full, no style", "full, shown again" }) {
            own = how.Contains("own frame"); activate = how.Contains("activate");
            var w = CreateWindowExW(0, "T", how, 0xCF0000, 43, 67, 600, 400, IntPtr.Zero, IntPtr.Zero, IntPtr.Zero, IntPtr.Zero);
            ShowWindow(w, 1); Pump(300);
            if (how.Contains("full")) {
                long all = how.Contains("caption") ? 0x0F0000 : how.Contains("no style") ? 0 : 0xCF0000;
                var s = (long)GetWindowLongPtrW(w, -16); R was; GetWindowRect(w, out was);
                SetWindowLongPtrW(w, -16, (IntPtr)(s & ~all)); SetWindowPos(w, IntPtr.Zero, 0, 0, 1024, 768, 0x24); Pump(500);
                s = (long)GetWindowLongPtrW(w, -16); SetWindowLongPtrW(w, -16, (IntPtr)(s | all)); SetWindowPos(w, IntPtr.Zero, was.l, was.t, was.r - was.l, was.b - was.t, 0x24); Pump(500);
                if (how.Contains("again")) { ShowWindow(w, 1); Pump(100); }
            }
            var before = State(w); ShowWindow(w, 6); Pump(700); var away = State(w); log.Clear(); logs = true; ShowWindow(w, 9); Pump(700); logs = false;
            Console.WriteLine(how + ": " + before + " | away " + away + " | back " + State(w)); Console.WriteLine("    " + string.Join(" ", log));
            DestroyWindow(w); Pump(100);
        }
    }
}
'@
[T]::Go()
exit 0
