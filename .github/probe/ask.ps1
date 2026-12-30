# Signing in and paying in another window, 24 ways (fresh's, signin.py by take-signin.py): what the shop heard, which windows are left and which is in front (*). old/ (if it is there), next/ and Edge. ONLY='next,edge firebase,given up': who and which ways.
$env:ONLY = 'old,edge firebase,given up,clicked twice,back with a message'
$ErrorActionPreference = 'Continue'; mkdir out -Force | Out-Null; $ProgressPreference = 'SilentlyContinue'
Add-Type @"
using System; using System.Runtime.InteropServices;
public static class Glass { [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)] public struct Mode { [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string name; public short version, driver, size, extra; public int fields, x, y, turned, fixedOut; public short color, duplex, yres, tt, collate; [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string form; public short dpi; public int bits, width, height, flags, rate; public int a, b, c, d, e, f, g, h; }
  [DllImport("user32", CharSet = CharSet.Unicode)] static extern bool EnumDisplaySettingsW(string device, int which, ref Mode m); [DllImport("user32", CharSet = CharSet.Unicode)] static extern int ChangeDisplaySettingsW(ref Mode m, int how);
  public static int Set(int w, int h) { var m = new Mode { size = (short)Marshal.SizeOf(typeof(Mode)) }; for (int i = 0; EnumDisplaySettingsW(null, i, ref m); i++) if (m.width == w && m.height == h) return ChangeDisplaySettingsW(ref m, 0); return -9; } }
"@
"$((Get-CimInstance Win32_OperatingSystem).Caption), the screen: $([Glass]::Set(1920, 1080))"; Get-Process WWAHost, CloudExperienceHost*, UserOOBEBroker -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 2
$who, $ways = $env:ONLY -split ' ', 2; $who = if ($who) { $who -split ',' } else { 'old', 'next', 'edge' }; if ($ways) { $env:KINDS = $ways }; $all = @()
foreach ($x in $who) { if ($x -eq 'edge') { $all += "`"${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe`""; continue }; $zip = Get-ChildItem $x -Recurse -Filter hemoglobin-windows-x86_64.zip -ErrorAction SilentlyContinue | Select-Object -First 1; if (-not $zip) { continue }; mkdir "p\$x" -Force | Out-Null; & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName -C "p\$x"; "${x}: $(& "p\$x\hemo.exe" --version)"; $all += "`"$PWD\p\$x\hemo.exe`"" }
$python = Start-Process python "-u .github\probe\signin.py out $($all -join ' ')" -NoNewWindow -PassThru; $null = $python.Handle; if (-not $python.WaitForExit(1500000)) { 'STOPPED AFTER 25 MINUTES'; taskkill /T /F /PID $python.Id }
Get-Process hemo, msedge -ErrorAction SilentlyContinue | Stop-Process -Force; exit 0
