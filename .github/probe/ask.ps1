# How long Windows takes to say that nobody listens at a port, or that nobody answers at all, as it is and with SIO_TCP_INITIAL_RTO (mstcpip.h: how long the first wait is, and how often it knocks again; 0xFE: never). By plain sockets, without us.
$ErrorActionPreference = 'Continue'; mkdir out -Force | Out-Null
Add-Type @"
using System; using System.Diagnostics; using System.Net; using System.Net.Sockets;
public static class Knock {
  public static string On(string to, int port, int rtt, int again) { var a = IPAddress.Parse(to); var s = new Socket(a.AddressFamily, SocketType.Stream, ProtocolType.Tcp); string how = "";
    if (again >= 0) try { s.IOControl(unchecked((int)0x98000011), new byte[] { (byte)rtt, (byte)(rtt >> 8), (byte)again, 0 }, null); } catch (SocketException e) { how = " (ioctl " + e.SocketErrorCode + ")"; }
    var c = Stopwatch.StartNew(); string said; try { s.Connect(new IPEndPoint(a, port)); said = "connected"; } catch (SocketException e) { said = e.SocketErrorCode.ToString(); } var ms = c.Elapsed.TotalMilliseconds; s.Close(); return ms.ToString("0.0") + " " + said + how; } }
"@
"$((Get-CimInstance Win32_OperatingSystem).Caption) $([Environment]::OSVersion.Version)"
function name-of($h) { try { ([Net.Dns]::GetHostAddresses($h) | Where-Object AddressFamily -eq 'InterNetwork' | Select-Object -First 1).ToString() } catch { $null } }
$door = [Net.Sockets.TcpListener]::new([Net.IPAddress]::Loopback, 9333); $door.Start()
$mine = (Get-NetIPAddress -AddressFamily IPv4 | Where-Object { $_.IPAddress -notmatch '^127' } | Select-Object -First 1).IPAddress; $gate = (Get-NetRoute -DestinationPrefix 0.0.0.0/0 -ErrorAction SilentlyContinue | Select-Object -First 1).NextHop
$places = [ordered]@{ "127.0.0.1, nobody" = @('127.0.0.1', 9334); "::1, nobody" = @('::1', 9334); "127.0.0.1, somebody" = @('127.0.0.1', 9333); "this computer by its number ($mine), nobody" = @($mine, 9334); "the way out ($gate), nobody" = @($gate, 9334); 'neverssl.com, no https' = @((name-of 'neverssl.com'), 443); 'scanme.nmap.org, a closed port' = @((name-of 'scanme.nmap.org'), 9334); 'nobody anywhere (10.255.255.1)' = @('10.255.255.1', 81) }
foreach ($k in $places.Keys) { $to, $port = $places[$k]; if (-not $to) { "=== ${k}: no address"; continue }; "=== $k"
  foreach ($way in @(@('as it is', 0, -1), @('never again', 0xFFFF, 0xFE), @('never again, first wait of 300 ms', 300, 0xFE), @('never again, first wait of 1000 ms', 1000, 0xFE), @('once again, first wait of 300 ms', 300, 1))) { $n = if ($k -match 'anywhere') { 1 } else { 4 }; "  $($way[0]): $((1..$n | ForEach-Object { [Knock]::On($to, $port, $way[1], $way[2]) }) -join ' | ')" } }
$door.Stop(); exit 0
