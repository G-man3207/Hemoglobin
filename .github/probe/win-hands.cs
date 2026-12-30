// The hands of somebody at a Windows, for win-window.ps1: [Hands]::Do(STEP...)
//   move X Y   click X Y [TIMES]   right X Y   middle X Y   down X Y   drag X Y   up X Y   wheel DX DY   xbutton N   by DX DY
//   fingers MANY (X Y X Y)...
//   key [ctrl+][shift+][alt+][win+]NAME   type TEXT   text TEXT   wait MS
// NAME can be the number that Windows has for the key, #DD, or that of its place on the keyboard, @0D.
// Places count from the upper left of the window in front, in pixels. `type` presses the keys of the American keyboard, `text` types signs without
// keys, as the panel for emoji does.
using System;
using System.Collections;
using System.Collections.Generic;
using System.Drawing;
using System.Drawing.Imaging;
using System.Runtime.InteropServices;
using System.Text;
using System.Threading;
using System.Windows.Forms;

public static class Hands {
    [StructLayout(LayoutKind.Sequential)] struct Mouse { public int x, y; public uint data, flags, time; public IntPtr more; }
    [StructLayout(LayoutKind.Sequential)] struct Key { public ushort key, scan; public uint flags, time; public IntPtr more; }
    [StructLayout(LayoutKind.Explicit)] struct Either { [FieldOffset(0)] public Mouse mouse; [FieldOffset(0)] public Key key; }
    [StructLayout(LayoutKind.Sequential)] struct Input { public uint kind; public Either it; }
    [StructLayout(LayoutKind.Sequential)] struct Rect { public int left, top, right, bottom; }
    [DllImport("user32", SetLastError = true)] static extern uint SendInput(uint count, Input[] all, int size);
    [DllImport("user32")] static extern bool SetCursorPos(int x, int y);
    [DllImport("user32")] static extern IntPtr GetForegroundWindow();
    [DllImport("user32")] static extern bool SetForegroundWindow(IntPtr w);
    [DllImport("user32")] static extern bool ShowWindow(IntPtr w, int how);
    [DllImport("user32")] static extern bool IsIconic(IntPtr w);
    [DllImport("user32", CharSet = CharSet.Unicode)] static extern IntPtr FindWindowW(string kind, string title);
    [DllImport("user32", CharSet = CharSet.Unicode)] static extern int GetWindowTextW(IntPtr w, StringBuilder text, int room);
    [DllImport("user32", CharSet = CharSet.Unicode)] static extern int GetClassNameW(IntPtr w, StringBuilder text, int room);
    [DllImport("dwmapi")] static extern int DwmGetWindowAttribute(IntPtr w, int what, out Rect r, int size);
    [DllImport("user32")] static extern bool GetWindowRect(IntPtr w, out Rect r);
    [DllImport("user32")] static extern short VkKeyScanW(char c);
    [DllImport("user32")] static extern uint MapVirtualKeyW(uint code, uint how);
    [DllImport("user32")] static extern IntPtr SetThreadDpiAwarenessContext(IntPtr c);
    [DllImport("user32")] static extern bool SetProcessDpiAwarenessContext(IntPtr c);
    [DllImport("user32")] static extern bool SystemParametersInfoW(uint what, int a, IntPtr b, uint how);
    [DllImport("user32", CharSet = CharSet.Unicode)] static extern IntPtr SendMessageTimeoutW(IntPtr w, uint what, IntPtr a, string b, uint how, uint ms, out IntPtr answer);
    [DllImport("user32")] static extern int GetSystemMetrics(int i);

