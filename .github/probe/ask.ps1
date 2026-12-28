# One file with many answers in it, as the cache could have: what Windows Defender's live scanning takes when it is closed, and how long the next one waits who opens it at once or 10 s later. By size, and by what it begins with.
mkdir out -Force | Out-Null
Add-Type @"
using System; using System.Diagnostics; using System.IO; using System.Text;
public static class P {
  static byte[] Answer(int i, bool binary) {
    string kind = new[] { "text/css", "text/javascript", "image/svg+xml" }[i % 3], seed = "function f" + i + "(a,b){return a.map(x=>x*" + i + "+b).filter(Boolean)} ";
    var s = new StringBuilder(); while (s.Length < 8192) s.Append(seed); var m = new MemoryStream(); var w = new BinaryWriter(m);
    var head = "0 https://site.example\nhttps://site.example/assets/" + i + "\nHTTP/1.1 200 OK\ncontent-type: " + kind + "\ncache-control: max-age=86400\n\n";
    if (binary) { w.Write((ulong)head.Length); w.Write((ulong)i * 7919); } w.Write(Encoding.UTF8.GetBytes(head)); if (binary) w.Write((ulong)s.Length); w.Write(Encoding.UTF8.GetBytes(s.ToString())); return m.ToArray();
  }
  public static string Make(string path, int bytes, string how) {
    var w = Stopwatch.StartNew(); var f = new FileStream(path, FileMode.Create, FileAccess.ReadWrite, FileShare.ReadWrite | FileShare.Delete, 1);
    if (how.Contains("head")) { var h = new byte[4096]; new Random(1).NextBytes(h); h[0] = 0; f.Write(h, 0, 4096); }
    for (int i = 0; f.Position < bytes; i++) { var b = Answer(i, how.Contains("binary")); f.Write(b, 0, b.Length); } double wrote = w.Elapsed.TotalMilliseconds; w.Restart(); f.Dispose(); return string.Format("written in {0:0} ms, closed in {1:0}", wrote, w.Elapsed.TotalMilliseconds);
  }
  public static string Open(string path) { var w = Stopwatch.StartNew(); using (var f = new FileStream(path, FileMode.Open, FileAccess.ReadWrite, FileShare.ReadWrite | FileShare.Delete, 1)) { double a = w.Elapsed.TotalMilliseconds; var b = new byte[8192]; f.Read(b, 0, 8192); return string.Format("{0:0} ms", w.Elapsed.TotalMilliseconds); } }
  public static string Touch(string path) { var w = Stopwatch.StartNew(); using (var f = new FileStream(path, FileMode.Open, FileAccess.ReadWrite, FileShare.ReadWrite | FileShare.Delete, 1)) { f.Seek(0, SeekOrigin.End); var b = Answer(999, true); f.Write(b, 0, b.Length); } return string.Format("{0:0} ms", w.Elapsed.TotalMilliseconds); }
}
"@
function scanned { (Get-Process MsMpEng -ErrorAction SilentlyContinue).TotalProcessorTime.TotalMilliseconds }
Remove-MpPreference -ExclusionPath (Get-MpPreference).ExclusionPath -ErrorAction SilentlyContinue
try { Set-MpPreference -DisableRealtimeMonitoring $false -DisableIOAVProtection $false -DisableBehaviorMonitoring $false -DisableScriptScanning $false -ErrorAction Stop } catch { "it says: $_" }
foreach ($i in 1..30) { if ((Get-MpComputerStatus).RealTimeProtectionEnabled) { break }; Start-Sleep 2 }; Start-Sleep 5; "live: $((Get-MpComputerStatus).RealTimeProtectionEnabled)"
$dir = "$env:LOCALAPPDATA\packs"; mkdir $dir -Force | Out-Null; $null = [P]::Make("$dir\warm.box", 100000, 'text'); Start-Sleep 3
foreach ($mb in 1, 4, 16) { foreach ($how in 'text', 'binary', 'binary, head') { foreach ($k in 1..2) {
  $f = "$dir\$mb-$($how -replace '\W', '')-$k.box"; $a = scanned; $made = [P]::Make($f, $mb * 1MB, $how); $at_once = [P]::Open($f); $again = [P]::Open($f); Start-Sleep 6; $d = (scanned) - $a; $later = [P]::Open($f)
  $a = scanned; $touch = [P]::Touch($f); $after = [P]::Open($f); Start-Sleep 5; "{0,2} MB, {1,-12} {2}; opened at once {3}, again {4}, 6 s later {5}; Defender {6:0} ms; one more added {7}, opened after that {8}, Defender {9:0} ms" -f $mb, $how, $made, $at_once, $again, $later, $d, $touch, $after, ((scanned) - $a)
} } }
exit 0
