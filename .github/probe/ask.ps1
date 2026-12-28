# What Windows Defender's live scanning makes of 300 answers of 8 KB that are written to the disk, by the way they are written: how long that takes, and how much processor time Defender needs.
mkdir out -Force | Out-Null
Add-Type @"
using System; using System.Diagnostics; using System.IO; using System.Linq; using System.Security.Cryptography; using System.Text; using System.Threading; using System.Runtime.InteropServices;
public static class W {
  [DllImport("kernel32", CharSet = CharSet.Unicode, SetLastError = true)] static extern bool MoveFileExW(string a, string b, int how);
  static byte[] Body(int i, bool mixed) {
    string kind = new[] { "text/css", "text/javascript", "image/svg+xml" }[i % 3], url = "https://site.example/assets/" + i, seed = "function f" + i + "(a,b){return a.map(x=>x*" + i + "+b).filter(Boolean)} ";
    var s = new StringBuilder("0 https://site.example\n" + url + "\nHTTP/1.1 200 OK\ncontent-type: " + kind + "\ncache-control: max-age=86400\n\n"); while (s.Length < 8192) s.Append(seed);
    var b = Encoding.UTF8.GetBytes(s.ToString()); if (mixed) { var r = new Random(i); var k = new byte[b.Length]; r.NextBytes(k); for (int j = 0; j < b.Length; j++) b[j] ^= k[j]; } return b;
  }
  static string Name(int i) { using (var h = SHA256.Create()) return BitConverter.ToString(h.ComputeHash(Encoding.UTF8.GetBytes("x" + i + Guid.NewGuid()))).Replace("-", "").ToLower().Substring(0, 48); }
  public static double Go(string how, string folder, int n, int threads) {
    Directory.CreateDirectory(folder); var bodies = Enumerable.Range(0, n).Select(i => Body(i, how.Contains("mixed"))).ToArray(); var names = Enumerable.Range(0, n).Select(i => Path.Combine(folder, Name(i))).ToArray();
    FileStream one = how.Contains("one file") ? new FileStream(Path.Combine(folder, "pack"), FileMode.Create, FileAccess.Write, FileShare.Read, 1) : null; int next = -1; var w = Stopwatch.StartNew();
    var all = Enumerable.Range(0, threads).Select(t => new Thread(() => { int i; while ((i = Interlocked.Increment(ref next)) < n) {
      if (one != null) { lock (one) { one.Write(bodies[i], 0, bodies[i].Length); one.Flush(false); } continue; }
      string at = how.Contains("rename") ? names[i] + ".tmp" : names[i];
      var o = how.Contains("temporary") ? FileOptions.None : FileOptions.None;
      using (var f = new FileStream(at, FileMode.Create, FileAccess.Write, FileShare.Read, 1, o)) { if (how.Contains("temporary")) File.SetAttributes(at, FileAttributes.Temporary); f.Write(bodies[i], 0, bodies[i].Length); if (how.Contains("flush")) f.Flush(true); }
      if (how.Contains("rename")) MoveFileExW(at, names[i], how.Contains("flush") ? 9 : 1);
    } })).ToArray(); foreach (var t in all) t.Start(); foreach (var t in all) t.Join(); double ms = w.Elapsed.TotalMilliseconds; if (one != null) one.Dispose(); return ms;
  }
  public static double Read(string folder, bool pack, int n) { var w = Stopwatch.StartNew(); if (pack) { using (var f = File.OpenRead(Path.Combine(folder, "pack"))) { var b = new byte[8300]; for (int i = 0; i < n; i++) { f.Seek((long)((i * 7919L) % n) * 8192, SeekOrigin.Begin); f.Read(b, 0, 8192); } } } else foreach (var f in Directory.GetFiles(folder)) File.ReadAllBytes(f); return w.Elapsed.TotalMilliseconds; }
}
"@
function scanned { $d = Get-Process MsMpEng -ErrorAction SilentlyContinue; if ($d) { $d.TotalProcessorTime.TotalMilliseconds } else { 0 } }
function median($all) { $s = @($all | Sort-Object); $s[[int][math]::Floor($s.Count / 2)] }
$k = 0
function all_ways($name) {
  "=== $name"
  foreach ($threads in 6, 1) { foreach ($how in 'rename, flush', 'rename', 'its own name', 'its own name, mixed', 'its own name, temporary', 'one file', 'one file, mixed') {
    $w = @(); $d = @(); $r = @(); foreach ($i in 1..3) { $script:k++; $folder = "$env:LOCALAPPDATA\writes\$k"; $a = scanned; $w += [W]::Go($how, $folder, 300, $threads); Start-Sleep -Milliseconds 1500; $d += (scanned) - $a; $r += [W]::Read($folder, ($how -like 'one file*'), 300) }
    "  {0} threads, {1,-25} {2,6:0} ms for all 300, Defender {3,6:0} ms, reading them {4,5:0} ms" -f $threads, $how, (median $w), (median $d), (median $r)
  } }
}
all_ways 'without live scanning'
Remove-MpPreference -ExclusionPath (Get-MpPreference).ExclusionPath -ErrorAction SilentlyContinue
try { Set-MpPreference -DisableRealtimeMonitoring $false -DisableIOAVProtection $false -DisableBehaviorMonitoring $false -DisableScriptScanning $false -ErrorAction Stop } catch { "it says: $_" }
foreach ($i in 1..30) { if ((Get-MpComputerStatus).RealTimeProtectionEnabled) { break }; Start-Sleep 2 }; Start-Sleep 5; "live: $((Get-MpComputerStatus).RealTimeProtectionEnabled)"
$null = [W]::Go('rename', "$env:LOCALAPPDATA\writes\warm", 100, 2); Start-Sleep 3
all_ways 'with it'
exit 0
