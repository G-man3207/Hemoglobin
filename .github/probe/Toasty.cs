using System; using System.IO; using System.Runtime.InteropServices; using System.Windows.Forms; using System.Diagnostics;
[ComImport, Guid("53E31837-6600-4A81-9395-75CFFE746F94"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)] public interface ICallback { void Activate([MarshalAs(UnmanagedType.LPWStr)] string whose, [MarshalAs(UnmanagedType.LPWStr)] string what, IntPtr data, uint count); }
[ComVisible(true), Guid("b1946ac9-2492-4b5a-8a3f-6e1c7d9f0a21"), ClassInterface(ClassInterfaceType.None)] public class Hears : ICallback { public void Activate(string whose, string what, IntPtr data, uint count) { Toasty.Heard(whose + " " + what); } }
public static class Toasty {
  [DllImport("user32")] static extern bool SetForegroundWindow(IntPtr w); static Form form; static string log;
  public static void Heard(string what) { form.BeginInvoke(new Action(() => { bool ok = SetForegroundWindow(form.Handle); File.AppendAllText(log, "heard '" + what + "', may come: " + ok + "\r\n"); })); }
  [STAThread] public static void Main(string[] a) { log = a[0]; form = new Form { Text = "Toasty", StartPosition = FormStartPosition.Manual, Left = 100, Top = 120, Width = 500, Height = 300 }; form.Show();
    int cookie = new RegistrationServices().RegisterTypeForComClients(typeof(Hears), RegistrationClassContext.LocalServer, RegistrationConnectionType.MultipleUse); File.AppendAllText(log, "it began, " + cookie + "\r\n"); Application.Run(form); } }
