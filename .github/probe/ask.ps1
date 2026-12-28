# What Windows counts as the local intranet, in which a browser signs in by itself: the zone of some addresses, and what the user lets a program do there, under several settings.
mkdir out -Force | Out-Null
$src = @'
using System; using System.Runtime.InteropServices;
[ComImport, Guid("79eac9ee-baf9-11ce-8c82-00aa004ba90b"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
public interface IManager {
  [PreserveSig] int SetSecuritySite(IntPtr site);
  [PreserveSig] int GetSecuritySite(out IntPtr site);
  [PreserveSig] int MapUrlToZone([MarshalAs(UnmanagedType.LPWStr)] string url, out uint zone, uint flags);
  [PreserveSig] int GetSecurityId([MarshalAs(UnmanagedType.LPWStr)] string url, IntPtr id, IntPtr size, IntPtr zero);
  [PreserveSig] int ProcessUrlAction([MarshalAs(UnmanagedType.LPWStr)] string url, uint action, out uint policy, uint bytes, IntPtr about, uint size, uint flags, uint zero);
}
public static class Zone {
  [DllImport("urlmon.dll")] static extern int CoInternetCreateSecurityManager(IntPtr from, out IManager manager, uint zero);
  [DllImport("wininet.dll")] public static extern bool InternetSetOptionW(IntPtr h, int what, IntPtr with, int bytes);
  static IManager one;
  public static string Of(string url) {
    if (one == null) CoInternetCreateSecurityManager(IntPtr.Zero, out one, 0);
    string s = "";
    foreach (uint flags in new uint[] { 0, 0x4000, 0x1000 }) { uint zone; int r = one.MapUrlToZone(url, out zone, flags); s += (r == 0 ? zone.ToString() : r.ToString("X")) + " "; }
    uint policy; int p = one.ProcessUrlAction(url, 0x1A00, out policy, 4, IntPtr.Zero, 0, 1, 0);
    return s + "logon " + policy.ToString("X") + (p == 0 ? "" : " (" + p.ToString("X") + ")");
  }
  public static void Changed() { InternetSetOptionW(IntPtr.Zero, 39, IntPtr.Zero, 0); InternetSetOptionW(IntPtr.Zero, 37, IntPtr.Zero, 0); }
}
'@
Add-Type -TypeDefinition $src -OutputAssembly "$PWD\out\zone.dll"
$all = 'http://localhost/', 'http://localhost:8765/', 'http://127.0.0.1/', 'http://wiki/', 'https://wiki:8443/', 'http://wiki.corp.example/', 'https://wiki.corp.example/', 'http://login.corp.example/', 'https://login.corp.example/', 'http://example.com/', 'http://10.1.2.3/', 'http://evil.example@wiki/', 'http://wiki.corp.example./', 'http://xn--bcher-kva.corp.example/'
@"
Add-Type -Path '$PWD\out\zone.dll'
foreach (`$u in $(($all | ForEach-Object { "'$_'" }) -join ',')) { '  {0,-38} {1}' -f `$u, [Zone]::Of(`$u) }
"@ | Set-Content out\say.ps1
function say($what) { "--- $what (zone; without the lists by hand; without what it remembers)"; $t = Get-Date; pwsh -NoProfile -File out\say.ps1; "  $([int]((Get-Date) - $t).TotalMilliseconds) ms with the start" }
$I = 'Software\Microsoft\Windows\CurrentVersion\Internet Settings'; $M = "HKCU:\$I\ZoneMap"
"=== $((Get-CimInstance Win32_OperatingSystem).Caption), domain: $((Get-CimInstance Win32_ComputerSystem).PartOfDomain)"
foreach ($k in "HKCU:\$I\ZoneMap", "HKLM:\$I\ZoneMap", "HKCU:\$I\Zones\1", "HKLM:\$I\Zones\1", "HKCU:\$I") { "$k`: $((Get-ItemProperty $k -ErrorAction SilentlyContinue | Select-Object AutoDetect, IntranetName, ProxyByPass, UNCAsIntranet, IEHarden, 1A00, Flags, DisplayName, ProxyEnable, AutoConfigURL | Out-String).Trim() -replace '\s*\r?\n\s*', '; ')" }
say 'as it is'
function rules($auto, $name, $by, $unc) { New-Item $M -Force -ErrorAction SilentlyContinue | Out-Null; foreach ($x in @('AutoDetect', $auto), @('IntranetName', $name), @('ProxyByPass', $by), @('UNCAsIntranet', $unc)) { if ($null -eq $x[1]) { Remove-ItemProperty $M $x[0] -ErrorAction SilentlyContinue } else { Set-ItemProperty $M $x[0] $x[1] -Type DWord } } }
function harden($on) { foreach ($k in "HKCU:\$I\ZoneMap", "HKLM:\$I\ZoneMap") { if (Test-Path $k) { Set-ItemProperty $k IEHarden $on -Type DWord -ErrorAction SilentlyContinue } } }
harden 0
rules 1 $null $null $null; say 'AutoDetect, as on a Windows for people'
rules 0 1 1 1; say 'no AutoDetect, names without a dot, what bypasses the proxy, UNC'
Set-ItemProperty "HKCU:\$I" ProxyEnable 1; Set-ItemProperty "HKCU:\$I" ProxyServer '127.0.0.1:3128'; Set-ItemProperty "HKCU:\$I" ProxyOverride '*.corp.example;<local>'; [void][Reflection.Assembly]::LoadFrom("$PWD\out\zone.dll"); [Zone]::Changed()
say 'the same with a proxy, not for *.corp.example'
rules 1 $null $null $null; say 'the same proxy, with AutoDetect'
Set-ItemProperty "HKCU:\$I" ProxyEnable 0; Remove-ItemProperty "HKCU:\$I" ProxyOverride
@'
import http.server
class H(http.server.BaseHTTPRequestHandler):
    def do_GET(s):
        open(r'out\asked.txt', 'a').write(s.path + ' ' + (s.headers.get('User-Agent') or '') + '\n'); s.send_response(200); s.send_header('Content-Type', 'application/x-ns-proxy-autoconfig'); s.end_headers()
        s.wfile.write(b'function FindProxyForURL(url, host) { return host == "login.corp.example" ? "PROXY 127.0.0.1:3128" : "DIRECT" }')
    def log_message(s, *a): pass
http.server.ThreadingHTTPServer(('127.0.0.1', 8770), H).serve_forever()
'@ | Set-Content out\pacs.py -Encoding ascii
$pac = Start-Process python "`"$PWD\out\pacs.py`"" -PassThru -WindowStyle Hidden; Start-Sleep 2
Set-ItemProperty "HKCU:\$I" AutoConfigURL 'http://127.0.0.1:8770/a.pac'; [Zone]::Changed()
say 'a script that sends all directly but for login.corp.example, with AutoDetect'
rules 0 1 1 1; say 'the same script, no AutoDetect'
"asked for the script: $(if (Test-Path out\asked.txt) { (Get-Content out\asked.txt | Group-Object | ForEach-Object { "$($_.Count) x $($_.Name)" }) -join '; ' })"
Remove-ItemProperty "HKCU:\$I" AutoConfigURL; [Zone]::Changed()
rules 1 $null $null $null
New-Item "$M\Domains\corp.example\wiki" -Force | Out-Null; Set-ItemProperty "$M\Domains\corp.example\wiki" https 1 -Type DWord
say 'https://wiki.corp.example by hand'
$P = "HKLM:\Software\Policies\Microsoft\Windows\CurrentVersion\Internet Settings"; New-Item "$P\ZoneMapKey" -Force | Out-Null; Set-ItemProperty $P ListBox_Support_ZoneMapKey 1 -Type DWord; Set-ItemProperty "$P\ZoneMapKey" 'https://login.corp.example' '1'; Set-ItemProperty "$P\ZoneMapKey" '*.corp.example' '1'
say 'https://login.corp.example and *.corp.example by the company'
Set-ItemProperty "HKCU:\$I\Zones\1" 1A00 0x10000 -Type DWord; say 'and the user wants to be asked in the intranet'
Set-ItemProperty "HKCU:\$I\Zones\1" 1A00 0x30000 -Type DWord; say 'and nobody signs in there'
"--- one process that goes on running"
$null = [Zone]::Of('https://login.corp.example/'); "  before: $([Zone]::Of('https://login.corp.example/'))"; Remove-ItemProperty "$P\ZoneMapKey" 'https://login.corp.example'; Remove-ItemProperty "$P\ZoneMapKey" '*.corp.example'; Set-ItemProperty "HKCU:\$I\Zones\1" 1A00 0 -Type DWord; Start-Sleep 1; "  one second after it was taken back: $([Zone]::Of('https://login.corp.example/')) | $([Zone]::Of('http://login.corp.example/'))"
Set-ItemProperty "$P\ZoneMapKey" 'https://login.corp.example' '1'; Start-Sleep 1; "  and given again: $([Zone]::Of('https://login.corp.example/'))"
Stop-Process $pac
exit 0
