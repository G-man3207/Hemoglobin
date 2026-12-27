// What Windows says about proxies, and how somebody sets them. [Way]::Says() is what browsers ask, [Way]::Set(FLAGS, PROXY, BYPASS, SCRIPT) what the settings of Windows do
// (flags: 1 direct, 2 a proxy, 4 a script, 8 looks for one by itself), [Way]::For(URL, SCRIPT) has Windows run a script.
using System; using System.Diagnostics; using System.Runtime.InteropServices;
public static class Way {
    [StructLayout(LayoutKind.Sequential)] struct Config { public int detect; public IntPtr script, proxy, bypass; }
    [DllImport("winhttp", SetLastError = true)] static extern bool WinHttpGetIEProxyConfigForCurrentUser(ref Config c);
    [DllImport("kernel32")] static extern IntPtr GlobalFree(IntPtr x);
    static string Text(IntPtr p) { if (p == IntPtr.Zero) return "nothing"; var s = "'" + Marshal.PtrToStringUni(p) + "'"; GlobalFree(p); return s; }
    public static string Says() {
        var c = new Config(); var t = Stopwatch.StartNew(); bool ok = WinHttpGetIEProxyConfigForCurrentUser(ref c); int e = Marshal.GetLastWin32Error(); double ms = t.Elapsed.TotalMilliseconds;
        return string.Format("{0}proxy {1}, not for {2}, script {3}, looks for one {4} ({5:0.00} ms)", ok ? "" : "FAILED " + e + " ", Text(c.proxy), Text(c.bypass), Text(c.script), c.detect, ms);
    }
    [StructLayout(LayoutKind.Sequential)] struct Option { public int what; public int pad; public IntPtr value; }
    [StructLayout(LayoutKind.Sequential)] struct List { public int size; public IntPtr connection; public int count, error; public IntPtr options; }
    [DllImport("wininet", SetLastError = true, CharSet = CharSet.Unicode)] static extern bool InternetSetOptionW(IntPtr session, int what, IntPtr value, int size);
    public static string Set(int flags, string proxy, string bypass, string script) {
        var all = new[] { new Option { what = 1, value = (IntPtr)flags }, new Option { what = 2, value = Marshal.StringToHGlobalUni(proxy ?? "") }, new Option { what = 3, value = Marshal.StringToHGlobalUni(bypass ?? "") }, new Option { what = 4, value = Marshal.StringToHGlobalUni(script ?? "") } };
        int size = Marshal.SizeOf(typeof(Option)); var at = Marshal.AllocHGlobal(size * 4); for (int i = 0; i < 4; i++) Marshal.StructureToPtr(all[i], at + i * size, false);
        var list = new List { count = 4, options = at }; list.size = Marshal.SizeOf(list); var p = Marshal.AllocHGlobal(list.size); Marshal.StructureToPtr(list, p, false);
        bool ok = InternetSetOptionW(IntPtr.Zero, 75, p, list.size); int e = Marshal.GetLastWin32Error(); InternetSetOptionW(IntPtr.Zero, 39, IntPtr.Zero, 0); InternetSetOptionW(IntPtr.Zero, 37, IntPtr.Zero, 0);
        return ok ? "set" : "NOT SET " + e;
    }
    [StructLayout(LayoutKind.Sequential)] struct Auto { public int flags, detect; public IntPtr script, reserved; public int more, signs; }
    [StructLayout(LayoutKind.Sequential)] struct Info { public int kind; public IntPtr proxy, bypass; }
    [DllImport("winhttp", SetLastError = true, CharSet = CharSet.Unicode)] static extern IntPtr WinHttpOpen(string agent, int access, string proxy, string bypass, int flags);
    [DllImport("winhttp", SetLastError = true, CharSet = CharSet.Unicode)] static extern bool WinHttpGetProxyForUrl(IntPtr session, string url, ref Auto a, out Info i);
    static IntPtr session;
    public static string For(string url, string script) {
        if (session == IntPtr.Zero) session = WinHttpOpen("hemo", 1, null, null, 0);
        var a = string.IsNullOrEmpty(script) ? new Auto { flags = 1, detect = 3 } : new Auto { flags = 2, script = Marshal.StringToHGlobalUni(script) }; Info i; var t = Stopwatch.StartNew();
        bool ok = WinHttpGetProxyForUrl(session, url, ref a, out i); int e = Marshal.GetLastWin32Error(); double ms = t.Elapsed.TotalMilliseconds;
        return ok ? string.Format("{0}: kind {1}, {2} ({3:0.00} ms)", url, i.kind, Text(i.proxy), ms) : string.Format("{0}: failed {1} ({2:0.00} ms)", url, e, ms);
    }
}
