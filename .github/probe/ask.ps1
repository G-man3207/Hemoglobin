# Printing 24 sheets: how long until Windows has all of them and until the file of its PDF printer is whole, and which process computes for how long meanwhile. next/, old/ if it is there, and Edge.
mkdir out -Force | Out-Null; Add-Type -AssemblyName System.Drawing, System.Windows.Forms; Add-Type -Path .github\probe\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms; [Hands]::Sharp()
function hands { [Hands]::Do(@($args | ForEach-Object { $_ })) }
$server = Start-Process python ".github\probe\serve.py `"$PWD\out\said.txt`"" -PassThru -WindowStyle Hidden; $printed = 'C:\Users\Public\printed.pdf'; Add-PrinterPort $printed; Add-Printer 'Into a file' -DriverName 'Microsoft Print To PDF' -PortName $printed; (New-Object -ComObject WScript.Network).SetDefaultPrinter('Into a file'); Start-Sleep 2
"$((Get-CimInstance Win32_Processor | Select-Object -First 1).Name) x $env:NUMBER_OF_PROCESSORS"
# Seconds of the processor that each process has had so far, by what it is.
function spent { $lines = @{}; Get-CimInstance Win32_Process -Filter "Name like 'hemo%' or Name = 'msedge.exe'" | ForEach-Object { $lines[[int]$_.ProcessId] = $_.CommandLine }; $o = @{}
  foreach ($p in Get-Process hemo, msedge, spoolsv, printfilterpipelinesvc, splwow64, PrintIsolationHost, MsMpEng, dwm -ErrorAction SilentlyContinue) { $t = try { $p.TotalProcessorTime.TotalSeconds } catch { 0 }; $w = $lines[$p.Id]
    $o["$($p.Name) $($p.Id)$(if ($w -and $p.Name -eq 'hemo') { ' ' + (($w -replace '^"[^"]*"|^\S+' -replace '\s+', ' ').Trim() -replace '^(.{40}).*', '$1') } elseif ($w) { ' ' + [regex]::Match($w, '--type=\S+( --utility-sub-type=\S+)?').Value })"] = $t }; $o }
foreach ($x in 'old', 'next', 'edge') { if ($x -ne 'edge') { $zip = Get-ChildItem $x -Recurse -Filter hemoglobin-windows-x86_64.zip -ErrorAction SilentlyContinue | Select-Object -First 1; if (-not $zip) { continue }; mkdir "p-$x" -Force | Out-Null; & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName -C "p-$x"; "=== ${x}: $(& "p-$x\hemo.exe" --version)" } else { '=== Edge' }
  foreach ($turn in 1, 2) { Remove-Item $printed -ErrorAction SilentlyContinue
    if ($x -eq 'edge') { Start-Process msedge "--user-data-dir=$env:TEMP\edge-$turn --no-first-run --start-maximized http://127.0.0.1:8765/long.html" } else { Start-Process "p-$x\hemo.exe" 'http://127.0.0.1:8765/long.html' }; Start-Sleep 8; hands key ctrl+p wait 5000; [Hands]::Shot("$PWD\out\$x-$turn-1.png")
    $before = spent; $c = [Diagnostics.Stopwatch]::StartNew(); hands key enter; $grew = New-Object Collections.Generic.List[string]; $last = -1; $gone = 0; $whole = 0
    while ($c.Elapsed.TotalSeconds -lt 60) { $s = (Get-ChildItem "$env:SystemRoot\System32\spool\PRINTERS" -Filter *.SPL -ErrorAction SilentlyContinue | Measure-Object Length -Sum).Sum; if (-not $s) { $s = 0 }
      if ($s -ne $last) { $grew.Add("$([Math]::Round($c.Elapsed.TotalSeconds, 2)):$([Math]::Round($s / 1MB, 1))"); $last = $s }
      try { $f = [IO.File]::Open($printed, 'Open', 'Read', 'None'); $n = $f.Length; $f.Close(); if ($n) { $whole = $c.Elapsed.TotalSeconds; break } } catch {}; Start-Sleep -Milliseconds 60 }
    $after = spent; $b = if ($whole) { [Text.Encoding]::GetEncoding(28591).GetString([IO.File]::ReadAllBytes($printed)) } else { '' }
    "  ${turn}: whole after $([Math]::Round($whole, 2)) s, $($b.Length) bytes, $([regex]::Matches($b, '/Type\s*/Page[^s]').Count) sheets"
    '    computed for: ' + (($after.Keys | ForEach-Object { [pscustomobject]@{ n = $_; t = $after[$_] - $(if ($before.ContainsKey($_)) { $before[$_] } else { 0 }) } } | Where-Object { $_.t -ge 0.05 } | Sort-Object t -Descending | ForEach-Object { "$($_.n) $([Math]::Round($_.t, 2)) s" }) -join '; ')
    "    megabytes waiting for the printer, by the time: $($grew -join ' ')"
    [Hands]::Shot("$PWD\out\$x-$turn-2.png"); Get-Process hemo, Hemoglobin, msedge -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 2 } }
Stop-Process $server -Force -ErrorAction SilentlyContinue; exit 0
