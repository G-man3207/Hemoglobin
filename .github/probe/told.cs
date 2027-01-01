// told.exe NAME HOW LEVEL: a program that writes down what Windows says at a sign-out, and until when it lives (every 10 ms). HOW: none (no window at all), hidden, shown; askwait or block: takes 1.5 s for the question; endwait: takes 4 s for the end.
using System; using System.IO; using System.Text; using System.Threading; using System.Windows.Forms; using System.Runtime.InteropServices;
class Told : Form {
  [DllImport("kernel32")] static extern bool SetProcessShutdownParameters(uint level, uint how);
  [DllImport("user32", CharSet = CharSet.Unicode)] static extern bool ShutdownBlockReasonCreate(IntPtr w, string why);
  [DllImport("user32")] static extern bool ShutdownBlockReasonDestroy(IntPtr w);
  [DllImport("user32")] static extern int GetSystemMetrics(int which);
  static FileStream said, lives; static string how; static object one = new object();
  static string Now() { return DateTime.Now.ToString("HH:mm:ss.fff"); }
  static void Say(string s) { lock (one) { var b = Encoding.ASCII.GetBytes(Now() + " " + s + "\r\n"); said.Write(b, 0, b.Length); said.Flush(); } }
  protected override void SetVisibleCore(bool on) { if (how.Contains("hidden")) { if (!IsHandleCreated) CreateHandle(); on = false; } base.SetVisibleCore(on); }
  protected override void WndProc(ref Message m) {
    if (m.Msg == 0x11) { Say("is asked, 0x" + m.LParam.ToInt64().ToString("x") + " shutting down " + GetSystemMetrics(0x2000));
      if (how.Contains("block")) Say("  gives a reason " + ShutdownBlockReasonCreate(Handle, "Keeps your tabs"));
      if (how.Contains("askwait") || how.Contains("block")) Thread.Sleep(1500);
      if (how.Contains("block")) ShutdownBlockReasonDestroy(Handle);
      Say("  answers yes"); m.Result = (IntPtr)1; return; }
    if (m.Msg == 0x16) { Say("is told the end " + m.WParam + " 0x" + m.LParam.ToInt64().ToString("x")); if (how.Contains("endwait")) for (int i = 1; i <= 40; i++) { Thread.Sleep(100); if (i % 10 == 0) Say("  still there after " + i / 10 + " s"); } Say("  answers"); m.Result = (IntPtr)0; return; }
    if (m.Msg == 0x10 || m.Msg == 0x2 || m.Msg == 0x82) Say("message 0x" + m.Msg.ToString("x"));
    base.WndProc(ref m);
  }
  [STAThread] static void Main(string[] a) {
    how = a[1]; said = new FileStream("C:\\remote\\out\\told-" + a[0] + ".txt", FileMode.Append, FileAccess.Write, FileShare.ReadWrite); lives = new FileStream("C:\\remote\\out\\lives-" + a[0] + ".txt", FileMode.Create, FileAccess.Write, FileShare.ReadWrite);
    uint level = Convert.ToUInt32(a[2], 16); Say("begins: " + how + ", level " + a[2] + (level == 0x280 ? "" : " " + SetProcessShutdownParameters(level, 1)));
    AppDomain.CurrentDomain.ProcessExit += delegate { Say("ends by itself"); };
    var t = new Thread(delegate() { while (true) { var b = Encoding.ASCII.GetBytes(Now()); lives.Seek(0, SeekOrigin.Begin); lives.Write(b, 0, b.Length); lives.Flush(); Thread.Sleep(10); } }); t.IsBackground = true; t.Start();
    if (how.Contains("none")) Thread.Sleep(600000); else Application.Run(new Told { Text = a[0], Width = 420, Height = 160 });
  }
}
