# DOES A ROW STAY THAT IS NOT WHAT THE PAGE PAINTS? truth.py: somebody scrolls through websites, also while a script hangs, and rests; the screen beside the same page painted afresh. ONLY='SEED SCALE[xLOOKS] URL,URL': on Windows 2025 the seed is one higher.
$env:ONLY = '61 1.25x40 https://www.imdb.com,https://www.dropbox.com mend'
$ErrorActionPreference = 'Continue'; mkdir out -Force | Out-Null; $ProgressPreference = 'SilentlyContinue'
Add-Type @"
using System; using System.Runtime.InteropServices;
public static class Glass { [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)] public struct Mode { [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string name; public short version, driver, size, extra; public int fields, x, y, turned, fixedOut; public short color, duplex, yres, tt, collate; [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string form; public short dpi; public int bits, width, height, flags, rate; public int a, b, c, d, e, f, g, h; }
  [DllImport("user32", CharSet = CharSet.Unicode)] static extern bool EnumDisplaySettingsW(string device, int which, ref Mode m); [DllImport("user32", CharSet = CharSet.Unicode)] static extern int ChangeDisplaySettingsW(ref Mode m, int how);
  public static int Set(int w, int h) { var m = new Mode { size = (short)Marshal.SizeOf(typeof(Mode)) }; for (int i = 0; EnumDisplaySettingsW(null, i, ref m); i++) if (m.width == w && m.height == h) return ChangeDisplaySettingsW(ref m, 0); return -9; } }
"@
"$((Get-CimInstance Win32_OperatingSystem).Caption), the screen: $([Glass]::Set(1920, 1080))"; Get-Process WWAHost, CloudExperienceHost*, UserOOBEBroker -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 2
$seed, $scale, $urls = $env:ONLY -split ' ', 3; $scale, $rounds = $scale -split 'x'; if (-not $rounds) { $rounds = 8 }; if ((Get-CimInstance Win32_OperatingSystem).Caption -match '2025') { $seed = [int]$seed + 1 }; $zip = Get-ChildItem next -Recurse -Filter hemoglobin-windows-x86_64.zip | Select-Object -First 1; mkdir p -Force | Out-Null; & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName -C p; "next: $(& p\hemo.exe --version)"
$python = Start-Process python "-u .github\probe\truth.py out $seed $rounds $scale `"$PWD\p\hemo.exe`" $($urls -replace ',', ' ')" -NoNewWindow -PassThru; $null = $python.Handle; if (-not $python.WaitForExit(1620000)) { 'STOPPED AFTER 27 MINUTES'; taskkill /T /F /PID $python.Id }
Get-Process hemo -ErrorAction SilentlyContinue | Stop-Process -Force; exit 0