    static IntPtr last;
    /// The window of ours: the one in front, or the last one that was.
    static IntPtr Ours() {
        var w = GetForegroundWindow(); var kind = new StringBuilder(100);
        GetClassNameW(w, kind, 100);
        if (kind.ToString() == "Hemoglobin") last = w; else if (last == IntPtr.Zero) last = FindWindowW("Hemoglobin", null);
        return last;
    }
    public static void Sharp() { SetProcessDpiAwarenessContext((IntPtr)(-4)); SetThreadDpiAwarenessContext((IntPtr)(-4)); }
    public static bool Find(string kind) { return FindWindowW(kind, null) != IntPtr.Zero; }
    public static string Title() { var t = new StringBuilder(2000); GetWindowTextW(Ours(), t, 2000); return t.ToString(); }
    /// Without the edges that nobody sees.
    public static Rectangle Place() { Rect r; SetThreadDpiAwarenessContext((IntPtr)(-4)); if (DwmGetWindowAttribute(Ours(), 9, out r, 16) != 0) GetWindowRect(Ours(), out r); return Rectangle.FromLTRB(r.left, r.top, r.right, r.bottom); }
    public static bool IsIconic() { return IsIconic(Ours()); }
    /// What kind of window is in front, and its title.
    public static string Front() { var w = GetForegroundWindow(); StringBuilder kind = new StringBuilder(100), title = new StringBuilder(200); GetClassNameW(w, kind, 100); GetWindowTextW(w, title, 200); return kind + ": " + title; }
    [DllImport("user32")] static extern int GetGuiResources(IntPtr process, int which);
    /// Everything for drawing and all windows, menus and the like that the process of our window has. That must not grow with time.
    public static string Things() { int id; GetWindowThreadProcessId(Ours(), out id); var p = System.Diagnostics.Process.GetProcessById(id); return string.Format("{0} for drawing, {1} others, {2} handles", GetGuiResources(p.Handle, 0), GetGuiResources(p.Handle, 1), p.HandleCount); }
    [StructLayout(LayoutKind.Sequential)] struct Placement { public int size, flags, shows, minX, minY, maxX, maxY; public Rect usual; }
    [DllImport("user32")] static extern bool GetWindowPlacement(IntPtr w, ref Placement p);
    [DllImport("user32")] static extern int GetWindowLongW(IntPtr w, int i);
    /// What Windows thinks of the window.
    public static string State() {
        var p = new Placement { size = 44 }; Rect r; GetWindowPlacement(last, ref p); GetWindowRect(last, out r);
        return string.Format("shows {0}, style {1:x}, at {2},{3} {4}x{5}, usually {6},{7} {8}x{9}", p.shows, GetWindowLongW(last, -16), r.left, r.top, r.right - r.left, r.bottom - r.top, p.usual.left, p.usual.top, p.usual.right - p.usual.left, p.usual.bottom - p.usual.top);
    }
    [DllImport("user32")] static extern IntPtr GetOpenClipboardWindow();
    [DllImport("user32")] static extern uint GetWindowThreadProcessId(IntPtr w, out int process);
    /// Who has the clipboard open, during so many milliseconds.
    public static string ClipboardUsers(int ms) {
        var seen = new List<string>(); var from = DateTime.Now;
        while ((DateTime.Now - from).TotalMilliseconds < ms) {
            var w = GetOpenClipboardWindow(); int id = 0; string now = "nobody";
            if (w != IntPtr.Zero) { GetWindowThreadProcessId(w, out id); var kind = new StringBuilder(100); GetClassNameW(w, kind, 100); now = System.Diagnostics.Process.GetProcessById(id).ProcessName + "/" + kind; }
            if (seen.Count == 0 || !seen[seen.Count - 1].EndsWith(now)) seen.Add((int)(DateTime.Now - from).TotalMilliseconds + " ms " + now);
            Rest(1);
        }
        return string.Join(", ", seen);
    }
    public static void Restore() { ShowWindow(Ours(), 9); SetForegroundWindow(Ours()); }
    public static void Changed() { IntPtr r; SendMessageTimeoutW((IntPtr)0xFFFF, 0x1A, IntPtr.Zero, "ImmersiveColorSet", 2, 2000, out r); }
    /// Windows move and grow with all that is in them, as people have it, and not as an outline.
    public static void WholeWindows() { SystemParametersInfoW(0x25, 1, IntPtr.Zero, 2); }
    /// So many steps larger than Windows recommends: 125 %, 150 %.
    public static void Scale(int steps) { SystemParametersInfoW(0x9F, steps, IntPtr.Zero, 1); }
    public static void Shot(string file) {
        SetThreadDpiAwarenessContext((IntPtr)(-4));
        using (var b = new Bitmap(GetSystemMetrics(78), GetSystemMetrics(79))) using (var g = Graphics.FromImage(b)) { g.CopyFromScreen(GetSystemMetrics(76), GetSystemMetrics(77), 0, 0, b.Size); Pointer(g); b.Save(file, ImageFormat.Png); }
    }
    [StructLayout(LayoutKind.Sequential)] struct Arrow { public int size, flags; public IntPtr shape; public int x, y; }
    [StructLayout(LayoutKind.Sequential)] struct Shape { public int isIcon, x, y; public IntPtr mask, colour; }
    [DllImport("user32")] static extern bool GetCursorInfo(ref Arrow a);
    [DllImport("user32")] static extern bool GetIconInfo(IntPtr i, out Shape s);
    [DllImport("user32")] static extern bool DrawIconEx(IntPtr dc, int x, int y, IntPtr i, int w, int h, int step, IntPtr brush, int how);
    /// Copies of the screen come without it, and Windows hides it as long as there is no mouse but only fingers.
    static void Pointer(Graphics g) {
        var a = new Arrow { size = Marshal.SizeOf(typeof(Arrow)) }; Shape s;
        if (!GetCursorInfo(ref a) || a.flags == 0 || !GetIconInfo(a.shape, out s)) return;
        var dc = g.GetHdc(); DrawIconEx(dc, a.x - s.x, a.y - s.y, a.shape, 0, 0, 0, IntPtr.Zero, 3); g.ReleaseHdc(dc);
    }

