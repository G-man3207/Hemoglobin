# STATES TIMES ENDINGS IN A REAL WINDOW (fresh's table, table.py by take-table.py): a page is brought into a state by hand (scrolled in a box, still gliding, a button held, a menu open, a film over the whole screen ...), then something takes it away (reload, another page, Back, a tab, closing, killed, another size or scale ...): does the browser live, does the page answer, does the window look the same after a change of tab? $env:ONLY: 'ends=reload,back states=box from=3'. The build in next/.
$env:ONLY = 'ends=close states=film_full,film_full,film,film_full,film_full,rest,film_full,film_full shots=1 film=1'
$ErrorActionPreference = 'Continue'; mkdir out -Force | Out-Null; $ProgressPreference = 'SilentlyContinue'
Add-Type @"
using System; using System.Runtime.InteropServices;
public static class Glass { [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)] public struct Mode { [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string name; public short version, driver, size, extra; public int fields, x, y, turned, fixedOut; public short color, duplex, yres, tt, collate; [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string form; public short logPixels; public int bits, width, height, flags, rate, a, b, c, d, e, f, g, h; }
  [DllImport("user32", CharSet = CharSet.Unicode)] static extern bool EnumDisplaySettingsW(string device, int which, ref Mode m); [DllImport("user32", CharSet = CharSet.Unicode)] static extern int ChangeDisplaySettingsW(ref Mode m, int how);
  public static int Set(int w, int h) { var m = new Mode { size = (short)Marshal.SizeOf(typeof(Mode)) }; for (int i = 0; EnumDisplaySettingsW(null, i, ref m); i++) if (m.width == w && m.height == h) return ChangeDisplaySettingsW(ref m, 0); return -9; } }
"@
"$((Get-CimInstance Win32_OperatingSystem).Caption), the screen: $([Glass]::Set(1920, 1080))"; Get-Process WWAHost, CloudExperienceHost*, UserOOBEBroker -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 2
$zip = Get-ChildItem next -Recurse -Filter hemoglobin-windows-x86_64.zip | Select-Object -First 1; & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName hemo.exe; "ours: $(.\hemo.exe --version)"
$more = @(if ($env:ONLY) { $env:ONLY -split ' ' }); python -u .github\probe\table.py "$PWD\hemo.exe" out=out @more 2>&1 | ForEach-Object { "$_" }
Get-Process hemo -ErrorAction SilentlyContinue | Stop-Process -Force; Get-ChildItem out -Filter '?.png' | Remove-Item; exit 0
