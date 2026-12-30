// One visit after another, as Eye sees them: Visit.Go types nothing, it presses Enter and waits until the window has another title and words of another page.
using System; using System.Diagnostics; using System.Drawing; using System.Drawing.Imaging; using System.Runtime.InteropServices; using System.Text; using System.Threading;
public static class Visit {
  [DllImport("user32", CharSet = CharSet.Unicode)] static extern int GetWindowTextW(IntPtr w, StringBuilder t, int n); [DllImport("user32")] static extern void keybd_event(byte k, byte s, uint f, IntPtr e); [DllImport("user32")] public static extern IntPtr GetForegroundWindow(); [DllImport("user32")] static extern uint SendMessageTimeoutW(IntPtr w, uint m, IntPtr a, IntPtr b, uint how, uint ms, out IntPtr got);
  public static string Title(IntPtr w) { var t = new StringBuilder(600); GetWindowTextW(w, t, 600); return t.ToString(); }
  static Bitmap b = new Bitmap(1180, 600, PixelFormat.Format32bppRgb); static Graphics g = Graphics.FromImage(b); static int[] all = new int[1180 * 600];
  static long Look(out bool one) { g.CopyFromScreen(110, 170, 0, 0, b.Size); var d = b.LockBits(new Rectangle(0, 0, 1180, 600), ImageLockMode.ReadOnly, b.PixelFormat); Marshal.Copy(d.Scan0, all, 0, all.Length); b.UnlockBits(d); long h = 17; one = true; int first = all[0] & 0xFFFFFF; for (int i = 0; i < all.Length; i += 3) { int p = all[i] & 0xFFFFFF; if (p != first) one = false; h = h * 31 + p; } return h; }
  static long before; static string was; static Stopwatch c; public static int Titled, Words;
  public static void Note(IntPtr w) { bool one; before = Look(out one); was = Title(w); }
  public static void Press(byte key) { c = Stopwatch.StartNew(); Titled = Words = -1; keybd_event(key, 0, 0, IntPtr.Zero); Thread.Sleep(8); keybd_event(key, 0, 2, IntPtr.Zero); }
  /// Until so many ms after the key. True: the page is there.
  public static bool Until(IntPtr w, int most) { bool one; while (Words < 0 && c.ElapsedMilliseconds < most) { if (Titled < 0 && Title(w) != was) Titled = (int)c.ElapsedMilliseconds; if (Titled >= 0) { long h = Look(out one); if (h != before && !one) Words = (int)c.ElapsedMilliseconds; } Thread.Sleep(15); } return Words >= 0; }
  public static int Now() { return (int)c.ElapsedMilliseconds; }
  /// Whether the window answers, and after how many ms.
  public static int Answers(IntPtr w) { IntPtr got; var t = Stopwatch.StartNew(); return SendMessageTimeoutW(w, 0, IntPtr.Zero, IntPtr.Zero, 2, 5000, out got) != 0 ? (int)t.ElapsedMilliseconds : -1; }
}