    /// Waits, but not as a program that hangs: whoever copies something waits for the one that did so before.
    static void Rest(int ms) { var until = DateTime.Now.AddMilliseconds(ms); do { Application.DoEvents(); Thread.Sleep(1); } while (DateTime.Now < until); }
    [DllImport("user32", CharSet = CharSet.Unicode)] static extern IntPtr LoadKeyboardLayoutW(string id, uint how);
    [DllImport("user32")] static extern bool PostMessageW(IntPtr w, uint what, IntPtr a, IntPtr b);
    /// Another keyboard for the window in front: 00000407 is the German one.
    static IntPtr layout = IntPtr.Zero;
    public static void Keyboard(string id) { layout = LoadKeyboardLayoutW(id, 1); PostMessageW(Ours(), 0x50, IntPtr.Zero, layout); Rest(500); }
    [DllImport("user32")] static extern uint MapVirtualKeyExW(uint code, uint how, IntPtr layout);

    static void Send(Input i) { SendInput(1, new[] { i }, Marshal.SizeOf(typeof(Input))); Thread.Sleep(15); }
    static void Press(uint flags, uint data = 0) { Send(new Input { kind = 0, it = new Either { mouse = new Mouse { flags = flags, data = data } } }); }
    /// A terminal in front is the one that GitHub runs all this in, and Ctrl+W would end it.
    static void MindTerminals() {
        var kind = new StringBuilder(100); GetClassNameW(GetForegroundWindow(), kind, 100);
        if (kind.ToString().StartsWith("CASCADIA") || kind.ToString() == "ConsoleWindowClass") throw new Exception("a terminal has the keyboard");
    }
    /// From 0x10000 on it is the place on the keyboard that counts, whatever is there.
    static void Strike(uint key, bool up) {
        if (!up) MindTerminals();
        if (key >= 0x10000) { Send(new Input { kind = 1, it = new Either { key = new Key { scan = (ushort)(key & 0xFF), flags = 8u | (up ? 2u : 0) | ((key & 0x100) != 0 ? 1u : 0) } } }); return; }
        bool more = key >= 0x21 && key <= 0x2E || key == 0x5B || key == 0xA3 || key == 0xA5;
        Send(new Input { kind = 1, it = new Either { key = new Key { key = (ushort)key, scan = (ushort)MapVirtualKeyW(key, 0), flags = (up ? 2u : 0) | (more ? 1u : 0) } } });
    }
    static readonly Dictionary<string, uint> KEYS = new Dictionary<string, uint> {
        { "ctrl", 0x11 }, { "shift", 0x10 }, { "alt", 0x12 }, { "win", 0x5B }, { "altgr", 0xA5 }, { "enter", 0x0D }, { "escape", 0x1B }, { "tab", 9 }, { "space", 0x20 }, { "backspace", 8 }, { "home", 0x24 }, { "end", 0x23 }, { "left", 0x25 },
        { "up", 0x26 }, { "right", 0x27 }, { "down", 0x28 }, { "delete", 0x2E }, { "insert", 0x2D }, { "pageup", 0x21 }, { "pagedown", 0x22 }, { "pause", 0x13 }, { "caps", 0x14 }, { "convert", 0x1C }, { "kanji", 0x19 },
    };
    static uint Code(string name) {
        uint n;
        if (KEYS.TryGetValue(name, out n)) return n;
        if (name.Length > 1 && name[0] == 'f' && uint.TryParse(name.Substring(1), out n)) return 0x6F + n;
        if (name.StartsWith("num") && uint.TryParse(name.Substring(3), out n)) return 0x60 + n;
        if (name.StartsWith("#")) return Convert.ToUInt32(name.Substring(1), 16);
        if (name.StartsWith("@")) return 0x10000 | Convert.ToUInt32(name.Substring(1), 16);
        return (uint)VkKeyScanW(name[0]) & 0xFF;
    }
    static void Combine(string all) {
        var names = all.Split('+');
        foreach (var x in names) Strike(Code(x), false);
        Array.Reverse(names);
        foreach (var x in names) Strike(Code(x), true);
    }
    static int x, y;
    static void To(int nx, int ny, int steps) {
        var r = Place();
        int fx = x, fy = y; x = r.Left + nx; y = r.Top + ny;
        for (int i = 1; i <= steps; i++) { SetCursorPos(fx + (x - fx) * i / steps, fy + (y - fy) * i / steps); Press(1); }
    }
    public static void Do(object[] words) {
        var all = new Queue<string>();
        foreach (var w in words) all.Enqueue(Convert.ToString(w));
        Func<int> number = () => int.Parse(all.Dequeue());
        SetThreadDpiAwarenessContext((IntPtr)(-4));
        while (all.Count > 0) {
            var step = all.Dequeue(); int n;
            switch (step) {
                case "move": To(number(), number(), 1); break;
                case "click": To(number(), number(), 1); int times = all.Count > 0 && int.TryParse(all.Peek(), out n) ? number() : 1; for (int i = 0; i < times; i++) { Press(2); Press(4); } break;
                case "right": To(number(), number(), 1); Press(8); Press(16); break;
                case "middle": To(number(), number(), 1); Press(32); Press(64); break;
                case "down": To(number(), number(), 1); Press(2); break;
                // While a window moves with the mouse, places still count from where it was.
                case "drag": { int nx = number(), ny = number(); var r = held; for (int i = 1; i <= 20; i++) { SetCursorPos(x + (r.Left + nx - x) * i / 20, y + (r.Top + ny - y) * i / 20); Press(1); } x = r.Left + nx; y = r.Top + ny; break; }
                case "up": number(); number(); Press(4); break;
                case "wheel": { int dx = number(), dy = number(); if (dx != 0) Press(0x1000, (uint)dx); if (dy != 0) Press(0x800, (uint)dy); break; }
                case "xbutton": { uint b = (uint)number(); Press(0x80, b); Press(0x100, b); break; }
                case "by": Send(new Input { kind = 0, it = new Either { mouse = new Mouse { x = number(), y = number(), flags = 1 } } }); break;
                case "key": Combine(all.Dequeue()); break;
                case "keydown": Strike(Code(all.Dequeue()), false); break;
                case "keyup": Strike(Code(all.Dequeue()), true); break;
                case "type": foreach (var c in all.Dequeue()) { int k = VkKeyScanW(c); bool shift = (k & 0x100) != 0; if (shift) Strike(0x10, false); Strike((uint)k & 0xFF, false); Strike((uint)k & 0xFF, true); if (shift) Strike(0x10, true); } break;
                case "text": foreach (var c in all.Dequeue()) foreach (var up in new[] { 0u, 2u }) Send(new Input { kind = 1, it = new Either { key = new Key { scan = c, flags = 4 | up } } }); break;
                case "wait": Rest(number()); break;
                case "fingers": { int many = number(); var p = new int[many * 4]; for (int i = 0; i < p.Length; i++) p[i] = number(); Fingers(p); break; }
                default: throw new Exception("What is " + step + "?");
            }
            if (step != "drag") held = Place();
        }
    }
    [DllImport("user32")] static extern bool InitializeTouchInjection(uint most, uint shows);
    [DllImport("user32", SetLastError = true)] static extern bool InjectTouchInput(uint count, byte[] all);
    static bool hasFingers;
    /// So many fingers go from X Y to X Y in a quarter of a second.
    static void Fingers(int[] p) {
        if (!hasFingers) hasFingers = InitializeTouchInjection(10, 1);
        var r = Place(); int many = p.Length / 4, steps = 15;
        for (int k = 0; k <= steps + 1; k++) {
            var all = new byte[144 * many];
            for (int i = 0; i < many; i++) {
                int t = Math.Min(k, steps), x = r.Left + p[i * 4] + (p[i * 4 + 2] - p[i * 4]) * t / steps, y = r.Top + p[i * 4 + 1] + (p[i * 4 + 3] - p[i * 4 + 1]) * t / steps;
                Action<int, int> put = (at, v) => BitConverter.GetBytes(v).CopyTo(all, 144 * i + at);
                // POINTER_TOUCH_INFO: a finger, its number, what it does, where, and how much of the glass it covers.
                put(0, 2); put(4, i); put(12, k == 0 ? 0x10006 : k > steps ? 0x40000 : 0x20006); put(32, x); put(36, y); put(100, 1);
                put(104, x - 2); put(108, y - 2); put(112, x + 2); put(116, y + 2);
            }
            if (!InjectTouchInput((uint)many, all) && k == 0) Console.WriteLine("no fingers: " + Marshal.GetLastWin32Error());
            Thread.Sleep(16);
        }
    }
    static Rectangle held;
    [ComImport, Guid("BCDE0395-E52F-467C-8E3D-C4579291692E")] class Devices { }
    [ComImport, Guid("A95664D2-9614-4F35-A746-DE8DB63617E6"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)] interface IDevices { int All(); [PreserveSig] int Default(int flow, int role, out IDevice device); }
    [ComImport, Guid("D666063F-1587-4E43-81F1-B948E807363F"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)] interface IDevice { [PreserveSig] int Activate(ref Guid what, int where, IntPtr with, [MarshalAs(UnmanagedType.IUnknown)] out object made); }
    [ComImport, Guid("C02216F6-8C67-4B5B-9D00-D008E73E0064"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)] interface IMeter { [PreserveSig] int Peak(out float value); }
    /// The loudest that goes to the speakers during so many milliseconds, from 0 to 1. -1: there are none.
    public static float Peak(int ms) {
        IDevice device; object made; var meter = typeof(IMeter).GUID; float most = 0;
        if (((IDevices)new Devices()).Default(0, 0, out device) != 0 || device.Activate(ref meter, 23, IntPtr.Zero, out made) != 0) return -1;
        for (var until = DateTime.Now.AddMilliseconds(ms); DateTime.Now < until; Thread.Sleep(10)) { float now; ((IMeter)made).Peak(out now); most = Math.Max(most, now); }
        return most;
    }
    /// Drags files or a text from a window of another program to a place in ours.
    public static void Drop(string[] files, string text, int nx, int ny) {
        var r = Place();
        var form = new Form { Text = "Another program", FormBorderStyle = FormBorderStyle.None, StartPosition = FormStartPosition.Manual, Bounds = new Rectangle(0, 0, 60, 60), TopMost = true };
        var data = files == null ? new DataObject(DataFormats.UnicodeText, text) : new DataObject(DataFormats.FileDrop, files);
        form.MouseDown += (o, e) => { Console.WriteLine("dropped with effect " + form.DoDragDrop(data, DragDropEffects.Copy | DragDropEffects.Link)); form.Close(); };
        form.Shown += (o, e) => new Thread(() => {
            SetCursorPos(30, 30); Thread.Sleep(300); Press(2);
            for (int i = 1; i <= 20; i++) { SetCursorPos(30 + (r.Left + nx - 30) * i / 20, 30 + (r.Top + ny - 30) * i / 20); Press(1); Thread.Sleep(20); }
            Thread.Sleep(300); Press(4);
        }).Start();
        Application.Run(form);
        SetForegroundWindow(Ours());
    }
}
