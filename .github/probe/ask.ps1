# How much of its ink a pixel shows in Edge that a letter covers in part, for answers to the ClearType tuner (gamma, contrast): ink.html photographed at each. At gamma 1 and contrast 0 it is what the letter covers. letters.html (../letters-page.py) at a few of them, for colours.
$env:ONLY = 'grey'
mkdir out -Force | Out-Null
Add-Type -AssemblyName System.Drawing, System.Windows.Forms
Add-Type -Path .github\probe\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms
Add-Type @"
using System; using System.Runtime.InteropServices;
public static class Glass {
  [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)] public struct Mode {
    [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string name; public short version, driver, size, extra; public int fields, x, y, turned, fixedOut; public short color, duplex, yres, tt, collate;
    [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string form; public short logPixels; public int bits, width, height, flags, rate, a, b, c, d, e, f, g, h; }
  [DllImport("user32", CharSet = CharSet.Unicode)] static extern bool EnumDisplaySettingsW(string device, int which, ref Mode m);
  [DllImport("user32", CharSet = CharSet.Unicode)] static extern int ChangeDisplaySettingsW(ref Mode m, int how);
  public static int Set(int w, int h) { var m = new Mode { size = (short)Marshal.SizeOf(typeof(Mode)) }; for (int i = 0; EnumDisplaySettingsW(null, i, ref m); i++) if (m.width == w && m.height == h) return ChangeDisplaySettingsW(ref m, 0); return -9; }
}
"@
[Hands]::Sharp(); "screen: $([Glass]::Set(1920, 1080))"; Start-Sleep 3
$edge = "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe"; "Edge $((Get-Item $edge).VersionInfo.ProductVersion)"
$tuner = "HKCU:\Software\Microsoft\Avalon.Graphics\$(([System.Windows.Forms.Screen]::PrimaryScreen.DeviceName) -replace '^\\\\\.\\')"; "tuned by itself: $(Get-ItemProperty $tuner -ErrorAction SilentlyContinue | Out-String)"
function photo($page, $name, $how = '') {
    Start-Process $edge "--user-data-dir=$env:TEMP\$page-$name-$($how.Length) --no-first-run --no-default-browser-check --disable-features=msEdgeWelcomePage --kiosk file:///$("$PWD" -replace '\\', '/')/.github/probe/$page.html$how --edge-kiosk-type=fullscreen"
    Start-Sleep 7; [Hands]::Shot("$PWD\out\$page-$name.png"); Get-Process msedge -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue; Start-Sleep 1
}
$grey = $env:ONLY -eq 'grey' # only grey letters
if ($grey) { photo 'ink' 'usual' '?grey' } else { photo 'ink' 'usual'; photo 'letters' 'usual' }
foreach ($gamma in 1000, 1400, 1800, 2200) { foreach ($contrast in 0, 50, 100) {
    $null = New-Item $tuner -Force; Set-ItemProperty $tuner GammaLevel $gamma -Type DWord; Set-ItemProperty $tuner EnhancedContrastLevel $contrast -Type DWord; Set-ItemProperty $tuner ClearTypeLevel 100 -Type DWord; Set-ItemProperty $tuner PixelStructure 1 -Type DWord
    if ($grey) { photo 'ink' "$gamma-$contrast" '?grey' } else { photo 'ink' "$gamma-$contrast" }; if (-not $grey -and "$gamma-$contrast" -in '1000-0', '1800-50', '2200-100') { photo 'letters' "$gamma-$contrast" }
} }
Remove-Item $tuner -Recurse -ErrorAction SilentlyContinue; Get-ChildItem out | ForEach-Object { "$($_.Name) $($_.Length)" }
