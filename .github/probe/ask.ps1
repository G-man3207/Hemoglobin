# HOW MUCH OF A LONG SCROLL DOES THE PICTURE STAND STILL on real websites? The window maximized, 150 notches of the wheel 60 ms apart from 5 s after it opened: all waits above 50 ms between two pictures that moved, as a part of the time from the first move to the last. ONLY='0.7.4,next,Edge 1920x1080@60 2 https://www.msn.com/,https://www.shopify.com/': as probe-bar39, from which the head of this comes (bar39.ps1).
$env:ONLY = '0.7.4,next,Edge 1920x1080@60 3 https://www.msn.com/en-us,https://www.shopify.com/,https://www.youtube.com/@BlenderOfficial/videos,https://www.theguardian.com/international'
$h = Get-Content .github\probe\bar39.ps1 -Raw; Invoke-Expression $h.Substring(0, $h.IndexOf('# The longest stands'))
function stood($file) { $t = @(Get-Content $file | Where-Object { $_ -match '^[\d.]+ ' } | ForEach-Object { [double](($_ -split ' ')[0]) }); if ($t.Count -lt 30) { return "moved only $($t.Count) times" }; $way = 0; Get-Content $file | Where-Object { $_ -match '^[\d.]+ (-?\d+)$' } | ForEach-Object { $way += [int]$Matches[1] }
  $g = @(); for ($i = 1; $i -lt $t.Count; $i++) { $d = $t[$i] - $t[$i - 1]; if ($d -gt 50) { $g += $d } }; $all = $t[-1] - $t[0]; $sum = ($g | Measure-Object -Sum).Sum; $most = ($g | Measure-Object -Maximum).Maximum
  "stood {0,5:0.0} % of {1:0.0} s ({2} times above 50 ms, the longest {3:0}), {4} pictures, {5} px" -f (100 * $sum / $all), ($all / 1000), $g.Count, $(if ($most) { $most } else { 0 }), $t.Count, $way }
foreach ($page in $pages) { "--- $page"
  foreach ($k in 1..$rounds) { $order = if ($k % 2) { $names } else { $names[($names.Count - 1)..0] }
    foreach ($x in $order) { $tag = "$x-$($page -replace '^https?://(www\.)?' -replace '\W+', '-')-$k"
      if ($x -eq 'Edge') { Start-Process 'C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe' "--user-data-dir=$env:TEMP\lo-$(Get-Random)", '--no-first-run', '--no-default-browser-check', '--start-maximized', $page; $kind = 'Chrome_WidgetWin_1' }
      else { $was = $env:LOCALAPPDATA; $env:LOCALAPPDATA = "$env:TEMP\lo-$(Get-Random)"; mkdir $env:LOCALAPPDATA | Out-Null; Start-Process ".\p-$x\hemo.exe" $page; $env:LOCALAPPDATA = $was; $kind = 'Hemoglobin' }
      $w = [IntPtr]::Zero; foreach ($i in 1..100) { $w = [Roll]::Find($kind); if ($w -ne [IntPtr]::Zero) { break }; Start-Sleep -Milliseconds 100 }; $since = [Diagnostics.Stopwatch]::StartNew()
      $null = [Roll]::ShowWindow($w, 3); $null = [Roll]::SetForegroundWindow($w); Start-Sleep -Milliseconds 700; $null = [Roll]::At($w, 0.36); [Roll]::Whose = if ($x -eq 'Edge') { [IntPtr]::Zero } else { $w }
      while ($since.ElapsedMilliseconds -lt 5000) { Start-Sleep -Milliseconds 5 }; [Hands]::Shot("$PWD\out\$tag-before.png")
      $null = [Roll]::Go(150, -120, 60, $false, $beat, "$PWD\out\$tag.txt"); "  $($x.PadRight(6)) $(stood "$PWD\out\$tag.txt")"; [Hands]::Shot("$PWD\out\$tag-after.png")
      Get-Process hemo, msedge -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 2 } } }
Stop-Process $server -Force; exit 0
