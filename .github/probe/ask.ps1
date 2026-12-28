# The network goes and comes back (first only the way out, then the whole adapter), ours beside Chrome, and Windows closes the browser and starts it again, as after an update that restarts the computer: with the Restart Manager, which asks the same of a program.
mkdir out -Force | Out-Null
Add-Type -AssemblyName System.Drawing, System.Windows.Forms, UIAutomationClient, UIAutomationTypes
Add-Type -Path .github\probe\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms
Add-Type @"
using System; using System.Runtime.InteropServices; using System.Text;
public static class Rm {
  [StructLayout(LayoutKind.Sequential)] struct Who { public int id; public System.Runtime.InteropServices.ComTypes.FILETIME start; }
  [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)] struct Info { public Who who; [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 256)] public string name; [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 64)] public string service; public int type; public uint status, session; [MarshalAs(UnmanagedType.Bool)] public bool returns; }
  [DllImport("rstrtmgr", CharSet = CharSet.Unicode)] static extern int RmStartSession(out uint session, int flags, StringBuilder key);
  [DllImport("rstrtmgr")] static extern int RmEndSession(uint session);
  [DllImport("rstrtmgr", CharSet = CharSet.Unicode)] static extern int RmRegisterResources(uint session, uint files, string[] names, uint n, [In] Who[] all, uint services, string[] those);
  [DllImport("rstrtmgr")] static extern int RmGetList(uint session, out uint needed, ref uint n, [In, Out] Info[] all, ref uint reasons);
  [DllImport("rstrtmgr")] static extern int RmShutdown(uint session, uint flags, IntPtr status);
  [DllImport("rstrtmgr")] static extern int RmRestart(uint session, int flags, IntPtr status);
  static uint session;
  public static string Begin(int id) {
    int a = RmStartSession(out session, 0, new StringBuilder(64)); long t = System.Diagnostics.Process.GetProcessById(id).StartTime.ToFileTime();
    var who = new Who { id = id }; who.start.dwLowDateTime = (int)(t & 0xFFFFFFFF); who.start.dwHighDateTime = (int)(t >> 32);
    int b = RmRegisterResources(session, 0, null, 1, new[] { who }, 0, null); uint needed, n = 5, reasons = 0; var all = new Info[5]; int c = RmGetList(session, out needed, ref n, all, ref reasons);
    return string.Format("began {0}, {1}, {2}: '{3}' of the kind {4}, comes back: {5}, reasons against a restart of the computer: {6}", a, b, c, all[0].name, all[0].type, all[0].returns, reasons);
  }
  /// Only if it comes back afterwards.
  public static int Shut() { return RmShutdown(session, 0x10, IntPtr.Zero); }
  public static int Again() { int a = RmRestart(session, 0, IntPtr.Zero); RmEndSession(session); return a; }
}
"@
[Hands]::Sharp(); $n = 0
function shot($name) { $script:n++; [Hands]::Shot("$PWD\out\$('{0:00}' -f $script:n)-$name.png") }
function hands { [Hands]::Do(@($args | ForEach-Object { $_ })) }
$log = "$PWD\out\said.txt"; '' | Set-Content $log -Encoding utf8
$server = Start-Process python ".github\probe\serve.py `"$log`"" -PassThru -WindowStyle Hidden; Start-Sleep 2
function said { Start-Sleep -Milliseconds 300; $script:from = if ($script:from) { $script:from } else { 0 }; $all = @(Get-Content $log -Encoding utf8 | Where-Object { $_ }); (($all | Select-Object -Skip $from) -join ' | ') -replace '### / \| ', ''; $script:from = $all.Count }
function clock { '{0:0.00}' -f (([DateTimeOffset]::UtcNow.ToUnixTimeMilliseconds() % 1000000) / 1000) }
$A = [System.Windows.Automation.AutomationElement]; $S = [System.Windows.Automation.TreeScope]
function ours { $A::RootElement.FindAll($S::Children, (New-Object System.Windows.Automation.PropertyCondition $A::ClassNameProperty, 'Hemoglobin')) }
function tabs { foreach ($w in ours) { foreach ($e in $w.FindAll($S::Descendants, (New-Object System.Windows.Automation.PropertyCondition $A::ControlTypeProperty, ([System.Windows.Automation.ControlType]::TabItem)))) { $on = try { $e.GetCurrentPattern([System.Windows.Automation.SelectionItemPattern]::Pattern).Current.IsSelected } catch { '?' }; "$($e.Current.Name)$(if ($on -eq $true) { ' (shown)' })" } } }
function processes { Get-CimInstance Win32_Process | Where-Object { $_.Name -match '^(hemo|Hemoglobin)' } | ForEach-Object { "    $($_.ProcessId) of $($_.ParentProcessId): $($_.CommandLine)" } }
function windows_of { (Get-CimInstance Win32_Process | Where-Object { $_.CommandLine -match '--user32' } | Select-Object -First 1).ProcessId }
$zip = Get-ChildItem next -Recurse -Filter hemoglobin-windows-x86_64.zip | Select-Object -First 1; & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName hemo.exe
$ways = Get-NetRoute -DestinationPrefix '0.0.0.0/0', '::/0' -ErrorAction SilentlyContinue; $up = Get-NetAdapter | Where-Object Status -eq 'Up'
"ways out: $(($ways | ForEach-Object { "$($_.DestinationPrefix) by $($_.NextHop) on $($_.InterfaceAlias)" }) -join ', '); adapters: $(($up | ForEach-Object { "$($_.Name) ($($_.InterfaceDescription))" }) -join ', '); addresses: $((Get-NetIPAddress | ForEach-Object { $_.IPAddress }) -join ', ')"
"  $((Get-NetAdapter | ForEach-Object { "$($_.Name): $($_.Status), hardware $($_.HardwareInterface), connector $($_.ConnectorPresent)" }) -join '; ')"
# Whatever goes wrong here, the machine is back in its network after a while.
$names = ($up | ForEach-Object { "'$($_.Name)'" }) -join ','; Start-Process powershell "-NoProfile -Command `"Start-Sleep 150; Enable-NetAdapter -Name $names -Confirm:`$false`"" -WindowStyle Hidden
$chrome = "$env:ProgramFiles\Google\Chrome\Application\chrome.exe"; Start-Process $chrome "--no-first-run --no-default-browser-check --user-data-dir=$PWD\chrome http://127.0.0.1:8765/away.html?chrome"; Start-Sleep 5
$hemo = Start-Process .\hemo.exe 'http://127.0.0.1:8765/away.html?ours' -PassThru; $null = $hemo.Handle; Start-Sleep 5; [Hands]::Restore(); hands wait 500; "$(clock): $(said)"
$before = (Get-Process -Id $hemo.Id).TotalProcessorTime.TotalMilliseconds; Start-Sleep 10; "at rest the browser took $([int]((Get-Process -Id $hemo.Id).TotalProcessorTime.TotalMilliseconds - $before)) ms in 10 s; $(said)"
function page_of($what) { "  ${what}: '$([Hands]::Title())'" }
function waits_for($like, $most = 30) { $t = Get-Date; while ([Hands]::Title() -notmatch $like -and ((Get-Date) - $t).TotalSeconds -lt $most) { Start-Sleep -Milliseconds 100 }; "  '$([Hands]::Title())' after $('{0:0.0}' -f ((Get-Date) - $t).TotalSeconds) s" }
'=== the way out goes, but the adapter keeps its address: still in a network'; "  $(clock)"; $ways | Remove-NetRoute -Confirm:$false; Start-Sleep 3; "  $(said)"
hands key ctrl+t wait 500 type 'https://example.com/' key enter; waits_for "Can't|open|example" 25; Start-Sleep 1; page_of 'a website'; shot 'no-way'; hands key ctrl+w wait 400
hands key ctrl+t wait 500 type 'http://127.0.0.1:8765/away.html?two' key enter wait 1500; page_of 'a page of this computer'; hands key ctrl+w wait 500; "  $(said)"
'=== and is back'; "  $(clock)"; foreach ($w in $ways) { New-NetRoute -DestinationPrefix $w.DestinationPrefix -InterfaceIndex $w.InterfaceIndex -NextHop $w.NextHop -RouteMetric $w.RouteMetric -PolicyStore ActiveStore | Out-Null }; Start-Sleep 2; "  $(said)"
'=== a short break'; "  $(clock)"; $ways | Remove-NetRoute -Confirm:$false; Start-Sleep -Milliseconds 100; foreach ($w in $ways) { New-NetRoute -DestinationPrefix $w.DestinationPrefix -InterfaceIndex $w.InterfaceIndex -NextHop $w.NextHop -RouteMetric $w.RouteMetric -PolicyStore ActiveStore | Out-Null }; Start-Sleep 3; "  $(clock): $(said)"
'=== the adapter goes'; "  $(clock)"; $up | Disable-NetAdapter -Confirm:$false; Start-Sleep 3; "  $(clock), addresses: $((Get-NetIPAddress | ForEach-Object { $_.IPAddress }) -join ', '); $(said)"
hands key ctrl+t wait 500 type 'https://example.org/' key enter; waits_for "Can't|open|example" 25; Start-Sleep 1; page_of 'a website'; shot 'no-adapter'
'=== and is back'; "  $(clock)"; $up | Enable-NetAdapter -Confirm:$false; waits_for 'Example Domain' 60; "  $(said)"; shot 'adapter-back'
"handles of the browser: $((Get-Process -Id $hemo.Id).HandleCount)"
# As install.ps1 leaves it: the program without a terminal beside the other one.
Get-Process hemo, Hemoglobin -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 1; mkdir inst | Out-Null; Set-Content inst\remove.ps1 ''
function put { Copy-Item hemo.exe inst\hemo.exe; $program = [IO.File]::ReadAllBytes("$PWD\hemo.exe"); $program[[BitConverter]::ToInt32($program, 60) + 92] = 2; [IO.File]::WriteAllBytes("$PWD\inst\Hemoglobin.exe", $program) }
put
function again($name) {
  "  tabs: $((tabs) -join ' | ')"; "  $([Rm]::Begin((windows_of)))"; $t = Get-Date
  "  shut: $([Rm]::Shut()) after $('{0:0.0}' -f ((Get-Date) - $t).TotalSeconds) s; the browser ended: $($hemo.WaitForExit(8000)), status $($hemo.ExitCode); left: $(@(processes).Count)"
  "  again: $([Rm]::Again())"; Start-Sleep 7; $null = [Hands]::Restore(); hands wait 800; processes | Where-Object { $_ -notmatch '--page' }; "  tabs: $((tabs) -join ' | ')"; shot $name
}
'=== Windows ends it and starts it again'
$hemo = Start-Process inst\Hemoglobin.exe 'http://127.0.0.1:8765/away.html?one', 'http://127.0.0.1:8765/away.html?two' -PassThru; $null = $hemo.Handle; Start-Sleep 5; [Hands]::Restore(); hands wait 500
hands key ctrl+n wait 2500 key ctrl+l wait 300 type 'http://127.0.0.1:8765/away.html?window' key enter wait 1500 key ctrl+t wait 500 type 'http://127.0.0.1:8765/away.html?three#stay' key enter wait 1500; $r = [Hands]::Place(); hands click ([int]($r.Width / 2)) ([int]($r.Height / 2)) wait 500; again 'again'; "  $(said)"
'=== after an update of its own, whose file lies beside while the old one runs'
Get-Process hemo, Hemoglobin -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 1; $hemo = Start-Process inst\Hemoglobin.exe 'http://127.0.0.1:8765/away.html?four' -PassThru; $null = $hemo.Handle; Start-Sleep 5
Get-Item inst\*.exe | ForEach-Object { Rename-Item $_ "$(New-Guid).old" }; put; again 'after-its-own-update'
'=== a private window doesn''t come back'
Get-Process hemo, Hemoglobin -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 1; Start-Process inst\Hemoglobin.exe '--private http://127.0.0.1:8765/away.html?private'; Start-Sleep 5; "  $([Rm]::Begin((windows_of)))"; "  shut, if it came back: $([Rm]::Shut()) (351 means no); still there: $(@(processes).Count -gt 0)"
Get-Process hemo, Hemoglobin, chrome -ErrorAction SilentlyContinue | Stop-Process -Force; Stop-Process $server -Force
exit 0
