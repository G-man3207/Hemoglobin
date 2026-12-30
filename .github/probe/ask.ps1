# OUR OWN PARTS OF THE WINDOW AT 100, 125 AND 150 %, old/ beside next/, each in a new profile: the empty tab, the menu, all bookmarks, the history, downloads, the bar of bookmarks, tabs at the side, find, the box of a bookmark, about this site, and the settings from top to bottom. Only our window is photographed: out/PERCENT-old/NN-name.png and out/PERCENT-next/NN-name.png, for `python3 -I window-diff.py out/125-old out/125-next sheet.png`.
$ErrorActionPreference = 'Continue'; mkdir out -Force | Out-Null; $ProgressPreference = 'SilentlyContinue'; Add-Type -AssemblyName System.Drawing, System.Windows.Forms; Add-Type -Path .github\probe\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms; [Hands]::Sharp()
Add-Type @"
using System; using System.Runtime.InteropServices;
public static class Glass {
  [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)] public struct Mode {
    [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string name; public short version, driver, size, extra; public int fields, x, y, turned, fixedOut; public short color, duplex, yres, tt, collate;
    [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string form; public short logPixels; public int bits, width, height, flags, rate, a, b, c, d, e, f, g, h; }
  [DllImport("user32", CharSet = CharSet.Unicode)] static extern bool EnumDisplaySettingsW(string device, int which, ref Mode m); [DllImport("user32", CharSet = CharSet.Unicode)] static extern int ChangeDisplaySettingsW(ref Mode m, int how);
  public static int Set(int w, int h) { var m = new Mode { size = (short)Marshal.SizeOf(typeof(Mode)) }; for (int i = 0; EnumDisplaySettingsW(null, i, ref m); i++) if (m.width == w && m.height == h) return ChangeDisplaySettingsW(ref m, 0); return -9; }
}
"@
function hands { try { [Hands]::Do(@($args | ForEach-Object { $_ })) } catch { "    ($($_.Exception.InnerException.Message): $args)" } }
$server = Start-Process python ".github\probe\day.py `"$PWD\out\said.txt`"" -PassThru -WindowStyle Hidden; Start-Sleep 2; $at = 'http://127.0.0.1:8765'
"$((Get-CimInstance Win32_OperatingSystem).Caption), the screen: $([Glass]::Set(1920, 1080))"; Start-Sleep 2; $real = $env:LOCALAPPDATA
foreach ($percent in 100, 125, 150) { [Hands]::Scale((100, 125, 150).IndexOf($percent)); Start-Sleep 3
  foreach ($x in 'old', 'next') { $zip = Get-ChildItem $x -Recurse -Filter hemoglobin-windows-x86_64.zip -ErrorAction SilentlyContinue | Select-Object -First 1; if (-not $zip) { continue }; if (-not (Test-Path "p-$x")) { mkdir "p-$x" | Out-Null; & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName -C "p-$x" }
    $to = "$PWD\out\$percent-$x"; mkdir $to -Force | Out-Null; $env:LOCALAPPDATA = "$PWD\d-$percent-$x"; mkdir $env:LOCALAPPDATA -Force | Out-Null; $script:n = 0
    function shot($name) { $script:n++; $r = [Hands]::Place(); if ($r.Width -lt 9) { "    ($($name): no window)"; return }; $b = New-Object Drawing.Bitmap $r.Width, $r.Height; $g = [Drawing.Graphics]::FromImage($b); $g.CopyFromScreen($r.X, $r.Y, 0, 0, $b.Size); $b.Save(('{0}\{1:00}-{2}.png' -f $to, $script:n, $name)); $g.Dispose(); $b.Dispose() }
    function away { [System.Windows.Forms.Cursor]::Position = New-Object System.Drawing.Point 1910, 1070 }
    Start-Process "p-$x\hemo.exe" "$at/a.html"; Start-Sleep 6; [Hands]::Restore(); away; $r = [Hands]::Place(); "$percent %, ${x}: $(& "p-$x\hemo.exe" --version), the window $($r.X),$($r.Y) $($r.Width)x$($r.Height)"; shot 'page'
    hands key ctrl+d wait 1200; shot 'bookmark'; hands key enter wait 900 key ctrl+l wait 300 text "$at/b.html" key enter wait 1500 key ctrl+d wait 900 key enter wait 900 key ctrl+shift+b wait 900; shot 'bar'; hands key ctrl+f wait 500 type 'other' wait 900; shot 'find'; hands key escape wait 400
    hands key ctrl+t wait 1500; shot 'empty'; hands type 'pag' wait 900; shot 'typed'; hands key escape wait 300 key escape wait 300 key ctrl+w wait 700
    hands key alt+f wait 900; shot 'menu'; hands key escape wait 400 key ctrl+j wait 900; shot 'downloads'; hands key escape wait 400
    hands key ctrl+shift+o wait 1500; shot 'bookmarks'; hands key escape wait 700 key ctrl+h wait 1500; shot 'history'; hands key escape wait 700 key ctrl+shift+delete wait 1500; shot 'clear'; hands key escape wait 400
    hands key ctrl+shift+s wait 1500; shot 'side'; hands key ctrl+shift+s wait 1200
    hands key 'ctrl+#BC' wait 1800; shot 'settings'; foreach ($i in 1..9) { hands key pagedown wait 700; shot "settings-$i" }
    "  $($script:n) pictures, $((Get-Process hemo -ErrorAction SilentlyContinue).Count) processes, in front $([Hands]::Title())"; Get-Process hemo, Hemoglobin -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 2 } }
[Hands]::Scale(0); Stop-Process $server -Force -ErrorAction SilentlyContinue; exit 0
