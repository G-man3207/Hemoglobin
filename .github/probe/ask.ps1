# Issue 40: does each letter stand there when the text of a page in Microsoft YaHei changes, which sends its letters one by one, and several threads paint it? The old build (old/) and the new one (next/): of each box of a letter, whether the photograph has ink in it.
mkdir out, one, two -Force | Out-Null
Add-Type -AssemblyName System.Drawing, System.Windows.Forms
Add-Type -Path .github\probe\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms
Add-Type -ReferencedAssemblies System.Drawing @"
using System; using System.Drawing; using System.Runtime.InteropServices; using System.Drawing.Imaging;
public static class Y { [DllImport("user32", CharSet = CharSet.Unicode)] static extern IntPtr FindWindowW(string k, string t); [DllImport("user32")] static extern bool ShowWindow(IntPtr w, int how); public static void Hide() { foreach (var k in new[] { "CASCADIA_HOSTING_WINDOW_CLASS", "ConsoleWindowClass" }) { var t = FindWindowW(k, null); if (t != IntPtr.Zero) ShowWindow(t, 6); } }
  /// For each of these boxes the number of dark pixels in it.
  public static int[] Ink(string file, int[] at, int w, int h) { using (var b = new Bitmap(file)) { var d = b.LockBits(new Rectangle(0, 0, b.Width, b.Height), ImageLockMode.ReadOnly, PixelFormat.Format32bppArgb); var p = new int[b.Width * b.Height]; Marshal.Copy(d.Scan0, p, 0, p.Length); b.UnlockBits(d); var o = new int[at.Length / 2];
      for (int i = 0; i < o.Length; i++) for (int y = at[2 * i + 1]; y < at[2 * i + 1] + h && y < b.Height; y++) for (int x = at[2 * i]; x < at[2 * i] + w && x < b.Width; x++) if (y >= 0 && x >= 0 && (p[y * b.Width + x] >> 8 & 255) < 140) o[i]++; return o; } } }
"@
[Hands]::Sharp(); function hands { [Hands]::Do(@($args | ForEach-Object { $_ })) }
$log = "$PWD\out\said.txt"; '' | Set-Content $log -Encoding utf8; $server = Start-Process python ".github\probe\serve.py `"$log`"" -PassThru -WindowStyle Hidden; Start-Sleep 2; [Y]::Hide()
"Microsoft YaHei is there: $(Test-Path C:\Windows\Fonts\msyh.ttc), bold: $(Test-Path C:\Windows\Fonts\msyhbd.ttc)"
foreach ($x in @('old', 'one'), @('next', 'two')) { $zip = Get-ChildItem $x[0] -Recurse -Filter hemoglobin-windows-x86_64.zip -ErrorAction SilentlyContinue | Select-Object -First 1; if ($zip) { & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName -C $x[1] hemo.exe; "$($x[1]) ($($x[0])/): $(& ".\$($x[1])\hemo.exe" --version)" } }
foreach ($x in 'one', 'two', 'one', 'two') { if (-not (Test-Path ".\$x\hemo.exe")) { continue }
  $was = $env:LOCALAPPDATA; $env:LOCALAPPDATA = "$env:TEMP\yahei-$(Get-Random)"; mkdir $env:LOCALAPPDATA | Out-Null; '' | Set-Content $log -Encoding utf8; Start-Process ".\$x\hemo.exe" 'http://127.0.0.1:8765/yahei.html'; $env:LOCALAPPDATA = $was; Start-Sleep 5; [Y]::Hide(); [Hands]::Restore(); Start-Sleep 1
  $all = 0; $lost = 0; $o = @()
  foreach ($k in 0..14) { if ($k) { hands key f8 wait 1500 }; $l = @(Get-Content $log -Encoding utf8 | Where-Object { $_ -match "^\{`"k`":$k," }) | Select-Object -Last 1; if (-not $l) { $o += "$k`: no word"; continue }
    $f = "$PWD\out\$x-$k.png"; [Hands]::Shot($f); $r = [Hands]::Place(); $b = (ConvertFrom-Json $l).boxes; $at = New-Object System.Collections.Generic.List[int]; foreach ($q in $b) { $at.Add($r.X + $q[0] + 2); $at.Add($r.Y + 81 + $q[1] + 6) }
    $ink = [Y]::Ink($f, $at.ToArray(), 26, 28); $n = 0; $which = ''; for ($i = 0; $i -lt $ink.Length; $i++) { if ($ink[$i] -lt 3) { $n++; if ($which.Length -lt 30) { $which += $b[$i][2] } } }; $all += $ink.Length; $lost += $n; if ($n) { $o += "set $k`: $n of $($ink.Length) without ink ($which)" } }
  "$x`: $lost of $all letters aren't there$(if ($o) { ': ' + ($o -join '; ') })"; Get-Process hemo -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 1 }
Stop-Process $server -Force; exit 0
