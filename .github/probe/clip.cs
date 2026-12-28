using System; using System.Collections.Generic; using System.Drawing; using System.IO; using System.Runtime.InteropServices; using System.Text; using System.Threading; using System.Windows.Forms; using C = System.Runtime.InteropServices.ComTypes;
/// What lies on the clipboard, by the names of its formats and how many bytes.
public static class Clip {
  [DllImport("user32")] static extern bool OpenClipboard(IntPtr w); [DllImport("user32")] static extern bool CloseClipboard(); [DllImport("user32")] static extern uint EnumClipboardFormats(uint f); [DllImport("user32", CharSet = CharSet.Unicode)] static extern int GetClipboardFormatNameW(uint f, StringBuilder t, int n);
  [DllImport("user32")] static extern IntPtr GetClipboardData(uint f); [DllImport("kernel32")] static extern IntPtr GlobalSize(IntPtr m); [DllImport("user32", CharSet = CharSet.Unicode)] public static extern uint RegisterClipboardFormatW(string n);
  static readonly string[] NAMES = { "", "TEXT", "BITMAP", "METAFILEPICT", "SYLK", "DIF", "TIFF", "OEMTEXT", "DIB", "PALETTE", "PENDATA", "RIFF", "WAVE", "UNICODETEXT", "ENHMETAFILE", "HDROP", "LOCALE", "DIBV5" };
  public static string Name(uint f) { if (f < NAMES.Length) return NAMES[f]; var t = new StringBuilder(200); return GetClipboardFormatNameW(f, t, 200) > 0 ? t.ToString() : "#" + f; }
  public static string Formats() {
    for (int i = 0; i < 40 && !OpenClipboard(IntPtr.Zero); i++) Thread.Sleep(25);
    var o = new List<string>(); for (uint f = EnumClipboardFormats(0); f != 0 && o.Count < 60; f = EnumClipboardFormats(f)) { var s = Name(f); if (f != 2 && f != 3 && f != 9 && f != 14) { var m = GetClipboardData(f); if (m != IntPtr.Zero) s += " " + GlobalSize(m); } o.Add(s); }
    CloseClipboard(); return string.Join(", ", o.ToArray()); }
  [DllImport("user32", CharSet = CharSet.Unicode)] public static extern IntPtr FindWindowW(string k, string t); [DllImport("user32")] static extern bool SetForegroundWindow(IntPtr w); [DllImport("user32")] static extern bool ShowWindow(IntPtr w, int how); [DllImport("user32")] static extern void keybd_event(byte k, byte s, uint f, IntPtr m); [DllImport("user32")] public static extern bool MoveWindow(IntPtr w, int x, int y, int a, int b, bool r); [DllImport("user32")] public static extern IntPtr GetForegroundWindow();
  public static void Hide() { foreach (var k in new[] { "CASCADIA_HOSTING_WINDOW_CLASS", "ConsoleWindowClass" }) { var t = FindWindowW(k, null); if (t != IntPtr.Zero) ShowWindow(t, 6); } }
  public static bool Front(IntPtr w) { if (w == IntPtr.Zero) return false; keybd_event(0xE8, 0, 0, IntPtr.Zero); ShowWindow(w, 9); SetForegroundWindow(w); keybd_event(0xE8, 0, 2, IntPtr.Zero); Thread.Sleep(500); return GetForegroundWindow() == w; }
  [DllImport("user32")] static extern bool SetCursorPos(int x, int y); [DllImport("user32")] static extern void mouse_event(uint f, int x, int y, int d, IntPtr m);
  /// On the screen, wherever windows are. A step to the side makes every program hear of it.
  public static void Move(int x, int y) { SetCursorPos(x, y); mouse_event(1, 1, 0, 0, IntPtr.Zero); Thread.Sleep(15); SetCursorPos(x, y); Rest(25); }
  public static void Down() { mouse_event(2, 0, 0, 0, IntPtr.Zero); Rest(150); } public static void Up() { mouse_event(4, 0, 0, 0, IntPtr.Zero); Rest(300); } public static void Click(int x, int y) { Move(x, y); mouse_event(2, 0, 0, 0, IntPtr.Zero); mouse_event(4, 0, 0, 0, IntPtr.Zero); Rest(300); }
  public static void Rest(int ms) { var until = DateTime.Now.AddMilliseconds(ms); do { Application.DoEvents(); Thread.Sleep(2); } while (DateTime.Now < until); }
  public static void Drag(int x, int y, int a, int b) { Move(x, y); Down(); for (int i = 1; i <= 20; i++) Move(x + (a - x) * i / 20, y + (b - y) * i / 20); Rest(500); Up(); Rest(700); }
  /// The same beside a thread that is busy with giving something.
  public static void DragMeanwhile(int x, int y, int a, int b) { var t = new Thread(() => { Thread.Sleep(600); for (int i = 1; i <= 25; i++) { SetCursorPos(x + (a - x) * i / 25, y + (b - y) * i / 25); mouse_event(1, 1, 0, 0, IntPtr.Zero); Thread.Sleep(40); } Thread.Sleep(600); mouse_event(4, 0, 0, 0, IntPtr.Zero); }); t.IsBackground = true; t.Start(); }
  public static void Key(byte k) { keybd_event(k, 0, 0, IntPtr.Zero); Thread.Sleep(30); keybd_event(k, 0, 2, IntPtr.Zero); }
}
/// Files that are nowhere on the disk, as classic Outlook gives attachments: FileGroupDescriptorW names them, FileContents has the bytes of each as a stream.
public class Virtual : C.IDataObject {
  [DllImport("shlwapi")] static extern IntPtr SHCreateMemStream(byte[] b, int n); [DllImport("shell32")] static extern int SHCreateStdEnumFmtEtc(int n, C.FORMATETC[] f, out C.IEnumFORMATETC e); [DllImport("kernel32")] static extern IntPtr GlobalAlloc(uint how, IntPtr n); [DllImport("kernel32")] static extern IntPtr GlobalLock(IntPtr m); [DllImport("kernel32")] static extern bool GlobalUnlock(IntPtr m); [DllImport("ole32")] static extern int OleSetClipboard(C.IDataObject d);
  readonly string[] names; readonly byte[][] bytes; readonly short group = (short)Clip.RegisterClipboardFormatW("FileGroupDescriptorW"), contents = (short)Clip.RegisterClipboardFormatW("FileContents"); public string Asked = "";
  public Virtual(string[] n, string[] b) { names = n; bytes = new byte[b.Length][]; for (int i = 0; i < b.Length; i++) bytes[i] = Encoding.UTF8.GetBytes(b[i]); }
  byte[] Group() { var m = new MemoryStream(); var w = new BinaryWriter(m); w.Write(names.Length); for (int i = 0; i < names.Length; i++) { w.Write(0x4040); w.Write(new byte[16 + 8 + 8 + 4 + 24]); w.Write(0); w.Write(bytes[i].Length); var t = new byte[520]; Encoding.Unicode.GetBytes(names[i]).CopyTo(t, 0); w.Write(t); } return m.ToArray(); }
  static IntPtr Memory(byte[] b) { var m = GlobalAlloc(2, (IntPtr)b.Length); Marshal.Copy(b, 0, GlobalLock(m), b.Length); GlobalUnlock(m); return m; }
  public int QueryGetData(ref C.FORMATETC f) { return f.cfFormat == group || f.cfFormat == contents ? 0 : unchecked((int)0x80040064); }
  public void GetData(ref C.FORMATETC f, out C.STGMEDIUM m) { m = new C.STGMEDIUM(); Asked += (f.cfFormat == contents ? "contents " + f.lindex : f.cfFormat == group ? "group" : Clip.Name((ushort)f.cfFormat)) + "; ";
    if (f.cfFormat == group && (f.tymed & C.TYMED.TYMED_HGLOBAL) != 0) { m.tymed = C.TYMED.TYMED_HGLOBAL; m.unionmember = Memory(Group()); return; }
    if (f.cfFormat == contents && (f.tymed & C.TYMED.TYMED_ISTREAM) != 0) { int i = Math.Max(0, f.lindex); m.tymed = C.TYMED.TYMED_ISTREAM; m.unionmember = SHCreateMemStream(bytes[i], bytes[i].Length); return; }
    Marshal.ThrowExceptionForHR(unchecked((int)0x80040064)); }
  public C.IEnumFORMATETC EnumFormatEtc(C.DATADIR d) { if (d != C.DATADIR.DATADIR_GET) throw new NotImplementedException(); var all = new[] { new C.FORMATETC { cfFormat = group, dwAspect = C.DVASPECT.DVASPECT_CONTENT, lindex = -1, tymed = C.TYMED.TYMED_HGLOBAL }, new C.FORMATETC { cfFormat = contents, dwAspect = C.DVASPECT.DVASPECT_CONTENT, lindex = -1, tymed = C.TYMED.TYMED_ISTREAM } }; C.IEnumFORMATETC e; SHCreateStdEnumFmtEtc(all.Length, all, out e); return e; }
  public void GetDataHere(ref C.FORMATETC f, ref C.STGMEDIUM m) { throw new NotImplementedException(); } public int GetCanonicalFormatEtc(ref C.FORMATETC a, out C.FORMATETC b) { b = a; return 0x40130; } public void SetData(ref C.FORMATETC f, ref C.STGMEDIUM m, bool r) { throw new NotImplementedException(); }
  public int DAdvise(ref C.FORMATETC f, C.ADVF a, C.IAdviseSink s, out int c) { c = 0; return unchecked((int)0x80040003); } public void DUnadvise(int c) { } public int EnumDAdvise(out C.IEnumSTATDATA e) { e = null; return unchecked((int)0x80040003); }
}
/// A small window that things are dragged from, or onto: then it says what came.
public class Tray : Form {
  readonly C.IDataObject gives; public string Came = ""; public Tray(C.IDataObject d) { gives = d; FormBorderStyle = FormBorderStyle.None; StartPosition = FormStartPosition.Manual; Bounds = new Rectangle(4, 640, 160, 90); TopMost = true; BackColor = Color.Orange; AllowDrop = d == null; }
  protected override void OnMouseDown(MouseEventArgs e) { if (gives != null) { var r = DoDragDrop(gives, DragDropEffects.Copy); Came = "the other one did: " + r; } }
  protected override void OnDragEnter(DragEventArgs e) { e.Effect = e.AllowedEffect & DragDropEffects.Copy; if (e.Effect == 0) e.Effect = e.AllowedEffect & DragDropEffects.Link; }
  protected override void OnDragDrop(DragEventArgs e) { var o = new List<string>(); foreach (var f in e.Data.GetFormats(false)) { string s = f; try { var x = e.Data.GetData(f, false); var t = x as string; var m = x as MemoryStream; var a = x as string[]; s += t != null ? " '" + Cut(t) + "'" : a != null ? " [" + string.Join(", ", a) + "]" : m != null ? " " + m.Length + " b" + (f.StartsWith("UniformResourceLocatorW") || f == "chromium/x-renderer-taint" ? " '" + Encoding.Unicode.GetString(m.ToArray()).TrimEnd('\0') + "'" : "") : x == null ? " nothing" : " " + x.GetType().Name; } catch (Exception z) { s += " " + z.GetType().Name; } o.Add(s); } Came = "effect " + e.AllowedEffect + ": " + string.Join(" | ", o.ToArray()); }
  static string Cut(string t) { t = t.Replace("\r", "\\r").Replace("\n", "\\n"); return t.Length > 160 ? t.Substring(0, 160) + "…" : t; }
}
