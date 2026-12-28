# Which number (keyCode) a page hears for each place of the keyboard, with keyboards of several countries: ours (next/) beside Chrome. Says only where they differ, and some that fresh named.
mkdir out -Force | Out-Null
Add-Type -AssemblyName System.Drawing, System.Windows.Forms
Add-Type -Path .github\probe\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms
Add-Type @"
using System; using System.Runtime.InteropServices; using System.Text;
public static class W {
  delegate bool Each(IntPtr w, IntPtr m); [DllImport("user32")] static extern bool EnumWindows(Each f, IntPtr m); [DllImport("user32")] static extern bool IsWindowVisible(IntPtr w); [DllImport("user32", CharSet = CharSet.Unicode)] static extern int GetClassNameW(IntPtr w, StringBuilder t, int n); [DllImport("user32", CharSet = CharSet.Unicode)] static extern int GetWindowTextW(IntPtr w, StringBuilder t, int n);
  [DllImport("user32")] public static extern bool SetForegroundWindow(IntPtr w); [DllImport("user32", CharSet = CharSet.Unicode)] static extern IntPtr LoadKeyboardLayoutW(string id, uint how); [DllImport("user32")] static extern bool PostMessageW(IntPtr w, uint m, IntPtr a, IntPtr b);
  [StructLayout(LayoutKind.Sequential)] struct Input { public int kind; public int pad; public ushort key, scan; public uint flags, time; public IntPtr more; public long rest; } [DllImport("user32")] static extern uint SendInput(uint n, Input[] all, int size);
  public static IntPtr Find(string kind) { IntPtr found = IntPtr.Zero; EnumWindows((w, m) => { var t = new StringBuilder(100); GetClassNameW(w, t, 100); if (IsWindowVisible(w) && t.ToString() == kind) { var n = new StringBuilder(300); GetWindowTextW(w, n, 300); if (n.Length > 0) { found = w; return false; } } return true; }, IntPtr.Zero); return found; }
  public static void Layout(IntPtr w, string id) { var l = LoadKeyboardLayoutW(id, 1); PostMessageW(w, 0x50, IntPtr.Zero, l); System.Threading.Thread.Sleep(600); }
  static void One(ushort scan, bool up) { SendInput(1, new[] { new Input { kind = 1, scan = scan, flags = 8u | (up ? 2u : 0) } }, Marshal.SizeOf(typeof(Input))); System.Threading.Thread.Sleep(12); }
  public static void Press(ushort scan, bool shift) { if (shift) One(0x2A, false); One(scan, false); One(scan, true); if (shift) One(0x2A, true); }
}
"@
$log = "$PWD\out\said.txt"; '' | Set-Content $log -Encoding utf8
$server = Start-Process python ".github\probe\serve.py `"$log`"" -PassThru -WindowStyle Hidden; Start-Sleep 2
$zip = Get-ChildItem next -Recurse -Filter hemoglobin-windows-x86_64.zip -ErrorAction SilentlyContinue | Select-Object -First 1; if ($zip) { & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName hemo.exe; "ours: $(.\hemo.exe --version)" }
$places = @(0x29) + (0x02..0x0D) + (0x10..0x1B) + (0x1E..0x28) + @(0x2B, 0x56) + (0x2C..0x35)
$kinds = [ordered]@{ '00000409' = 'US'; '00000407' = 'German'; '0000041d' = 'Swedish'; '0000040c' = 'French'; '00010409' = 'Dvorak'; '00000419' = 'Russian'; '00000809' = 'British' }
$all = @{}
foreach ($who in 'ours', 'chrome') {
  if ($who -eq 'ours') { if (-not $zip) { continue }; Start-Process .\hemo.exe 'http://127.0.0.1:8765/codes.html#start'; $class = 'Hemoglobin' } else { Start-Process 'C:\Program Files\Google\Chrome\Application\chrome.exe' "--user-data-dir=$env:TEMP\codes --no-first-run --no-default-browser-check http://127.0.0.1:8765/codes.html#start"; $class = 'Chrome_WidgetWin_1' }
  Start-Sleep 7; $w = [W]::Find($class); [void][W]::SetForegroundWindow($w); Start-Sleep 1
  foreach ($id in $kinds.Keys) {
    [W]::Layout($w, $id); $from = @(Get-Content $log -Encoding utf8).Count
    foreach ($shift in $false, $true) { foreach ($p in $places) { [W]::Press($p, $shift) } }; Start-Sleep -Milliseconds 700
    $lines = @(Get-Content $log -Encoding utf8 | Select-Object -Skip $from | Where-Object { $_ -match '^[-SG] ' }); foreach ($l in $lines) { $x = $l -split ' '; $all["$who $id $($x[0]) $($x[1])"] = "$($x[2]) $($x[3])" }; "$who, $($kinds[$id]): $($lines.Count) keys"
  }
  [W]::Layout($w, '00000409'); Get-Process hemo, chrome -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 2
}
foreach ($id in $kinds.Keys) {
  $bad = @(); $same = 0; foreach ($k in @($all.Keys | Where-Object { $_ -like "chrome $id *" } | Sort-Object)) { $place = $k.Substring(16); $o = $all["ours $id $place"]; if ($o -ceq $all[$k]) { $same++ } else { $bad += "$place ours '$o' chrome '$($all[$k])'" } }
  "=== $($kinds[$id]): $same the same, $($bad.Count) not: $($bad -join '; ')"
  "    $((@('KeyZ', 'KeyY', 'BracketRight', 'Slash', 'BracketLeft', 'Quote', 'Semicolon', 'Minus', 'Equal', 'KeyQ', 'KeyA') | ForEach-Object { "$_ '$($all["ours $id - $_"])'" }) -join ', ')"
}
Stop-Process $server -Force
exit 0
