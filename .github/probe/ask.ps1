# ISSUE 39, THE REPORTER'S OWN WAY: the window maximized on a fast screen, 12 notches of the wheel 150 ms apart, begun some 4 s after it opened, a second of rest, 34 notches 60 ms apart. How long does the picture stand still, in the first second and later? A page like a shop with a bar over its lower edge and without, and amazon.es itself.
$env:ONLY = '0.8.0,next,Edge 2560x1440@280 3 bar=500,wheel,bar=700+head=100'
# ONLY='0.7.4,next,Edge 2560x1440@280 3 bar=250+wheel,plain,https://www.amazon.es/': versions as published, the build in next/ and Edge; the screen; rounds; the pages. ON=windows-11-arm: on Windows 11 itself.
$names, $size, $rounds, $pages = $env:ONLY -split ' '; $names = $names -split ','; $pages = "$pages" -split ','; $part, $rate = $size -split '@'; $wide, $high = $part -split 'x' | ForEach-Object { [int]$_ }; $rates = "<g_refresh_rate>$rate</g_refresh_rate>"
$s = (Get-Content .github\probe\roll.ps1 -Raw).Replace('Set-Content C:\Virtual', '$xml = $xml.Replace("</global>", "$rates</global>"); Set-Content C:\Virtual'); Invoke-Expression $s.Substring(0, $s.IndexOf('foreach ($size in $sizes) {')); $ProgressPreference = 'SilentlyContinue'
$names, $size, $rounds, $pages = $env:ONLY -split ' '; $names = $names -split ','; $pages = "$pages" -split ','
$log = "$PWD\out\bar39.txt"; '' | Set-Content $log; $server = Start-Process python ".github\probe\serve.py `"$log`"" -PassThru -WindowStyle Hidden; Start-Sleep 2
foreach ($x in $names) { if ($x -match '^\d') { mkdir "p-$x" -Force | Out-Null; Invoke-WebRequest "https://github.com/G-man3207/Hemoglobin/releases/download/v$x/hemoglobin-windows-x86_64.zip" -OutFile "p-$x.zip" -UseBasicParsing; & "$env:SystemRoot\System32\tar.exe" -xf "p-$x.zip" -C "p-$x" } elseif ($x -ne 'Edge') { $zip = Get-ChildItem $x -Recurse -Filter hemoglobin-windows-x86_64.zip | Select-Object -First 1; mkdir "p-$x" -Force | Out-Null; & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName -C "p-$x" } }
pretended; "=== $size`: $(suit $wide $high $rate), now $([Roll]::Devices())"; Start-Sleep 3; $beat = [Roll]::Beat(); "a beat of the compositor: $([Math]::Round($beat, 2)) ms"
# The longest stands between two pictures that moved, in the first second after the first of them and after that; each in ms.
function stands($file) { $t = @(Get-Content $file | Where-Object { $_ -match '^[\d.]+ -?\d' } | ForEach-Object { [double](($_ -split ' ')[0]) }); if ($t.Count -lt 5) { return "moved only $($t.Count) times" }
  $a = @(); $b = @(); for ($i = 1; $i -lt $t.Count; $i++) { if ($t[$i - 1] -lt $t[0] + 1000) { $a += $t[$i] - $t[$i - 1] } else { $b += $t[$i] - $t[$i - 1] } }; "first second {0:0} ms ({1} pictures), later {2:0} ms" -f ($a | Measure-Object -Maximum).Maximum, $a.Count, $(if ($b) { ($b | Measure-Object -Maximum).Maximum } else { 0 }) }
foreach ($page in $pages) { $url = if ($page -match '^https?:') { $page } elseif ($page -eq 'plain') { 'http://127.0.0.1:8765/bar39.html' } else { "http://127.0.0.1:8765/bar39.html?$($page -replace '\+', '&')" }; "--- $page"
  foreach ($k in 1..$rounds) { $order = if ($k % 2) { $names } else { $names[($names.Count - 1)..0] }
    foreach ($x in $order) { $tag = "$x-$($page -replace '\W+', '-')-$k"
      if ($x -eq 'Edge') { Start-Process 'C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe' "--user-data-dir=$env:TEMP\b39-$(Get-Random)", '--no-first-run', '--no-default-browser-check', '--start-maximized', $url; $kind = 'Chrome_WidgetWin_1' }
      else { $was = $env:LOCALAPPDATA; $env:LOCALAPPDATA = "$env:TEMP\b39-$(Get-Random)"; mkdir $env:LOCALAPPDATA | Out-Null; Start-Process ".\p-$x\hemo.exe" $url; $env:LOCALAPPDATA = $was; $kind = 'Hemoglobin' }
      $w = [IntPtr]::Zero; foreach ($i in 1..100) { $w = [Roll]::Find($kind); if ($w -ne [IntPtr]::Zero) { break }; Start-Sleep -Milliseconds 100 }; $since = [Diagnostics.Stopwatch]::StartNew()
      $null = [Roll]::ShowWindow($w, 3); $null = [Roll]::SetForegroundWindow($w); Start-Sleep -Milliseconds 700; $null = [Roll]::At($w, 0.36); [Roll]::Whose = [IntPtr]::Zero <# ours off the screen as well: since 0.8.1 a chain shows it, and GDI has it a tenth of a second later #>
      while ($since.ElapsedMilliseconds -lt 4000) { Start-Sleep -Milliseconds 5 }
      $one = [Roll]::Go(12, -120, 150, $false, $beat, "$PWD\out\$tag-slow.txt"); Start-Sleep 1; $two = [Roll]::Go(34, -120, 60, $false, $beat, "$PWD\out\$tag-fast.txt")
      "  $($x.PadRight(6)) 12 slow notches: $(stands "$PWD\out\$tag-slow.txt"); 34 quick ones: $(stands "$PWD\out\$tag-fast.txt")"
      if ($k -eq 1) { [Hands]::Shot("$PWD\out\$tag.png") }; Get-Process hemo, msedge -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 2 } } }
Stop-Process $server -Force; exit 0
