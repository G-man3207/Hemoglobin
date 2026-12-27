param($out)
Add-Type -ReferencedAssemblies System.Windows.Forms, System.Drawing -TypeDefinition @'
using System; using System.Runtime.InteropServices; using System.Threading; using System.Windows.Forms;
public static class Front {
    [DllImport("user32")] static extern bool SetForegroundWindow(IntPtr w);
    [DllImport("user32")] static extern IntPtr GetForegroundWindow();
    [DllImport("user32")] static extern uint SendInput(uint n, byte[] all, int size);
    static void Rest(int ms) { for (int i = 0; i < ms / 10; i++) { Application.DoEvents(); Thread.Sleep(10); } }
    public static string Try() {
        var f = new Form { Text = "mine", Width = 300, Height = 200 }; f.Show(); Rest(500);
        var said = "shown, in front: " + (GetForegroundWindow() == f.Handle);
        var a = SetForegroundWindow(f.Handle); Rest(500); said += "; asked: " + a + ", in front: " + (GetForegroundWindow() == f.Handle);
        var n = SendInput(1, new byte[40], 40); var b = SetForegroundWindow(f.Handle); Rest(500); said += "; after a mouse that went nowhere (" + n + "): " + b + ", in front: " + (GetForegroundWindow() == f.Handle);
        f.Close(); return said;
    }
}
'@
[Front]::Try() | Set-Content $out
