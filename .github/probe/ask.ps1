# A program that came by the browser: does Windows know that it is from the web, and does it ask before that runs, wherever the downloads lie: in the usual folder, at the top of a disk,
# in a folder of the network, and on a stick with FAT, which has no room for such a mark? A small program, and one of 6 MB, which goes another way in ours. OLD: another build beside.
mkdir out -Force | Out-Null
Add-Type -AssemblyName System.Drawing, System.Windows.Forms, UIAutomationClient, UIAutomationTypes
Add-Type -Path .github\probe\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms
Add-Type @"
using System; using System.Collections.Generic; using System.Runtime.InteropServices; using System.Text;
public static class C { delegate bool Each(IntPtr w, IntPtr m); [DllImport("user32")] static extern bool EnumWindows(Each f, IntPtr m); [DllImport("user32")] static extern bool IsWindowVisible(IntPtr w); [DllImport("user32", CharSet = CharSet.Unicode)] static extern int GetWindowTextW(IntPtr w, StringBuilder t, int n); [DllImport("user32", CharSet = CharSet.Unicode)] static extern int GetClassNameW(IntPtr w, StringBuilder t, int n);
  public static string All() { var o = new List<string>(); EnumWindows((w, m) => { if (IsWindowVisible(w)) { var k = new StringBuilder(200); GetClassNameW(w, k, 200); var t = new StringBuilder(200); GetWindowTextW(w, t, 200); if (t.Length > 0) o.Add(k + " '" + t + "'"); } return true; }, IntPtr.Zero); return string.Join(" | ", o); }
  [DllImport("user32")] static extern uint GetWindowThreadProcessId(IntPtr w, out int id);
  /// Whose window it is in which Windows asks.
  public static string Of() { string said = ""; EnumWindows((w, m) => { var t = new StringBuilder(200); GetWindowTextW(w, t, 200); if (IsWindowVisible(w) && (t.ToString() == "Window Dialog" || t.ToString().StartsWith("Open File"))) { int id; GetWindowThreadProcessId(w, out id); said += System.Diagnostics.Process.GetProcessById(id).ProcessName + " "; } return true; }, IntPtr.Zero); return said; } }
