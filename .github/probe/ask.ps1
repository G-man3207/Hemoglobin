# Memory runs short on the whole computer: another program has Windows promise it nearly everything. Do tabs that nobody looked at for a while go to sleep, does the browser stay, and is a tab there again, at its line, for whoever comes back? The try needs a build whose STAYS_FRESH (room.blood) is 20 s instead of ten minutes.
mkdir out -Force | Out-Null
Add-Type -AssemblyName System.Drawing, System.Windows.Forms
Add-Type -Path .github\probe\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms
Add-Type @"
using System; using System.Collections.Generic; using System.Runtime.InteropServices;
public static class R {
  [DllImport("kernel32")] static extern int GlobalMemoryStatusEx(ulong[] about); [DllImport("kernel32", SetLastError = true)] static extern IntPtr VirtualAlloc(IntPtr at, UIntPtr size, uint how, uint may); [DllImport("kernel32")] static extern bool VirtualFree(IntPtr at, UIntPtr size, uint how); [DllImport("kernel32")] static extern IntPtr CreateMemoryResourceNotification(int kind); [DllImport("kernel32")] static extern bool QueryMemoryResourceNotification(IntPtr h, out bool on);
  static List<IntPtr> held = new List<IntPtr>(); static IntPtr low = CreateMemoryResourceNotification(0);
  static ulong[] Now() { var a = new ulong[8]; a[0] = 64; GlobalMemoryStatusEx(a); return a; }
  /// What Windows has, in MB: the memory, what is free of it, what it can promise at most, and what is left of that; and whether it calls memory short itself.
  public static string Say() { var a = Now(); bool on; QueryMemoryResourceNotification(low, out on); return "memory " + (a[1] >> 20) + ", free " + (a[2] >> 20) + ", to promise " + (a[3] >> 20) + ", left " + (a[4] >> 20) + " MB" + (on ? ", WINDOWS CALLS IT SHORT" : ""); }
  /// Takes promises, and uses nothing, until only so many MB are left.
  public static int Take(ulong mb) { int n = 0; while ((Now()[4] >> 20) > mb + 64 && n < 2000) { var p = VirtualAlloc(IntPtr.Zero, (UIntPtr)(64ul << 20), 0x3000, 4); if (p == IntPtr.Zero) break; held.Add(p); n++; } return n * 64; }
  public static void Give() { foreach (var p in held) VirtualFree(p, UIntPtr.Zero, 0x8000); held.Clear(); }
}
"@
[Hands]::Sharp(); function hands { [Hands]::Do(@($args | ForEach-Object { $_ })) }
$server = Start-Process python '-m http.server 8765 --bind 127.0.0.1 --directory .github\probe' -PassThru -WindowStyle Hidden; Start-Sleep 2; Get-Process WWAHost, CloudExperienceHost*, UserOOBEBroker -ErrorAction SilentlyContinue | Stop-Process -Force
$zip = Get-ChildItem next -Recurse -Filter hemoglobin-windows-x86_64.zip | Select-Object -First 1; & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName hemo.exe; "ours: $(.\hemo.exe --version); $((Get-CimInstance Win32_OperatingSystem).Caption); $([R]::Say())"
function ours { $all = @(Get-Process hemo -ErrorAction SilentlyContinue); "$($all.Count) processes, $([int](($all | Measure-Object PrivateMemorySize64 -Sum).Sum / 1MB)) MB" }
$env:LOCALAPPDATA = "$PWD\p"; mkdir p -Force | Out-Null; Start-Process .\hemo.exe 'http://127.0.0.1:8765/heavy.html?1'; Start-Sleep 6; [Hands]::Restore(); Start-Sleep 1; hands click 400 400 wait 300 key pagedown wait 600 key pagedown wait 600; [Hands]::Shot("$PWD\out\1.png")
foreach ($n in 2..6) { hands key ctrl+t wait 1200 type "127.0.0.1:8765/heavy.html?$n" key enter wait 2500 }; "six tabs: $(ours); $([Hands]::Title())"
Start-Sleep 40; "forty seconds later, memory enough: $(ours)"
"another program takes $([R]::Take(700)) MB; now $([R]::Say())"; foreach ($i in 1..12) { Start-Sleep 5; if ($i % 2) { $null = [R]::Take(700) }; "  after $($i * 5) s: $(ours); $([R]::Say())" }; [Hands]::Shot("$PWD\out\2.png")
hands key ctrl+1 wait 4000; "the first tab again: $([Hands]::Title()), $(ours)"; [Hands]::Shot("$PWD\out\3.png")
[R]::Give(); "given back: $([R]::Say())"; Start-Sleep 15; "15 s later: $(ours)"; hands key ctrl+3 wait 4000; "the third: $([Hands]::Title()), $(ours)"; [Hands]::Shot("$PWD\out\4.png")
Get-Process hemo -ErrorAction SilentlyContinue | Stop-Process -Force; Stop-Process $server -Force; exit 0
