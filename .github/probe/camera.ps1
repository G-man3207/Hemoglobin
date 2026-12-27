# What Windows at GitHub has for cameras and microphones, and a camera that only pretends (github.com/smourier/VCamSample, built here, for Windows 11 and Server 2025).
mkdir out -Force | Out-Null
Add-Type -AssemblyName System.Drawing, System.Windows.Forms
Add-Type -Path .github\probe\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms
[Hands]::Sharp()
Add-Type -AssemblyName System.Runtime.WindowsRuntime
$AsTask = ([System.WindowsRuntimeSystemExtensions].GetMethods() | Where-Object { $_.Name -eq 'AsTask' -and $_.GetParameters().Count -eq 1 -and $_.GetParameters()[0].ParameterType.Name -eq 'IAsyncOperation`1' })[0]
function await($op, $type) { $t = $AsTask.MakeGenericMethod($type).Invoke($null, @($op)); $null = $t.Wait(10000); $t.Result }
$Info = [Windows.Devices.Enumeration.DeviceInformation, Windows.Devices.Enumeration, ContentType = WindowsRuntime]; $Infos = [Windows.Devices.Enumeration.DeviceInformationCollection, Windows.Devices.Enumeration, ContentType = WindowsRuntime]
Add-Type @'
using System; using System.Runtime.InteropServices; using System.Text;
public static class Links {
  [DllImport("cfgmgr32", CharSet = CharSet.Unicode)] static extern int CM_Get_Device_Interface_List_SizeW(out int len, ref Guid g, string id, int flags);
  [DllImport("cfgmgr32", CharSet = CharSet.Unicode)] static extern int CM_Get_Device_Interface_ListW(ref Guid g, string id, char[] into, int len, int flags);
  [DllImport("mfplat")] static extern int MFStartup(int version, int how);
  [DllImport("mfsensorgroup")] static extern int MFIsVirtualCameraTypeSupported(int type, out int is_it);
  public static string All(string g) { int n; var guid = new Guid(g); var r = CM_Get_Device_Interface_List_SizeW(out n, ref guid, null, 0); if (r != 0) return "error " + r; var into = new char[n + 1]; r = CM_Get_Device_Interface_ListW(ref guid, null, into, n, 0); return r != 0 ? "error " + r : new string(into).Trim('\0').Replace("\0", "\n    "); }
  public static string Media() { try { int is_it; return "MFStartup " + MFStartup(0x20070, 1).ToString("x") + ", pretend cameras: " + MFIsVirtualCameraTypeSupported(0, out is_it).ToString("x") + " " + is_it; } catch (Exception e) { return e.Message; } }
}
'@
function cameras($when) {
    "$when, video cameras: $([Links]::All('e5323777-f976-4f5b-9b55-b94699c46e44'))"; "  capture: $([Links]::All('65e8773d-8f56-11d0-a3b9-00a0c9223196'))"
    foreach ($kind in 4, 1) { try { "  as apps see them ($kind): $((await ($Info::FindAllAsync($kind)) $Infos | ForEach-Object { "$($_.Name) $($_.Id)" }) -join '; ')" } catch { "  $_" } }
}
"--- what there is"
Get-Service FrameServer, FrameServerMonitor, camsvc, Audiosrv -ErrorAction SilentlyContinue | Format-Table Name, Status, StartType | Out-String
Get-WindowsFeature *Media* -ErrorAction SilentlyContinue | Format-Table Name, InstallState | Out-String
foreach ($d in 'mf', 'mfplat', 'mfreadwrite', 'mfsensorgroup') { "$d $(Test-Path C:\Windows\System32\$d.dll)" }
[Links]::Media()
foreach ($root in 'HKCU:', 'HKLM:') { foreach ($x in 'webcam', 'microphone') { foreach ($k in $x, "$x\NonPackaged") { $p = "$root\Software\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\$k"; "$p $((Get-ItemProperty $p -ErrorAction SilentlyContinue).Value)" } } }
cameras 'before'
"--- the camera"
git clone -q --depth 1 https://github.com/smourier/VCamSample C:\vcam 2>&1 | Out-Null
$ms = & "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe" -latest -requires Microsoft.Component.MSBuild -find 'MSBuild\**\Bin\MSBuild.exe' | Select-Object -First 1; "$ms"
$t = Measure-Command {
    & $ms C:\vcam\VCamSample.sln -t:restore -p:RestorePackagesConfig=true -v:minimal 2>&1 | Out-File out\vcam-build.txt
    & $ms C:\vcam\VCamSample.sln -p:Configuration=Release -p:Platform=x64 -m -v:minimal 2>&1 | Out-File out\vcam-build.txt -Append
}
"built in $([int]$t.TotalSeconds) s"; Get-Content out\vcam-build.txt -Tail 12
$d = Get-ChildItem C:\vcam -Recurse -Filter VCamSampleSource.dll | Select-Object -First 1; $e = Get-ChildItem C:\vcam -Recurse -Filter VCamSample.exe | Select-Object -First 1; "$($d.FullName) $($d.Length), $($e.FullName) $($e.Length)"
if ($d -and $e) {
    mkdir out\vcam -Force | Out-Null; Copy-Item $d.FullName, $e.FullName out\vcam
    $r = Start-Process regsvr32 "/s `"$($d.FullName)`"" -Wait -PassThru; "registered: $($r.ExitCode)"
    Start-Process $e.FullName; Start-Sleep 6; [Hands]::Shot("$PWD\out\vcam.png"); cameras 'after'
    Get-Service FrameServer, FrameServerMonitor -ErrorAction SilentlyContinue | Format-Table Name, Status | Out-String
}
exit 0
