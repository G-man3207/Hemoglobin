# How long WinHttpGetIEProxyConfigForCurrentUser takes, which our browser asks before a request (driver, issues 46 and 48), and the list of the computer's addresses: as the computer is, and with
# what they may lean on taken away.
$ErrorActionPreference = 'Continue'
New-Item -ItemType Directory -Force out | Out-Null
$said = "$env:GITHUB_WORKSPACE\out\ways.txt"
Add-Type -TypeDefinition @'
using System; using System.Diagnostics; using System.Runtime.InteropServices; using System.Threading; using System.Collections.Generic; using System.Linq;
public static class Ways {
  [StructLayout(LayoutKind.Sequential)] struct Conf { public int detect; public IntPtr url, proxy, bypass; }
  [DllImport("winhttp.dll", SetLastError = true)] static extern bool WinHttpGetIEProxyConfigForCurrentUser(ref Conf c);
  // As in the browser: each time on a thread of its own. ms for each: the first one, the middle and the slowest of `n`, with `pause` ms in between.
  public static string Ask(int n, int pause) {
    var all = new List<double>(); string what = "";
    for (int i = 0; i < n; i++) {
      double ms = -1; var t = new Thread(() => { var c = new Conf(); var w = Stopwatch.StartNew(); bool ok = WinHttpGetIEProxyConfigForCurrentUser(ref c); ms = w.Elapsed.TotalMilliseconds;
        what = (ok ? "ok" : "error " + Marshal.GetLastWin32Error()) + " detect " + c.detect + " script " + Marshal.PtrToStringUni(c.url) + " proxy " + Marshal.PtrToStringUni(c.proxy); });
      t.Start(); if (!t.Join(60000)) { all.Add(60000); break; } all.Add(ms); if (pause > 0) Thread.Sleep(pause);
    }
    var s = all.OrderBy(x => x).ToList();
    return string.Format("first {0:F1} ms, middle {1:F1}, slowest {2:F1} of {3}; {4}", all[0], s[s.Count / 2], s[s.Count - 1], s.Count, what);
  }
  // The other thing that the network's loop waits for, once a second at the most: which addresses the computer has, by a new socket and SIO_GET_INTERFACE_LIST as in Blood's std.
  public static string Addresses(int n, int pause) {
    var all = new List<double>(); int bytes = 0;
    for (int i = 0; i < n; i++) {
      var w = Stopwatch.StartNew(); var into = new byte[76 * 64];
      using (var s = new System.Net.Sockets.Socket(System.Net.Sockets.AddressFamily.InterNetwork, System.Net.Sockets.SocketType.Dgram, System.Net.Sockets.ProtocolType.Udp)) bytes = s.IOControl(0x4004747F, null, into);
      all.Add(w.Elapsed.TotalMilliseconds); if (pause > 0) Thread.Sleep(pause);
    }
    var o = all.OrderBy(x => x).ToList();
    return string.Format("first {0:F2} ms, middle {1:F2}, slowest {2:F2} of {3}; {4} addresses", all[0], o[o.Count / 2], o[o.Count - 1], o.Count, bytes / 76);
  }
}
'@
function Say($x) { $x | Tee-Object -Append $said }
function Try-It($name) { Say ("{0,-46} {1}" -f $name, [Ways]::Ask(12, 200)); Say ("{0,-46} {1}" -f '    its addresses', [Ways]::Addresses(12, 50)) }
$os = Get-CimInstance Win32_OperatingSystem; Say "$($os.Caption) $($os.BuildNumber)"
Get-Service RasMan, RasAuto, WinHttpAutoProxySvc, Dhcp, Dnscache, iphlpsvc, NlaSvc, netprofm, RemoteAccess -ErrorAction SilentlyContinue | ForEach-Object { Say "  $($_.Name) $($_.Status) $($_.StartType)" }
Try-It 'as it is'
Start-Sleep 5; Try-It 'after five quiet seconds'
$key = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Internet Settings'
$raw = (Get-ItemProperty "$key\Connections" -ErrorAction SilentlyContinue).DefaultConnectionSettings; Say "  DefaultConnectionSettings: $(if ($raw) { ($raw[0..15] | ForEach-Object { $_.ToString('x2') }) -join ' ' } else { 'none' })"
foreach ($s in 'RasMan', 'WinHttpAutoProxySvc', 'NlaSvc', 'netprofm', 'iphlpsvc', 'RasAuto', 'Dnscache') {
  $was = (Get-Service $s -ErrorAction SilentlyContinue); if (-not $was) { continue }
  Stop-Service $s -Force -ErrorAction SilentlyContinue; $now = (Get-Service $s).Status; Try-It "$s stopped ($now)"
  $k = "HKLM:\SYSTEM\CurrentControlSet\Services\$s"; $start = (Get-ItemProperty $k).Start; Set-ItemProperty $k Start 4 -ErrorAction SilentlyContinue; Stop-Service $s -Force -ErrorAction SilentlyContinue; Try-It "$s disabled ($((Get-Service $s).Status))"
  Set-ItemProperty $k Start $start -ErrorAction SilentlyContinue; if ($was.Status -eq 'Running') { Start-Service $s -ErrorAction SilentlyContinue }
}
# A connection by VPN that is there and not used, as laptops of companies have.
try { Add-VpnConnection -Name probe -ServerAddress 192.0.2.7 -TunnelType Ikev2 -ErrorAction Stop; Try-It 'a VPN that is not connected'; Stop-Service RasMan -Force -ErrorAction SilentlyContinue; Try-It 'a VPN, and RasMan stopped'; $j = Start-Job { rasdial probe }; Start-Sleep 1; Try-It 'a VPN that is dialling'; Remove-Job $j -Force; rasdial /disconnect | Out-Null; Remove-VpnConnection -Name probe -Force } catch { Say "  no VPN: $_" }
# Settings that ask the network: "detect automatically", and a script on a server that doesn't answer.
$old = Get-ItemProperty $key
Set-ItemProperty $key AutoConfigURL 'http://192.0.2.9/proxy.pac'; Try-It 'a script at an address that never answers'; Set-ItemProperty $key AutoConfigURL 'http://no-such-name.example/proxy.pac'; Try-It 'a script at a name that is not there'; Remove-ItemProperty $key AutoConfigURL
# Name servers that never answer: the runner itself needs the net again afterwards.
$if = Get-DnsClientServerAddress -AddressFamily IPv4 | Where-Object { $_.ServerAddresses.Count -gt 0 }
$if | ForEach-Object { Set-DnsClientServerAddress -InterfaceIndex $_.InterfaceIndex -ServerAddresses 192.0.2.1 }; Clear-DnsClientCache
Try-It 'name servers that never answer'; Stop-Service WinHttpAutoProxySvc -Force -ErrorAction SilentlyContinue; Try-It 'the same, WinHttpAutoProxySvc stopped'
$if | ForEach-Object { Set-DnsClientServerAddress -InterfaceIndex $_.InterfaceIndex -ServerAddresses $_.ServerAddresses }
Try-It 'as it was'
