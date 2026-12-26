# Questions to Windows. Goes away again.
$ErrorActionPreference = 'Continue'
mkdir out -Force | Out-Null
Add-Type @'
using System; using System.Text; using System.Diagnostics; using System.Runtime.InteropServices;
public static class W {
  [DllImport("dwmapi")] public static extern int DwmFlush();
  [DllImport("dwmapi")] public static extern int DwmGetCompositionTimingInfo(IntPtr w, byte[] t);
  [DllImport("dcomp")] public static extern int DCompositionWaitForCompositorClock(uint n, IntPtr h, uint ms);
  [DllImport("user32")] public static extern IntPtr MonitorFromPoint(long p, uint f);
  [DllImport("user32")] public static extern bool SystemParametersInfoW(uint a, uint b, ref int c, uint d);
  [DllImport("user32")] public static extern int GetSystemMetricsForDpi(int i, uint dpi);
  public static string Beats(int n, bool other) {
    var s = Stopwatch.StartNew(); var last = s.Elapsed.TotalMilliseconds; var o = "";
    for (int i = 0; i < n; i++) { int r = other ? DCompositionWaitForCompositorClock(0, IntPtr.Zero, 1000) : DwmFlush(); var t = s.Elapsed.TotalMilliseconds; o += (t - last).ToString("0.0") + (r != 0 ? "(" + r.ToString("x") + ")" : "") + " "; last = t; }
    return o;
  }
}
'@
'--- beats of the compositor'
"DwmFlush: $([W]::Beats(20, $false))"
try { "compositor clock: $([W]::Beats(20, $true))" } catch { "$_" }
foreach ($size in 288..300) { $t = New-Object byte[] 400; [BitConverter]::GetBytes([uint32]$size).CopyTo($t, 0); $r = [W]::DwmGetCompositionTimingInfo([IntPtr]::Zero, $t); if ($r -eq 0) { "size $size rate $([BitConverter]::ToUInt32($t,4))/$([BitConverter]::ToUInt32($t,8)) period $([BitConverter]::ToUInt64($t,12)) vblank $([BitConverter]::ToUInt64($t,28))" } }
'--- numbers'
foreach ($i in @{4='caption'; 30='size button'; 31='size button high'; 32='frame x'; 33='frame y'; 92='padded'; 36='double click x'; 68='drag x'; 94='digitizer'}.GetEnumerator()) { "$($i.Value): $([W]::GetSystemMetricsForDpi($i.Key, 96)) $([W]::GetSystemMetricsForDpi($i.Key, 144))" }
foreach ($a in @{0x68='wheel lines'; 0x6C='wheel characters'; 0x1042='animations'}.GetEnumerator()) { $v = 0; [void][W]::SystemParametersInfoW($a.Key, 0, [ref]$v, 0); "$($a.Value): $v" }
Get-ItemProperty HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize | Out-String
'--- fonts of signs'
Get-ChildItem C:\Windows\Fonts -Filter 'seg*' | Select-Object -ExpandProperty Name
'--- languages to add'
Get-Command *Language*, *WindowsCapability* | Select-Object -ExpandProperty Name
exit 0
