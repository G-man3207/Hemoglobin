# What Windows says when a program asks for the address of a host (getaddrinfo), for both kinds and for IPv4 alone, with and without WSAStartup before: a number that is written short, localhost, the computer itself, a name that isn't there.
mkdir out -Force | Out-Null
Add-Type @"
using System; using System.Diagnostics; using System.Runtime.InteropServices; using System.Text;
public static class N {
  [DllImport("ws2_32", CharSet = CharSet.Ansi)] static extern int getaddrinfo(string host, string service, IntPtr about, out IntPtr list); [DllImport("ws2_32")] static extern void freeaddrinfo(IntPtr list); [DllImport("ws2_32")] static extern int WSAStartup(short v, IntPtr data);
  public static int Start() { return WSAStartup(0x202, Marshal.AllocHGlobal(1000)); }
  public static string Ask(string host, int family, int kind) { var about = Marshal.AllocHGlobal(48); for (int i = 0; i < 48; i++) Marshal.WriteByte(about, i, 0); Marshal.WriteInt32(about, 4, family); Marshal.WriteInt32(about, 8, kind); IntPtr list; var t = Stopwatch.StartNew(); int r = getaddrinfo(host, null, about, out list); var o = new StringBuilder(r + " after " + t.ElapsedMilliseconds + " ms:");
    if (r == 0) { for (var p = list; p != IntPtr.Zero; p = Marshal.ReadIntPtr(p, 40)) { int f = Marshal.ReadInt32(p, 4); var a = Marshal.ReadIntPtr(p, 32); var b = new byte[f == 2 ? 4 : 16]; Marshal.Copy(a + (f == 2 ? 4 : 8), b, 0, b.Length); o.Append(" " + new System.Net.IPAddress(b) + " (kind " + Marshal.ReadInt32(p, 8) + ")"); } freeaddrinfo(list); } return o.ToString(); }
}
"@
"$((Get-CimInstance Win32_OperatingSystem).Caption)"; "before WSAStartup: localhost $([N]::Ask('localhost', 2, 1))"; "WSAStartup: $([N]::Start())"
foreach ($h in 'localhost', '127.1', '0x7f.1', '2130706433', $env:COMPUTERNAME, 'nowhere.invalid', 'example.com', 'one.localhost') { foreach ($f in 0, 2) { "  $h, family ${f}: $([N]::Ask($h, $f, 1))" } }
"the hosts file: $((Get-Content C:\Windows\System32\drivers\etc\hosts | Where-Object { $_ -and $_ -notmatch '^#' }) -join ' | ')"
exit 0
