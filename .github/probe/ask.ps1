# The clipboard and dragging with what programs of Windows really give: the Explorer (a file, three, a folder, one in a ZIP), Paint, the Snipping Tool, WordPad, Outlook's files that are nowhere, and the other way round, ours (next/) beside Edge. ONLY=in, out, dragin or dragout: that alone.
mkdir out -Force | Out-Null
Add-Type -AssemblyName System.Drawing, System.Windows.Forms, UIAutomationClient, UIAutomationTypes
Add-Type -Path .github\probe\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms
Add-Type -Path .github\probe\clip.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms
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
[Hands]::Sharp(); [Hands]::WholeWindows(); $n = 0; "the screen: $([Glass]::Set(1920, 1080))"; Start-Sleep 2
function shot($name) { $script:n++; [Hands]::Shot("$PWD\out\$('{0:00}' -f $script:n)-$name.png") }
function hands { [Hands]::Do(@($args | ForEach-Object { $_ })) }
$log = "$PWD\out\said.txt"; '' | Set-Content $log -Encoding utf8; $server = Start-Process python ".github\probe\serve.py `"$log`"" -PassThru -WindowStyle Hidden; Start-Sleep 2
function said { Start-Sleep -Milliseconds 250; $script:from = if ($script:from) { $script:from } else { 0 }; $all = @(Get-Content $log -Encoding utf8 | Where-Object { $_ -match '^@@' }); $all | Select-Object -Skip $from | ForEach-Object { "    $($_.Substring(3))" }; $script:from = $all.Count }
$zip = Get-ChildItem next -Recurse -Filter hemoglobin-windows-x86_64.zip | Select-Object -First 1; & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName hemo.exe; "$((Get-CimInstance Win32_OperatingSystem).Caption), $(& .\hemo.exe --version)"
$dir = 'C:\Users\Public\clips'; $put = 'C:\Users\Public\put'; mkdir $dir, $put, "$dir\Ordner" -Force | Out-Null
$name = "Bericht gr$([char]0xF6)$([char]0xDF)er.txt"; [IO.File]::WriteAllText("$dir\$name", 'one'); [IO.File]::WriteAllText("$dir\tabelle.csv", "a,b`r`n1,2"); [IO.File]::WriteAllText("$dir\Ordner\innen.txt", 'inside'); Copy-Item .github\probe\pic.png "$dir\bild.png"
[IO.File]::WriteAllText("$dir\in the zip.txt", 'zipped'); Compress-Archive "$dir\in the zip.txt" "$dir\archiv.zip" -Force; Remove-Item "$dir\in the zip.txt"
$edge = "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe"; $url = 'http://127.0.0.1:8765/clips.html'
Start-Process $edge "--user-data-dir=$env:TEMP\clips --no-first-run --no-default-browser-check --window-position=620,0 --window-size=780,700 $url`?edge"; Start-Process .\hemo.exe "$url`?ours"; Start-Sleep 7; [Clip]::Hide()
$w = @{ ours = [IntPtr]::Zero; edge = [IntPtr]::Zero }; $A = [System.Windows.Automation.AutomationElement]; $S = [System.Windows.Automation.TreeScope]; $any = [System.Windows.Automation.Condition]::TrueCondition
foreach ($x in $A::RootElement.FindAll($S::Children, $any)) { if ($x.Current.ClassName -eq 'Chrome_WidgetWin_1' -and $x.Current.Name -match 'Edge') { $w.edge = [IntPtr]$x.Current.NativeWindowHandle } elseif ($x.Current.ClassName -eq 'Hemoglobin') { $w.ours = [IntPtr]$x.Current.NativeWindowHandle } }; "windows: ours $($w.ours), Edge $($w.edge)"
foreach ($k in 'ours', 'edge') { [Clip]::MoveWindow($w[$k], 620, 0, 900, 760, $true) | Out-Null }; $who = 'ours', 'edge'
$shell = New-Object -ComObject Shell.Application
# A window of the Explorer with one folder (or a ZIP), and these files marked in it.
function explorer($place, [string[]]$files) { $shell.Windows() | ForEach-Object { try { $_.Quit() } catch { } }; Start-Sleep -Milliseconds 500; Start-Process explorer.exe "`"$place`""; foreach ($i in 1..40) { Start-Sleep -Milliseconds 250; $x = @($shell.Windows() | Where-Object { $_.Document -and $_.HWND })[0]; if ($x -and $x.Document.Folder) { break } }
  Start-Sleep 1; $script:ex = $x; [Clip]::MoveWindow([IntPtr]$x.HWND, 0, 0, 615, 640, $true) | Out-Null; $how = 1 -bor 4 -bor 8 -bor 16; foreach ($f in $files) { $it = @($x.Document.Folder.Items() | Where-Object { $_.Name -eq $f -or $_.Name -eq [IO.Path]::GetFileNameWithoutExtension($f) })[0]; if ($it) { $x.Document.SelectItem($it, $how); $how = 1 } else { "  not there: $f" } }; Start-Sleep -Milliseconds 300; [Clip]::Front([IntPtr]$x.HWND) | Out-Null }
