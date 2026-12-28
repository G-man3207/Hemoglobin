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
    public static bool Eats;
    static string Called(int m) { switch (m) { case 0x241: return "NCPOINTERUPDATE"; case 0x242: return "NCPOINTERDOWN"; case 0x243: return "NCPOINTERUP"; case 0x245: return "POINTERUPDATE"; case 0x246: return "POINTERDOWN"; case 0x247: return "POINTERUP"; case 0x249: return "POINTERENTER"; case 0x24A: return "POINTERLEAVE"; case 0x24B: return "POINTERACTIVATE"; case 0x24C: return "POINTERCAPTURECHANGED"; case 0x200: return "MOUSEMOVE"; case 0x201: return "LBUTTONDOWN"; case 0x202: return "LBUTTONUP"; case 0x203: return "LBUTTONDBLCLK"; case 0x204: return "RBUTTONDOWN"; case 0x205: return "RBUTTONUP"; case 0xA0: return "NCMOUSEMOVE"; case 0xA1: return "NCLBUTTONDOWN"; case 0xA2: return "NCLBUTTONUP"; case 0x7B: return "CONTEXTMENU"; case 0x231: return "ENTERSIZEMOVE"; case 0x232: return "EXITSIZEMOVE"; case 0x215: return "CAPTURECHANGED"; case 0x2CC: return "QUERYSYSTEMGESTURESTATUS"; case 0x112: return "SYSCOMMAND"; case 0x21: return "MOUSEACTIVATE"; default: return null; } }
    void Note(string what) { lock (said) { if (what == last) { same++; return; } if (same > 0) said.Append(" x" + (same + 1)); last = what; same = 0; said.Append("\n  " + (Environment.TickCount - began) + " " + what); } }
    protected override void WndProc(ref Message m) {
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
