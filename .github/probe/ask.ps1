# What Windows says of a script for proxies that names several ways, one after the other: the usual call, and the newer one that tells each of them, also DIRECT.
mkdir out -Force | Out-Null
$src = (Get-Content .github\probe\way.cs -Raw); Add-Type -TypeDefinition $src
Add-Type @'
using System; using System.Runtime.InteropServices; using System.Threading;
public static class More {
  [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)] struct Options { public uint flags, detect; public string address; public IntPtr zero; public uint zero2; public bool logon; }
  [StructLayout(LayoutKind.Sequential)] struct Result { public uint count; public IntPtr all; }
  delegate void Done(IntPtr h, IntPtr about, uint what, IntPtr info, uint size);
  [DllImport("winhttp", CharSet = CharSet.Unicode, SetLastError = true)] static extern IntPtr WinHttpOpen(string agent, uint how, IntPtr a, IntPtr b, uint flags);
  [DllImport("winhttp")] static extern IntPtr WinHttpSetStatusCallback(IntPtr h, Done f, uint what, IntPtr zero);
  [DllImport("winhttp")] static extern uint WinHttpCreateProxyResolver(IntPtr s, out IntPtr r);
  [DllImport("winhttp", CharSet = CharSet.Unicode)] static extern uint WinHttpGetProxyForUrlEx(IntPtr r, string url, ref Options o, IntPtr about);
  [DllImport("winhttp")] static extern uint WinHttpGetProxyResult(IntPtr r, out Result all);
  static Done keep;
  public static string For(string url, string script) {
    var s = WinHttpOpen("x", 1, IntPtr.Zero, IntPtr.Zero, 0x10000000); var e = new ManualResetEvent(false); uint said = 0; keep = (h, a, what, i, n) => { said = what; e.Set(); }; WinHttpSetStatusCallback(s, keep, 0x1000000 | 0x200000, IntPtr.Zero);
    IntPtr r; WinHttpCreateProxyResolver(s, out r); var o = new Options { flags = 2, address = script }; var c = WinHttpGetProxyForUrlEx(r, url, ref o, IntPtr.Zero); if (c != 997) return "error " + c; e.WaitOne(15000); if (said != 0x1000000) return "failed " + said.ToString("X");
    Result all; WinHttpGetProxyResult(r, out all); var t = all.count + ":"; for (int k = 0; k < all.count; k++) { var at = all.all + k * 32; t += " [" + (Marshal.ReadInt32(at) != 0 ? "proxy" : "direct") + " " + Marshal.ReadInt32(at + 8) + " " + Marshal.PtrToStringUni(Marshal.ReadIntPtr(at + 16)) + ":" + Marshal.ReadInt16(at + 24) + "]"; } return t;
  }
}
'@
@'
import http.server
body = b'''function FindProxyForURL(url, host) {
  if (host == "two.test") return "PROXY a.corp:8080; PROXY b.corp:3128";
  if (host == "direct.test") return "PROXY a.corp:8080; DIRECT";
  if (host == "first.test") return "DIRECT; PROXY a.corp:8080";
  if (host == "mixed.test") return "HTTPS c.corp:443; SOCKS5 d.corp:1080; PROXY a.corp:8080; DIRECT";
  if (host == "none.test") return "DIRECT";
  return "PROXY a.corp:8080" }'''
class H(http.server.BaseHTTPRequestHandler):
    def do_GET(s): s.send_response(200); s.send_header('Content-Type', 'application/x-ns-proxy-autoconfig'); s.end_headers(); s.wfile.write(body)
    def log_message(s, *a): pass
http.server.ThreadingHTTPServer(('127.0.0.1', 8770), H).serve_forever()
'@ | Set-Content out\pacs.py -Encoding ascii
$p = Start-Process python "`"$PWD\out\pacs.py`"" -PassThru -WindowStyle Hidden; Start-Sleep 2
foreach ($h in 'two', 'direct', 'first', 'mixed', 'none', 'other') { "$h`: the usual call: $([Way]::For("http://$h.test/", 'http://127.0.0.1:8770/a.pac')) | the newer one: $([More]::For("http://$h.test/", 'http://127.0.0.1:8770/a.pac'))" }
Stop-Process $p
exit 0
