# For more-part.ps1: another program that takes whatever is dropped on it and says what that was, and the display for media.
Add-Type -ReferencedAssemblies System.Windows.Forms, System.Drawing -TypeDefinition @'
using System; using System.Drawing; using System.IO; using System.Runtime.InteropServices; using System.Text; using System.Threading; using System.Windows.Forms;
public static class Taker {
    static StringBuilder said = new StringBuilder(); static Form form;
    static string Read(IDataObject d, string kind) {
        try { var x = d.GetData(kind); if (x == null) return "nothing"; var s = x as string; if (s != null) return s; var all = x as string[]; if (all != null) return string.Join("; ", all);
            var m = x as MemoryStream; if (m != null) { var b = m.ToArray(); var t = kind.EndsWith("W") ? Encoding.Unicode.GetString(b, kind.StartsWith("FileGroup") ? 76 : 0, Math.Min(b.Length - (kind.StartsWith("FileGroup") ? 76 : 0), 200)) : Encoding.UTF8.GetString(b, 0, Math.Min(b.Length, 200)); return t.Split('\0')[0] + " (" + b.Length + " bytes)"; } return x.GetType().Name; } catch (Exception e) { return e.Message; }
    }
    public static void Open(int x, int y, int w, int h) {
        var ready = new ManualResetEvent(false);
        var t = new Thread(() => {
            form = new Form { Text = "Takes all", FormBorderStyle = FormBorderStyle.None, StartPosition = FormStartPosition.Manual, Bounds = new Rectangle(x, y, w, h), TopMost = true, BackColor = Color.LightGreen, AllowDrop = true, ShowInTaskbar = false };
            form.DragEnter += (o, e) => { e.Effect = e.AllowedEffect & DragDropEffects.Copy; said.Append("[enters: " + e.AllowedEffect + "] "); };
            form.DragLeave += (o, e) => said.Append("[leaves] ");
            form.DragDrop += (o, e) => { said.Append("[dropped: " + string.Join(", ", e.Data.GetFormats(false)) + "] ");
                foreach (var k in new[] { "UnicodeText", "HTML Format", "UniformResourceLocatorW", "FileDrop", "FileGroupDescriptorW", "FileContents" }) if (e.Data.GetDataPresent(k, false)) said.Append("\n    " + k + " = " + Read(e.Data, k).Replace("\r\n", "\\r\\n")); };
            form.Shown += (o, e) => ready.Set(); Application.Run(form);
        }); t.SetApartmentState(ApartmentState.STA); t.IsBackground = true; t.Start(); ready.WaitOne();
    }
    public static string Said() { var s = said.ToString(); said.Clear(); return s; }
    public static void Close() { form.Invoke((Action)(() => form.Close())); }
    [DllImport("user32", CharSet = CharSet.Unicode)] static extern IntPtr FindWindowW(string kind, string title);
    [DllImport("user32")] static extern bool SetWindowPos(IntPtr w, IntPtr after, int x, int y, int cx, int cy, uint how);
    [DllImport("user32")] static extern bool PostMessageW(IntPtr w, uint what, IntPtr a, IntPtr b);
    [DllImport("user32")] static extern bool SetForegroundWindow(IntPtr w);
    /// Puts the first window of this kind there, above all others.
    public static bool Put(string kind, int x, int y, int w, int h) { var at = FindWindowW(kind, null); return at != IntPtr.Zero && SetWindowPos(at, (IntPtr)(-1), x, y, w, h, 0x50); }
    /// The same without a change of what lies over what.
    public static void Shape(string kind, int x, int y, int w, int h) { SetWindowPos(FindWindowW(kind, null), IntPtr.Zero, x, y, w, h, 0x14); }
    public static void End(string kind) { var at = FindWindowW(kind, null); if (at != IntPtr.Zero) PostMessageW(at, 0x10, IntPtr.Zero, IntPtr.Zero); }
    public static void Front(string kind) { SetForegroundWindow(FindWindowW(kind, null)); }
}
'@
Add-Type -AssemblyName System.Runtime.WindowsRuntime
$AsTask = ([System.WindowsRuntimeSystemExtensions].GetMethods() | Where-Object { $_.Name -eq 'AsTask' -and $_.GetParameters().Count -eq 1 -and $_.GetParameters()[0].ParameterType.Name -eq 'IAsyncOperation`1' })[0]
function await($op, $type) { $t = $AsTask.MakeGenericMethod($type).Invoke($null, @($op)); $null = $t.Wait(5000); $t.Result }
$Media = [Windows.Media.Control.GlobalSystemMediaTransportControlsSessionManager, Windows.Media.Control, ContentType = WindowsRuntime]
function session { @((await ($Media::RequestAsync()) $Media).GetSessions())[0] }
function plays($what) {
    $s = session; if (-not $s) { return "$what`: nothing plays" }
    $p = await ($s.TryGetMediaPropertiesAsync()) ([Windows.Media.Control.GlobalSystemMediaTransportControlsSessionMediaProperties, Windows.Media.Control, ContentType = WindowsRuntime]); $i = $s.GetPlaybackInfo(); $c = $i.Controls
    "$what`: $($i.PlaybackStatus) '$($p.Title)' by '$($p.Artist)' on '$($p.AlbumTitle)', of $($s.SourceAppUserModelId); play $($c.IsPlayEnabled), pause $($c.IsPauseEnabled), next $($c.IsNextEnabled), previous $($c.IsPreviousEnabled)"
}
$Toasts = [Windows.UI.Notifications.ToastNotificationManager, Windows.UI.Notifications, ContentType = WindowsRuntime]
function toasts($what) { "$what`: $(($Toasts::History.GetHistory('Hemoglobin') | ForEach-Object { "$($_.Tag)/$($_.Group) $($_.Content.GetXml())" }) -join "`n    ")" }
# 150 % is there only on a larger screen than the 1024x768 that these machines begin with.
Add-Type @"
using System; using System.Runtime.InteropServices; using System.Collections.Generic;
public static class Glass {
  [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)] public struct Mode {
    [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string name; public short version, driver, size, extra; public int fields, x, y, turned, fixedOut; public short color, duplex, yres, tt, collate;
    [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string form; public short logPixels; public int bits, width, height, flags, rate, a, b, c, d, e, f, g, h; }
  [DllImport("user32", CharSet = CharSet.Unicode)] static extern bool EnumDisplaySettingsW(string device, int which, ref Mode m);
  [DllImport("user32", CharSet = CharSet.Unicode)] static extern int ChangeDisplaySettingsW(ref Mode m, int how);
  public static string All() { var s = new SortedSet<string>(); var m = new Mode { size = (short)Marshal.SizeOf(typeof(Mode)) }; for (int i = 0; EnumDisplaySettingsW(null, i, ref m); i++) s.Add(m.width.ToString("0000") + "x" + m.height); return string.Join(" ", s); }
  public static int Set(int w, int h) { var m = new Mode { size = (short)Marshal.SizeOf(typeof(Mode)) }; for (int i = 0; EnumDisplaySettingsW(null, i, ref m); i++) if (m.width == w && m.height == h) return ChangeDisplaySettingsW(ref m, 0); return -9; }
  public static int Largest() { var m = new Mode { size = (short)Marshal.SizeOf(typeof(Mode)) }; var best = m; for (int i = 0; EnumDisplaySettingsW(null, i, ref m); i++) if ((long)m.width * m.height >= (long)best.width * best.height) best = m; return ChangeDisplaySettingsW(ref best, 0); }
}
"@
# What DirectWrite goes by when it draws letters, new for each question.
Add-Type @"
using System; using System.Runtime.InteropServices;
public static class Write {
  [DllImport("dwrite")] static extern int DWriteCreateFactory(int kind, ref Guid iid, out IntPtr f);
  [UnmanagedFunctionPointer(CallingConvention.StdCall)] delegate int Make(IntPtr me, out IntPtr p);
  [UnmanagedFunctionPointer(CallingConvention.StdCall)] delegate float Number(IntPtr me);
  [UnmanagedFunctionPointer(CallingConvention.StdCall)] delegate int Whole(IntPtr me);
  static Delegate At(IntPtr o, int i, Type t) { return Marshal.GetDelegateForFunctionPointer(Marshal.ReadIntPtr(Marshal.ReadIntPtr(o), i * IntPtr.Size), t); }
  public static string Says() { var iid = new Guid("b859ee5a-d838-4b5b-a2e8-1adc7d93db48"); IntPtr f, p; if (DWriteCreateFactory(1, ref iid, out f) != 0) return "no factory"; ((Make)At(f, 10, typeof(Make)))(f, out p);
    Func<int, string> n = i => ((Number)At(p, i, typeof(Number)))(p).ToString("0.###"), w = i => ((Whole)At(p, i, typeof(Whole)))(p).ToString();
    return "gamma " + n(3) + ", contrast " + n(4) + ", level " + n(5) + ", geometry " + w(6) + ", mode " + w(7); }
}
"@
