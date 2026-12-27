// What Windows tells about windows of others: which events come and how many while somebody does something, and what covers a window.
using System; using System.Collections.Generic; using System.Diagnostics; using System.Linq; using System.Runtime.InteropServices; using System.Text; using System.Threading; using System.Windows.Forms;
public static class Sees {
    delegate void Heard(IntPtr hook, uint what, IntPtr w, int of, int child, uint thread, uint time);
    delegate bool Each(IntPtr w, IntPtr more);
    [DllImport("user32")] static extern IntPtr SetWinEventHook(uint from, uint to, IntPtr module, Heard run, uint process, uint thread, uint flags);
    [DllImport("user32")] static extern bool UnhookWinEvent(IntPtr h);
    [DllImport("user32")] static extern uint GetWindowThreadProcessId(IntPtr w, out uint process);
    [DllImport("user32")] static extern bool IsWindowVisible(IntPtr w);
    [DllImport("user32")] static extern bool IsIconic(IntPtr w);
    [DllImport("user32")] static extern IntPtr GetForegroundWindow();
    [DllImport("user32")] static extern bool EnumWindows(Each run, IntPtr more);
    [DllImport("user32", CharSet = CharSet.Unicode)] static extern int GetClassNameW(IntPtr w, StringBuilder t, int room);
    [DllImport("user32", CharSet = CharSet.Unicode)] static extern int GetWindowTextW(IntPtr w, StringBuilder t, int room);
    [DllImport("user32")] static extern int GetWindowLongW(IntPtr w, int i);
    [DllImport("user32")] static extern int GetWindowRgnBox(IntPtr w, out Rect r);
    [DllImport("user32")] static extern bool GetLayeredWindowAttributes(IntPtr w, out uint key, out byte alpha, out uint flags);
    [DllImport("dwmapi")] static extern int DwmGetWindowAttribute(IntPtr w, int what, out Rect r, int size);
    [DllImport("dwmapi")] static extern int DwmGetWindowAttribute(IntPtr w, int what, out int r, int size);
    [StructLayout(LayoutKind.Sequential)] public struct Rect { public int left, top, right, bottom; }
    static readonly Dictionary<uint, string> NAMES = new Dictionary<uint, string> { {3,"foreground"},{4,"menu"},{5,"menu-end"},{6,"popup"},{7,"popup-end"},{8,"capture"},{9,"capture-end"},{0xA,"move"},{0xB,"move-end"},{0x14,"switch"},{0x15,"switch-end"},{0x16,"minimize"},{0x17,"minimize-end"},{0x20,"desktop"},
        {0x8000,"create"},{0x8001,"destroy"},{0x8002,"show"},{0x8003,"hide"},{0x8004,"reorder"},{0x8005,"focus"},{0x800A,"state"},{0x800B,"location"},{0x800C,"name"},{0x800E,"value"},{0x8017,"cloaked"},{0x8018,"uncloaked"} };
    static string Name(IntPtr w) { var k = new StringBuilder(80); GetClassNameW(w, k, 80); uint p; GetWindowThreadProcessId(w, out p); string of = "?"; try { of = Process.GetProcessById((int)p).ProcessName; } catch { } return of + "/" + k; }
    /// Hears all that comes for so many milliseconds while `act` runs on another thread, and counts it.
    static List<IntPtr> hooks = new List<IntPtr>(); static Heard keep; static Dictionary<string, int> count = new Dictionary<string, int>(); static List<string> first = new List<string>(); static Stopwatch clock;
    public static void Listen() {
        count.Clear(); first.Clear(); clock = Stopwatch.StartNew();
        keep = (h, what, w, of, child, thread, time) => {
            string kind; if (!NAMES.TryGetValue(what, out kind)) kind = what.ToString("x");
            string whom = of == 0 && child == 0 ? "window" : of == -9 ? "pointer" : of == -8 ? "caret" : "part";
            var key = kind + " of a " + whom + ", " + Name(w); int n; count.TryGetValue(key, out n); count[key] = n + 1;
            if (whom == "window" && first.Count < 60) first.Add(clock.ElapsedMilliseconds + " " + kind + " " + Name(w));
        };
        hooks.Add(SetWinEventHook(3, 0x20, IntPtr.Zero, keep, 0, 0, 0)); hooks.Add(SetWinEventHook(0x8001, 0x8018, IntPtr.Zero, keep, 0, 0, 0));
    }
    public static string Heard2(int ms) {
        var until = clock.ElapsedMilliseconds + ms; while (clock.ElapsedMilliseconds < until) { Application.DoEvents(); Thread.Sleep(1); }
        foreach (var h in hooks) UnhookWinEvent(h); hooks.Clear();
        return "    " + string.Join("; ", count.OrderByDescending(x => x.Value).Take(14).Select(x => x.Value + "x " + x.Key)) + "\n    in order: " + string.Join(" | ", first.Take(30));
    }
    /// All windows that could cover something, from above.
    public static string All() {
        var o = new StringBuilder();
        EnumWindows((w, m) => {
            if (!IsWindowVisible(w)) return true; Rect r; int cloaked; DwmGetWindowAttribute(w, 14, out cloaked, 4); if (DwmGetWindowAttribute(w, 9, out r, 16) != 0) r = new Rect(); Rect box; int rgn = GetWindowRgnBox(w, out box);
            uint key, flags; byte alpha; bool layered = GetLayeredWindowAttributes(w, out key, out alpha, out flags); var t = new StringBuilder(60); GetWindowTextW(w, t, 60);
            o.AppendFormat("    {0} '{1}' {2},{3} {4}x{5} style {6:x8} ex {7:x8}{8}{9}{10}{11}\n", Name(w), t, r.left, r.top, r.right - r.left, r.bottom - r.top, GetWindowLongW(w, -16), GetWindowLongW(w, -20), cloaked != 0 ? " CLOAKED " + cloaked : "", IsIconic(w) ? " put away" : "", rgn != 0 ? " region " + rgn : "", layered ? " alpha " + alpha + " flags " + flags : "");
            return true; }, IntPtr.Zero);
        return o.ToString();
    }
}
