# Questions to Windows. Goes away again.
$ErrorActionPreference = 'Continue'
mkdir out -Force | Out-Null
Add-Type -AssemblyName System.Drawing, System.Windows.Forms
Add-Type @'
using System; using System.Text; using System.Runtime.InteropServices;
public static class W {
  [DllImport("kernel32", SetLastError=true, CharSet=CharSet.Unicode)] public static extern bool QueryFullProcessImageNameW(IntPtr p, uint flags, StringBuilder s, ref uint n);
  [DllImport("psapi", SetLastError=true, CharSet=CharSet.Unicode)] public static extern uint GetMappedFileNameW(IntPtr p, IntPtr at, StringBuilder s, uint n);
  [DllImport("user32")] public static extern bool SystemParametersInfoW(uint a, uint b, IntPtr c, uint d);
  [DllImport("user32")] public static extern bool SystemParametersInfoW(uint a, uint b, ref int c, uint d);
  [DllImport("user32")] public static extern uint GetDpiForSystem();
  [DllImport("user32")] public static extern IntPtr SetThreadDpiAwarenessContext(IntPtr c);
  [DllImport("user32")] public static extern int GetSystemMetrics(int i);
  [DllImport("dwmapi")] public static extern int DwmIsCompositionEnabled(out bool on);
  [StructLayout(LayoutKind.Sequential, Pack=1)] public struct T { public uint size; public uint num, den; public ulong period; public uint cn, cd; public ulong vblank, refresh; public uint dxr; public ulong compose, frame; public uint dxp; public ulong r2, f2; public uint d2; [MarshalAs(UnmanagedType.ByValArray, SizeConst=60)] public uint[] rest; }
  [DllImport("dwmapi")] public static extern int DwmGetCompositionTimingInfo(IntPtr w, byte[] t);
  [DllImport("d3d11")] public static extern int D3D11CreateDevice(IntPtr a, uint type, IntPtr sw, uint flags, IntPtr lv, uint n, uint sdk, out IntPtr dev, out uint level, out IntPtr ctx);
  [DllImport("kernel32")] public static extern bool QueryPerformanceFrequency(out long f);
}
'@
function shot($name) {
  $b = [Windows.Forms.SystemInformation]::VirtualScreen
  $p = New-Object Drawing.Bitmap $b.Width, $b.Height
  $g = [Drawing.Graphics]::FromImage($p); $g.CopyFromScreen($b.Location, [Drawing.Point]::Empty, $b.Size); $p.Save("$PWD\out\$name.png"); "$name $($b.Width)x$($b.Height)"
}
'--- a program that runs gets another name'
$d = "$env:TEMP\names"; mkdir $d -Force | Out-Null
Copy-Item C:\Windows\System32\PING.EXE "$d\a.exe"
$p = Start-Process "$d\a.exe" '-n 60 127.0.0.1' -PassThru -WindowStyle Hidden
Start-Sleep 1
Rename-Item "$d\a.exe" 'b.old'
$s = New-Object Text.StringBuilder 600; $n = [uint32]600
[void][W]::QueryFullProcessImageNameW($p.Handle, 0, $s, [ref]$n); "QueryFullProcessImageNameW: $s"
$s = New-Object Text.StringBuilder 600
[void][W]::GetMappedFileNameW($p.Handle, $p.MainModule.BaseAddress, $s, 600); "GetMappedFileNameW: $s"
"MainModule: $($p.MainModule.FileName)"
try { Remove-Item "$d\b.old" -ErrorAction Stop; 'it can be deleted' } catch { "delete: $_" }
Stop-Process $p
'--- the desktop'
[Environment]::OSVersion.VersionString; (Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion' | Select-Object ProductName, DisplayVersion, CurrentBuild, UBR, InstallationType | Format-List | Out-String).Trim()
[void][W]::SetThreadDpiAwarenessContext([IntPtr](-4))
"interactive $([Environment]::UserInteractive), dpi $([W]::GetDpiForSystem()), screens $([W]::GetSystemMetrics(80)), remote $([W]::GetSystemMetrics(0x1000)), digitizer $([W]::GetSystemMetrics(94)), session $((Get-Process -Id $PID).SessionId)"
$on = $false; [void][W]::DwmIsCompositionEnabled([ref]$on); "dwm $on"
$t = New-Object byte[] 400; [BitConverter]::GetBytes([uint32]296).CopyTo($t, 0)
$f = 0L; [void][W]::QueryPerformanceFrequency([ref]$f)
"timing $([W]::DwmGetCompositionTimingInfo([IntPtr]::Zero, $t)) rate $([BitConverter]::ToUInt32($t,4))/$([BitConverter]::ToUInt32($t,8)) period $([BitConverter]::ToUInt64($t,12)) of $f a second, vblank $([BitConverter]::ToUInt64($t,28))"
Get-CimInstance Win32_VideoController | Select-Object Name, DriverVersion, CurrentHorizontalResolution, CurrentVerticalResolution, CurrentRefreshRate | Format-List | Out-String | ForEach-Object Trim
foreach ($k in 1, 5) { $dev = $ctx = [IntPtr]::Zero; $lv = 0; "d3d11 type $k flags bgra: $('{0:x}' -f [W]::D3D11CreateDevice([IntPtr]::Zero, $k, [IntPtr]::Zero, 0x20, [IntPtr]::Zero, 0, 7, [ref]$dev, [ref]$lv, [ref]$ctx)) level $('{0:x}' -f $lv)" }
shot desktop
'--- languages and input methods'
Get-WinUserLanguageList | Format-Table LanguageTag, InputMethodTips | Out-String
Get-ChildItem 'HKLM:\SOFTWARE\Microsoft\CTF\TIP' | ForEach-Object { $k = $_; Get-ChildItem "$($k.PSPath)\LanguageProfile" -ErrorAction SilentlyContinue | ForEach-Object { $l = $_.PSChildName; Get-ChildItem $_.PSPath | ForEach-Object { "$($k.PSChildName) $l $($_.GetValue('Description'))" } } }
(Get-ChildItem 'HKLM:\SYSTEM\CurrentControlSet\Control\Keyboard Layouts').Count
Get-WindowsCapability -Online -Name 'Language.Basic~~~ja*' | Select-Object Name, State
'--- windows of others'
Get-Process | Where-Object MainWindowTitle | Select-Object ProcessName, MainWindowTitle | Format-Table | Out-String
Start-Process "C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe" '--no-first-run --window-size=1100,700 --window-position=60,40 --user-data-dir=C:\edge-try https://example.com/'
Start-Sleep 8; shot edge
Start-Process notepad; Start-Sleep 3; shot notepad
'--- another scale'
foreach ($k in 2, 0) { [W]::SystemParametersInfoW(0x9F, $k, [IntPtr]::Zero, 1); Start-Sleep 3; "scale $k dpi $([W]::GetDpiForSystem())"; shot "scale-$k" }
$r = 0; [void][W]::SystemParametersInfoW(0x9E, 0, [ref]$r, 0); "override $r"
exit 0
