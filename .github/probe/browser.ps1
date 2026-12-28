# Stands for the window of the browser: it is in front, and brings another one to the front when that asks it to.
Add-Type -ReferencedAssemblies System.Windows.Forms, System.Drawing -TypeDefinition @"
using System; using System.Runtime.InteropServices; using System.Windows.Forms;
public class B : Form { [DllImport("user32")] static extern bool SetForegroundWindow(IntPtr w); protected override void WndProc(ref Message m) { if (m.Msg == 0x8005) { m.Result = (IntPtr)(SetForegroundWindow(m.WParam) ? 1 : 2); return; } base.WndProc(ref m); } }
"@
$b = New-Object B; $b.Text = 'The browser'; $b.StartPosition = 'Manual'; $b.Location = '200,150'; $b.Size = '700,500'; [System.Windows.Forms.Application]::Run($b)
