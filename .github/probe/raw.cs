// A bare window that writes down what Windows sends it for a pen.
using System; using System.Drawing; using System.Runtime.InteropServices; using System.Text; using System.Threading; using System.Windows.Forms;
public class Raw : Form {
    [DllImport("user32")] static extern bool GetPointerPenInfo(uint id, byte[] into);
    [DllImport("user32")] static extern bool GetPointerType(uint id, out int kind);
    [DllImport("user32")] static extern IntPtr GetMessageExtraInfo();
    [DllImport("user32")] static extern short GetAsyncKeyState(int key);
    [DllImport("user32")] static extern short GetKeyState(int key);
    [DllImport("user32", CharSet = CharSet.Unicode)] static extern bool SetPropW(IntPtr w, string name, IntPtr value);
    [DllImport("user32")] static extern IntPtr GetCapture();
    [DllImport("user32")] public static extern IntPtr SetThreadDpiAwarenessContext(IntPtr c);
    static StringBuilder said = new StringBuilder(); static long began = Environment.TickCount; string last = ""; int same;
    /// 0: a usual window. 1 and 2: what is ours is all title, and moves the window as hemo does: once the pen has gone 3 pixels it asks to be moved, after waiting for the button by GetAsyncKeyState (1) or by GetKeyState (2).
    public static int Strip; bool pressed, asked; int fromX, fromY;
    [StructLayout(LayoutKind.Sequential)] struct Msg { public IntPtr w; public uint what; public IntPtr a, b; public uint time; public int x, y; }
    [DllImport("user32")] static extern int GetMessageW(out Msg m, IntPtr w, uint a, uint b);
    [DllImport("user32")] static extern IntPtr DispatchMessageW(ref Msg m);
    [DllImport("user32")] static extern bool PostMessageW(IntPtr w, uint what, IntPtr a, IntPtr b);
    [DllImport("user32")] static extern bool ReleaseCapture();
    [DllImport("user32")] static extern IntPtr SetCapture(IntPtr w);
    static bool Now(int key) { return ((Strip == 1 ? GetAsyncKeyState(key) : GetKeyState(key)) & 0x8000) != 0; }
    static string Called(int m) { switch (m) { case 0x241: return "NCPOINTERUPDATE"; case 0x242: return "NCPOINTERDOWN"; case 0x243: return "NCPOINTERUP"; case 0x245: return "POINTERUPDATE"; case 0x246: return "POINTERDOWN"; case 0x247: return "POINTERUP"; case 0x249: return "POINTERENTER"; case 0x24A: return "POINTERLEAVE"; case 0x24B: return "POINTERACTIVATE"; case 0x24C: return "POINTERCAPTURECHANGED"; case 0x200: return "MOUSEMOVE"; case 0x201: return "LBUTTONDOWN"; case 0x202: return "LBUTTONUP"; case 0x203: return "LBUTTONDBLCLK"; case 0x204: return "RBUTTONDOWN"; case 0x205: return "RBUTTONUP"; case 0xA0: return "NCMOUSEMOVE"; case 0xA1: return "NCLBUTTONDOWN"; case 0xA2: return "NCLBUTTONUP"; case 0x7B: return "CONTEXTMENU"; case 0x231: return "ENTERSIZEMOVE"; case 0x232: return "EXITSIZEMOVE"; case 0x215: return "CAPTURECHANGED"; case 0x2CC: return "QUERYSYSTEMGESTURESTATUS"; case 0x112: return "SYSCOMMAND"; case 0x21: return "MOUSEACTIVATE"; default: return null; } }
    void Note(string what) { lock (said) { if (what == last) { same++; return; } if (same > 0) said.Append(" x" + (same + 1)); last = what; same = 0; said.Append("\n  " + (Environment.TickCount - began) + " " + what); } }
    protected override void WndProc(ref Message m) {
        if (Strip > 0) {
            int px = (short)(m.LParam.ToInt64() & 0xFFFF), py = (short)(m.LParam.ToInt64() >> 16 & 0xFFFF);
            if (m.Msg == 0x246) { pressed = true; asked = false; fromX = px; fromY = py; SetCapture(Handle); }
            if (m.Msg == 0x247) pressed = false;
            if (m.Msg == 0x245 && pressed && !asked && Math.Abs(px - fromX) + Math.Abs(py - fromY) > 3) { asked = true; var h = Handle; new Thread(() => { Thread.Sleep(3); PostMessageW(h, 0x8001, IntPtr.Zero, IntPtr.Zero); }).Start(); }
            if (m.Msg == 0x8001) {
                Msg x; Note("asked to move | button " + ((GetAsyncKeyState(1) & 0x8000) != 0 ? "down" : "up"));
                while (pressed && !Now(1) && GetMessageW(out x, IntPtr.Zero, 0, 0) > 0) DispatchMessageW(ref x);
                Note("moves | pressed " + pressed); if (pressed) { ReleaseCapture(); PostMessageW(Handle, 0x112, (IntPtr)0xF012, IntPtr.Zero); }
                return;
            }
            if (m.Msg >= 0x200 && m.Msg <= 0x20E && (GetMessageExtraInfo().ToInt64() & 0xFFFFFF80) == 0xFF515700) { Note("(" + Called(m.Msg) + " by the pen, not passed on)"); return; }
        }
        var name = Called(m.Msg);
        if (name == null) { base.WndProc(ref m); return; }
        var s = name; int kind = 0; uint id = (uint)m.WParam.ToInt64() & 0xFFFF;
        if (m.Msg >= 0x241 && m.Msg <= 0x24A) { GetPointerType(id, out kind); var b = new byte[120]; if (kind == 3 && GetPointerPenInfo(id, b)) s += " does " + BitConverter.ToInt32(b, 12).ToString("x") + " change " + BitConverter.ToInt32(b, 88) + " pen " + BitConverter.ToInt32(b, 96).ToString("x") + " says " + BitConverter.ToInt32(b, 100).ToString("x") + (BitConverter.ToInt32(b, 104) > 0 ? " pressed" : " free") + " wparam " + ((m.WParam.ToInt64() >> 16) & 0xFFFF).ToString("x"); else s += " kind " + kind; }
        else s += " w " + m.WParam.ToInt64().ToString("x") + " extra " + GetMessageExtraInfo().ToInt64().ToString("x");
        var before = (GetAsyncKeyState(1) & 0x8000) != 0;
        base.WndProc(ref m);
        Note(s + " | button " + (before ? "down" : "up") + " -> " + ((GetAsyncKeyState(1) & 0x8000) != 0 ? "down" : "up") + ", here " + ((GetKeyState(1) & 0x8000) != 0 ? "down" : "up") + ", capture " + (GetCapture() == Handle ? "ours" : GetCapture() == IntPtr.Zero ? "none" : "other"));
    }
    static Raw form;
    public static IntPtr Open(bool property) {
        var ready = new ManualResetEvent(false); IntPtr h = IntPtr.Zero;
        var t = new Thread(() => { SetThreadDpiAwarenessContext((IntPtr)(-4)); form = new Raw { Text = "Raw", StartPosition = FormStartPosition.Manual, Bounds = new Rectangle(100, 100, 700, 500), TopMost = true }; form.Shown += (o, e) => { h = form.Handle; if (property) SetPropW(h, "MicrosoftTabletPenServiceProperty", (IntPtr)1); ready.Set(); }; Application.Run(form); });
        t.SetApartmentState(ApartmentState.STA); t.IsBackground = true; t.Start(); ready.WaitOne(); return h;
    }
    public static string Said() { lock (said) { if (form != null && form.same > 0) { said.Append(" x" + (form.same + 1)); form.same = 0; } var s = said.ToString(); said.Clear(); form.last = ""; return s; } }
    public static string Place() { return form.Bounds.ToString(); }
    public static void Shut() { form.Invoke((Action)(() => form.Close())); }
}