"@
[Hands]::Sharp(); $site = "$PWD\.github\probe\site"; mkdir $site -Force | Out-Null; Get-Process WWAHost, CloudExperienceHost*, UserOOBEBroker -ErrorAction SilentlyContinue | Stop-Process -Force
'public static class T { public static void Main() { System.IO.File.AppendAllText(@"C:\Users\Public\ran.txt", System.Reflection.Assembly.GetExecutingAssembly().Location + "\r\n"); } }' | Set-Content T.cs -Encoding ascii
& C:\Windows\Microsoft.NET\Framework64\v4.0.30319\csc.exe /nologo /target:winexe "/out:$site\small.exe" T.cs
$bytes = [IO.File]::ReadAllBytes("$site\small.exe"); $more = New-Object byte[] 6000000; (New-Object Random 7).NextBytes($more); [IO.File]::WriteAllBytes("$site\large.exe", $bytes + $more)
'<title>Programs</title><style>a{position:fixed;left:0;width:100%;height:40%;font:40px sans-serif;background:#cde}</style><a href=small.exe style=top:0>small</a><a href=large.exe style=top:50%>large</a>' | Set-Content "$site\index.html"
$server = Start-Process python "-m http.server 8765 --bind 127.0.0.1 --directory `"$site`"" -PassThru -WindowStyle Hidden; Start-Sleep 2
function disk($letter, $kind) { "create vdisk file=C:\$letter.vhd maximum=300 type=expandable`nselect vdisk file=C:\$letter.vhd`nattach vdisk`ncreate partition primary`nformat fs=$kind quick label=$letter`nassign letter=$letter" | Set-Content dp.txt -Encoding ascii; $null = diskpart /s dp.txt; "disk ${letter}: $((Get-Volume -DriveLetter $letter -ErrorAction SilentlyContinue).FileSystem)" }
disk V ntfs; disk W fat32; mkdir C:\team -Force | Out-Null; $null = New-SmbShare -Name team -Path C:\team -FullAccess (New-Object Security.Principal.SecurityIdentifier 'S-1-1-0').Translate([Security.Principal.NTAccount]).Value
$key = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\User Shell Folders'; $name = '{374DE290-123F-4565-9164-39C4925E467B}'; $usual = (Get-Item $key).GetValue($name, '', 'DoNotExpandEnvironmentNames'); "downloads lie in $usual"
function tries($path) {
  Remove-Item C:\Users\Public\ran.txt -ErrorAction SilentlyContinue; $before = [C]::All() -split ' \| '; Start-Process explorer "`"$path`""; foreach ($i in 1..40) { Start-Sleep -Milliseconds 200; if (Test-Path C:\Users\Public\ran.txt) { break } }
  $new = @([C]::All() -split ' \| ' | Where-Object { $before -notcontains $_ }) -join ' | '; $ran = Test-Path C:\Users\Public\ran.txt; [Hands]::Shot("$PWD\out\$($script:n)-asks.png"); $script:n++
  # The question goes as if somebody said no to it, or with the Explorer that shows it.
  $of = [C]::Of(); if ($of) { $A = [System.Windows.Automation.AutomationElement]; foreach ($w in $A::RootElement.FindAll('Children', [System.Windows.Automation.Condition]::TrueCondition)) { if ($w.Current.Name -match '^(Window Dialog|Open File)') { foreach ($e in $w.FindAll('Descendants', [System.Windows.Automation.Condition]::TrueCondition)) { if ($e.Current.Name -match "^(Don.t run|Cancel)$") { $of += "'$($e.Current.Name)' "; try { $e.GetCurrentPattern([System.Windows.Automation.InvokePattern]::Pattern).Invoke() } catch { } } } } }; Start-Sleep 1; if ([C]::Of()) { $of += '(ended by force) '; Get-Process explorer | Stop-Process -Force; Start-Sleep 4 } }
  "$(if ($ran) { 'RAN at once' } else { 'did not run' })$(if ($new) { ", Windows asks: $new, by $of" })" }
$n = 0; Copy-Item "$site\small.exe" C:\Users\Public\plain.exe; "without a mark: $(tries 'C:\Users\Public\plain.exe')"; Copy-Item "$site\small.exe" C:\Users\Public\marked.exe; Set-Content C:\Users\Public\marked.exe -Stream Zone.Identifier "[ZoneTransfer]`r`nZoneId=3"; "with a mark by hand: $(tries 'C:\Users\Public\marked.exe')"
foreach ($build in 'next', 'old') {
  $zip = Get-ChildItem $build -Recurse -Filter hemoglobin-windows-x86_64.zip -ErrorAction SilentlyContinue | Select-Object -First 1; if (!$zip) { continue }; & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName hemo.exe; "=== $build $(.\hemo.exe --version); $((Get-CimInstance Win32_OperatingSystem).Caption)"
  foreach ($place in $usual, 'V:\', 'V:\in a folder', "\\$env:COMPUTERNAME\team", 'W:\') {
    $whole = [Environment]::ExpandEnvironmentVariables($place); mkdir $whole -Force -ErrorAction SilentlyContinue | Out-Null; Get-ChildItem $whole -Filter *.exe* | Remove-Item -Force; Set-ItemProperty $key $name $place -Type ExpandString
    $was = $env:LOCALAPPDATA; $env:LOCALAPPDATA = "$env:TEMP\mark-$(Get-Random)"; mkdir $env:LOCALAPPDATA | Out-Null; Start-Process .\hemo.exe 'http://127.0.0.1:8765/'; $env:LOCALAPPDATA = $was
    foreach ($i in 1..100) { Start-Sleep -Milliseconds 200; if ((Get-Process hemo -ErrorAction SilentlyContinue | Where-Object { $_.MainWindowTitle -match 'Programs' })) { break } }; Start-Sleep 2; [Hands]::Restore()
    foreach ($x in @('small.exe', 300), @('large.exe', 450)) { [Hands]::Do(@('click', 500, $x[1])); foreach ($i in 1..50) { Start-Sleep -Milliseconds 200; if (Test-Path -LiteralPath "$whole\$($x[0])") { break } }; Start-Sleep 1 }; $script:m++; [Hands]::Shot("$PWD\out\place-$m.png"); "  ${whole}: $([Hands]::Title()), in front: $([Hands]::Front())"
    foreach ($f in Get-ChildItem $whole -Filter *.exe*) { $mark = (Get-Content -LiteralPath $f.FullName -Stream Zone.Identifier -ErrorAction SilentlyContinue) -join ' '; $same = (Get-FileHash -LiteralPath $f.FullName).Hash -eq (Get-FileHash "$site\$($f.Name)").Hash; "    $($f.Name) $($f.Length) $(if ($same) { 'whole' } else { 'NOT THE SAME' }), mark: $(if ($mark) { $mark } else { 'none' })" }
    Get-Process hemo -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 1
    foreach ($f in 'small.exe', 'large.exe') { if (Test-Path "$whole\$f") { "    ${f}: $(tries "$whole\$f")" } } } }
Set-ItemProperty $key $name $usual -Type ExpandString; Stop-Process $server -Force; exit 0