# By its own keys, or else by its own word for that.
function copied { [System.Windows.Forms.Clipboard]::Clear(); hands key ctrl+c wait 700; if (-not [Clip]::Formats()) { '  (by the menu)'; $ex.Document.SelectedItems().InvokeVerbEx('copy'); hands wait 700 } }
function into_both { "  formats: $([Clip]::Formats())"; foreach ($k in $who) { [Clip]::Front($w[$k]) | Out-Null; hands key f8 wait 200 key ctrl+v wait 900 key f9 wait 200 key ctrl+v wait 700; said; shot "$k-paste" } }
$parts = [ordered]@{
  'one file of the Explorer' = { explorer $dir $name; copied }
  'a picture of the Explorer' = { explorer $dir 'bild.png'; copied }
  'three files' = { explorer $dir $name, 'bild.png', 'tabelle.csv'; copied }
  'a folder' = { explorer $dir 'Ordner'; copied }
  'one in a ZIP' = { explorer "$dir\archiv.zip" 'in the zip.txt'; copied }
  'files that are nowhere (Outlook)' = { $script:v = New-Object Virtual (@('Rechnung.pdf', 'Notiz.txt'), @('%PDF-1.4 no real one', 'a note')); [System.Windows.Forms.Clipboard]::SetDataObject($v, $false) }
  'Paint' = { if (Get-Command mspaint -ErrorAction SilentlyContinue) { Start-Process mspaint "$dir\bild.png"; Start-Sleep 4; hands key ctrl+a wait 300 key ctrl+c wait 700; shot paint; Get-Process mspaint* | Stop-Process -Force } else { '  no Paint here' } }
  'the Print key' = { [Clip]::Key(0x2C); Start-Sleep 1 }
  'the Snipping Tool' = { [System.Windows.Forms.Clipboard]::Clear(); hands key win+shift+s wait 3000; shot snipping; [Hands]::Do(@('down', '200', '700', 'wait', '200', 'move', '240', '720', 'wait', '100', 'move', '300', '760', 'wait', '100', 'move', '360', '800', 'wait', '300', 'up', '0', '0', 'wait', '3000')); shot snipped }
  'WordPad' = { if (Test-Path "$env:ProgramFiles\Windows NT\Accessories\wordpad.exe") { Start-Process "$env:ProgramFiles\Windows NT\Accessories\wordpad.exe"; Start-Sleep 3; hands key ctrl+b wait 100 type 'Fett' key ctrl+b type ' und mehr' key ctrl+a wait 200 key ctrl+c wait 500; Get-Process wordpad | Stop-Process -Force } else { '  no WordPad here' } }
}
if ($env:ONLY -in $null, '', 'in') { foreach ($p in $parts.Keys) { "=== $p"; & $parts[$p]; into_both } }
if ($env:ONLY -in $null, '', 'out') {
  foreach ($k in $who) { $other = if ($k -eq 'ours') { 'edge' } else { 'ours' }
    "=== copied in $k"; [Clip]::Front($w[$k]) | Out-Null; hands key f8 wait 100 key f7 wait 200 key ctrl+c wait 600; "  formats: $([Clip]::Formats())"; "  text: $([System.Windows.Forms.Clipboard]::GetText() -replace "`r", '\r' -replace "`n", '\n' -replace "`t", '\t')"; "  html: $(([System.Windows.Forms.Clipboard]::GetText('Html') -replace "`r?`n", '\n') | ForEach-Object { $_.Substring(0, [Math]::Min(900, $_.Length)) })"
    [Clip]::Front($w[$other]) | Out-Null; hands key f8 wait 200 key ctrl+v wait 900; said
    "=== a picture that a script of $k wrote"; [Clip]::Front($w[$k]) | Out-Null; hands click 900 300 wait 300 key f4 wait 1500; said; "  formats: $([Clip]::Formats())"; if ([System.Windows.Forms.Clipboard]::ContainsImage()) { $i = [System.Windows.Forms.Clipboard]::GetImage(); "  as a bitmap: $($i.Width)x$($i.Height), in the middle $(([Drawing.Bitmap]$i).GetPixel(40, 30))" } } }
function rect($root, $name) { $e = $root.FindFirst($S::Descendants, (New-Object System.Windows.Automation.PropertyCondition $A::NameProperty, $name)); if ($e) { $r = $e.Current.BoundingRectangle; , @([int]($r.X + [Math]::Min(40, $r.Width / 2)), [int]($r.Y + $r.Height / 2)) } }
# With the mouse, as a hand does it: down, some way, slowly over the other window, up.
function drags($a, $b) { hands move $a[0] $a[1] wait 200; [Hands]::Do(@('down', "$($a[0])", "$($a[1])", 'wait', '250')); foreach ($i in 1..14) { hands move ([int]($a[0] + ($b[0] - $a[0]) * $i / 14)) ([int]($a[1] + ($b[1] - $a[1]) * $i / 14)) wait 40 }; hands wait 500; [Hands]::Do(@('up', '0', '0', 'wait', '900')) }
if ($env:ONLY -in $null, '', 'dragin') {
  foreach ($k in $who) { "=== dragged into $k"; $o = if ($k -eq 'ours') { 'edge' } else { 'ours' }; [Clip]::MoveWindow($w[$o], 1000, 1000, 900, 760, $true) | Out-Null; [Clip]::MoveWindow($w[$k], 620, 0, 900, 760, $true) | Out-Null
    foreach ($f in @(, @($name)), @(, @($name, 'bild.png', 'tabelle.csv')), @(, @('Ordner'))) { $f = $f[0]; "  --- $($f -join ', ')"; explorer $dir $f; $r = rect ($A::FromHandle([IntPtr]$ex.HWND)) $f[0]; if (-not $r) { $r = rect ($A::FromHandle([IntPtr]$ex.HWND)) ([IO.Path]::GetFileNameWithoutExtension($f[0])) }; "  it is at $r"; drags $r @(1000, 500); said; shot "$k-dragged" }
    '  --- one in a ZIP'; explorer "$dir\archiv.zip" 'in the zip.txt'; $r = rect ($A::FromHandle([IntPtr]$ex.HWND)) 'in the zip.txt'; if (-not $r) { $r = rect ($A::FromHandle([IntPtr]$ex.HWND)) 'in the zip' }; drags $r @(1000, 500); hands wait 1500; said; shot "$k-dragged-zip"; $ex.Quit()
    '  --- files that are nowhere (Outlook)'; $v = New-Object Virtual (@('Rechnung.pdf', 'Notiz.txt'), @('%PDF-1.4 no real one', 'a note')); $tray = New-Object Tray $v; $tray.Show(); hands wait 300
    $job = [PowerShell]::Create().AddScript({ param($dll, $refs) Add-Type -Path $dll -ReferencedAssemblies $refs; [Hands]::Sharp(); Start-Sleep -Milliseconds 700; foreach ($i in 1..30) { [Hands]::Do(@('move', "$([int](80 + 920 * $i / 30))", "$([int](690 - 190 * $i / 30))", 'wait', '30')) }; Start-Sleep -Milliseconds 500; [Hands]::Do(@('up', '0', '0')) }).AddArgument("$PWD\.github\probe\win-hands.cs").AddArgument(@('System.Drawing', 'System.Windows.Forms')); $wait = $job.BeginInvoke()
    [Hands]::Do(@('down', '80', '690', 'wait', '3500')); try { $job.EndInvoke($wait) } catch { "  $_" }; hands wait 800; "  asked for: $($v.Asked)"; "  $($tray.Came)"; said; shot "$k-dragged-nowhere"; $tray.Close() } }
if ($env:ONLY -in $null, '', 'dragout') {
  foreach ($k in $who) { "=== dragged out of $k"; $o = if ($k -eq 'ours') { 'edge' } else { 'ours' }; [Clip]::MoveWindow($w[$o], 1000, 1000, 900, 760, $true) | Out-Null; [Clip]::MoveWindow($w[$k], 620, 0, 900, 760, $true) | Out-Null; [Clip]::Front($w[$k]) | Out-Null; hands key f8 wait 200
    if ($w[$k] -eq [IntPtr]::Zero) { continue }; $page = $A::FromHandle($w[$k]); foreach ($x in 'Drag this link', 'Drag this file', 'pic') {
      $r = if ($x -eq 'pic') { $l = rect $page 'Drag this link'; if ($l) { , @(($l[0] - 90), ($l[1] - 20)) } } else { rect $page $x }; "  --- $x at $r"; if (-not $r) { continue }
      $tray = New-Object Tray $null; $tray.Show(); hands wait 200; drags $r @(80, 690); "  to a program: $($tray.Came)"; $tray.Close(); said
      Remove-Item "$put\*" -Recurse -Force; explorer $put; [Clip]::Front($w[$k]) | Out-Null; drags $r @(300, 400); hands wait 1500; "  to a folder: $((Get-ChildItem $put -Recurse | ForEach-Object { "$($_.Name) $($_.Length) b$(if ($_.Length -lt 200) { " '" + ((Get-Content $_.FullName -Raw) -replace '\s+', ' ') + "'" })" }) -join ', ')"; said; shot "$k-out"; $ex.Quit(); Start-Sleep -Milliseconds 500 } } }
Get-Process hemo, msedge -ErrorAction SilentlyContinue | Stop-Process -Force; Stop-Process $server -Force; exit 0
