# A window of another program, all in one colour that changes: what somebody shows.
Add-Type -OutputAssembly "$PWD\other.exe" -OutputType WindowsApplication -ReferencedAssemblies System.Windows.Forms, System.Drawing -TypeDefinition @"
using System; using System.Drawing; using System.Windows.Forms;
public class O : Form { public O() { Text = "Other program"; StartPosition = FormStartPosition.Manual; Location = new Point(560, 60); ClientSize = new Size(400, 300); BackColor = Color.FromArgb(200, 40, 10); var t = new Timer { Interval = 100 }; int k = 0; t.Tick += (o, e) => { if (System.IO.File.Exists("C:\\other-moves")) { k++; BackColor = Color.FromArgb(200, 40 + k % 2 * 100, 10); } if (System.IO.File.Exists("C:\\other-large")) { System.IO.File.Delete("C:\\other-large"); ClientSize = new Size(300, 500); } if (System.IO.File.Exists("C:\\other-ends")) Close(); }; t.Start(); } [STAThread] public static void Main() { Application.Run(new O()); } }
"@
