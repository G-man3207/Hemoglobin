# What Windows says of a script for proxies that names several ways, one after the other: the usual call, and the newer one that tells each of them, also DIRECT. With a build in
$env:ONLY = 'crash'
# next/: where ours and Edge go if nobody gets to the first one, how long that takes, and how long the next time.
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
  if (host == "six.test") return "PROXY [fd00::1]:3128; SOCKS e.corp:1081";
  if (host == "refused.test") return "PROXY 127.0.0.1:9; PROXY 127.0.0.1:3128";
  if (host == "silent.test") return "PROXY 192.0.2.1:3128; DIRECT";
  if (host == "unknown.test") return "PROXY proxy.nowhere.test:8080; DIRECT";
  if (host == "lost.test") return "PROXY 127.0.0.1:10; PROXY 127.0.0.1:11";
  if (host == "here.test") return "DIRECT";
  return "PROXY a.corp:8080" }'''
class H(http.server.BaseHTTPRequestHandler):
    def do_GET(s): s.send_response(200); s.send_header('Content-Type', 'application/x-ns-proxy-autoconfig'); s.end_headers(); s.wfile.write(body)
    def log_message(s, *a): pass
http.server.ThreadingHTTPServer(('127.0.0.1', 8770), H).serve_forever()
'@ | Set-Content out\pacs.py -Encoding ascii
$p = Start-Process python "`"$PWD\out\pacs.py`"" -PassThru -WindowStyle Hidden; Start-Sleep 2
foreach ($h in 'two', 'direct', 'first', 'mixed', 'none', 'six', 'other') { "$h`: the usual call: $([Way]::For("http://$h.test/", 'http://127.0.0.1:8770/a.pac')) | the newer one: $([More]::For("http://$h.test/", 'http://127.0.0.1:8770/a.pac'))" }
$zip = Get-ChildItem next -Recurse -Filter hemoglobin-windows-x86_64.zip -ErrorAction SilentlyContinue | Select-Object -First 1; if (-not $zip) { Stop-Process $p; exit 0 }
& "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName hemo.exe; "ours: $(& .\hemo.exe --version), $((Get-CimInstance Win32_OperatingSystem).Caption)"
"`r`n127.0.0.1 silent.test`r`n127.0.0.1 unknown.test`r`n127.0.0.1 here.test`r`n" | Add-Content "$env:SystemRoot\System32\drivers\etc\hosts"
$log = "$PWD\out\proxy.txt"; '' | Set-Content $log -Encoding ascii; $proxy = Start-Process python "`"$PWD\.github\probe\proxy.py`" `"$log`"" -PassThru -WindowStyle Hidden
mkdir site -Force | Out-Null; '<!doctype html><title>straight</title><h1>straight</h1>' | Set-Content site\a.html -Encoding ascii
$web = Start-Process python '-m http.server 8765 --bind 127.0.0.1 --directory site' -PassThru -WindowStyle Hidden; Start-Sleep 2
"the script is set: $([Way]::Set(5, '', '', 'http://127.0.0.1:8770/a.pac')), $([Way]::Says())"
$ErrorActionPreference = 'Continue'; Add-Type -AssemblyName System.Drawing, System.Windows.Forms; Add-Type -Path .github\probe\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms; [Hands]::Sharp()
$w = Start-Process .\hemo.exe 'http://refused.test:8765/a.html' -PassThru -RedirectStandardError out\window-says.txt; $null = $w.Handle; $t = [Diagnostics.Stopwatch]::StartNew()
while ($t.Elapsed.TotalSeconds -lt 20 -and -not $w.HasExited -and [Hands]::Title() -notmatch 'by 3128') { Start-Sleep -Milliseconds 100 }; "the window, refused.test: '$([Hands]::Title())' after $([int]$t.Elapsed.TotalMilliseconds) ms$(if ($w.HasExited) { ", and it is GONE with $($w.ExitCode)" })"
Get-Content out\window-says.txt | Select-Object -First 40 | ForEach-Object { "    $_" }; $pc = [regex]::Match((Get-Content out\window-says.txt -Raw), 'pc=(0x[0-9a-f]+)').Groups[1].Value; if ($pc) { python -m pip install -q pefile 2>&1 | Out-Null; "    $(python .github\probe\where.py $pc 2>&1)" }; Get-WinEvent -FilterHashtable @{ LogName = 'Application'; ProviderName = 'Application Error' } -MaxEvents 3 -ErrorAction SilentlyContinue | ForEach-Object { "    $($_.Message -replace '\s+', ' ')" }
Get-Process hemo -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 1
function log_from { $script:from = @(Get-Content $log).Count }
function log_since { (@(Get-Content $log) | Select-Object -Skip $from | Where-Object { $_ -match 'test' } | Sort-Object -Unique) -join '; ' }
$edge = 'C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe'
foreach ($h in 'refused.test', 'silent.test', 'unknown.test', 'lost.test', 'here.test') {
  $u = "http://$($h):8765/a.html"
  foreach ($i in 1, 2) { log_from; $t = [Diagnostics.Stopwatch]::StartNew(); $said = (& .\hemo.exe --session ways open "$u`?$i" 2>&1 | Out-String).Trim() -replace '\s+', ' '; "$h, ours, time $i`: $([int]$t.Elapsed.TotalMilliseconds) ms, $($said.Substring(0, [Math]::Min(260, $said.Length))) | the proxy: $(log_since)" }
  log_from; $t = [Diagnostics.Stopwatch]::StartNew(); $q = Start-Process $edge "--headless=new --disable-gpu --user-data-dir=$env:TEMP\e$(Get-Random) --no-first-run --dump-dom $u" -RedirectStandardOutput out\edge.txt -RedirectStandardError out\edge-said.txt -PassThru; $null = $q.Handle; $in_time = $q.WaitForExit(60000); $ms = [int]$t.Elapsed.TotalMilliseconds
  Get-Process msedge -ErrorAction SilentlyContinue | Stop-Process -Force; $text = Get-Content out\edge.txt -Raw; $title = if ($text -match '<title>([^<]*)') { $matches[1] } else { 'no title' }; if ($text -match 'ERR_[A-Z_]+') { $title += " $($matches[0])" }; "$h, Edge: $ms ms$(if (-not $in_time) { ' (ended)' }), $title | the proxy: $(log_since)"
}
"a way that wasn't there comes back: $([Way]::Set(1, '', '', ''))"
& .\hemo.exe --session ways quit | Out-Null
$null = [Way]::Set(5, '', '', 'http://127.0.0.1:8770/a.pac'); $null = Start-Process .\hemo.exe 'http://silent.test:8765/a.html'; $t = [Diagnostics.Stopwatch]::StartNew()
while ($t.Elapsed.TotalSeconds -lt 40 -and [Hands]::Title() -notmatch 'straight') { Start-Sleep -Milliseconds 100 }; "the window, silent.test: $([Hands]::Title()) after $([int]$t.Elapsed.TotalMilliseconds) ms"
[Hands]::Do(@('key', 'ctrl+l', 'wait', '300', 'text', 'http://lost.test:8765/a.html', 'key', 'enter', 'wait', '4000')); "the window, lost.test: $([Hands]::Title())"; [Hands]::Shot("$PWD\out\lost.png")
Stop-Process $p, $proxy, $web -ErrorAction SilentlyContinue; Get-Process hemo -ErrorAction SilentlyContinue | Stop-Process -Force
exit 0
