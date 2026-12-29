# Files of a profile that are damaged, or cut short, on Windows: does the browser start, does it say so, is the old file put aside as NAME.kept, byte for byte, and only once, and is everything new saved again? Bookmarks, which nobody touched, have to be there throughout.
mkdir out -Force | Out-Null
Add-Type -AssemblyName System.Drawing, System.Windows.Forms, UIAutomationClient, UIAutomationTypes
Add-Type -Path .github\probe\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms
[Hands]::Sharp(); $site = "$PWD\.github\probe\site"; mkdir $site -Force | Out-Null; Get-Process WWAHost, CloudExperienceHost*, UserOOBEBroker -ErrorAction SilentlyContinue | Stop-Process -Force
foreach ($x in 'one', 'two', 'three') { "<title>The page $x</title><h1>$x</h1><a href=file.bin download style='position:fixed;left:0;top:50%;width:100%;height:40%;background:#cde'>a file</a>" | Set-Content "$site\$x.html" }; $b = New-Object byte[] 3000000; (New-Object Random 5).NextBytes($b); [IO.File]::WriteAllBytes("$site\file.bin", $b)
$server = Start-Process python "-m http.server 8765 --bind 127.0.0.1 --directory `"$site`"" -PassThru -WindowStyle Hidden; Start-Sleep 2
$zip = Get-ChildItem next -Recurse -Filter hemoglobin-windows-x86_64.zip | Select-Object -First 1; & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName hemo.exe; "ours: $(.\hemo.exe --version); $((Get-CimInstance Win32_OperatingSystem).Caption)"
$A = [System.Windows.Automation.AutomationElement]; $T = [System.Windows.Automation.ControlType]
function hands { [Hands]::Do(@($args | ForEach-Object { $_ })) }
function window { foreach ($w in $A::RootElement.FindAll('Children', [System.Windows.Automation.PropertyCondition]::new($A::ClassNameProperty, 'Hemoglobin'))) { if ($w.Current.Name) { return $w } } }
function start_ours($url) { $was = $env:LOCALAPPDATA; $env:LOCALAPPDATA = "$PWD\p"; Start-Process .\hemo.exe $url; $env:LOCALAPPDATA = $was; foreach ($i in 1..60) { Start-Sleep -Milliseconds 250; if (window) { break } }; Start-Sleep 3; if (window) { [Hands]::Restore() } else { '  NO WINDOW' } }
function names($what) { $w = window; if ($w) { @($w.FindAll('Descendants', [System.Windows.Automation.Condition]::TrueCondition) | ForEach-Object { try { $_.Current.Name } catch { } } | Where-Object { $_ -match $what } | Select-Object -Unique) -join ' / ' } else { 'no window' } }
function marks { hands key ctrl+shift+o wait 1500; "  bookmarks: $(names '^(The page|Kill)')"; [Hands]::Shot("$PWD\out\marks-$($script:n).png"); $script:n++; hands key escape wait 300 }
mkdir p -Force | Out-Null; $n = 0
function files { (Get-ChildItem p -Recurse -File | Where-Object { $_.Length -gt 0 -and $_.DirectoryName -match 'Profiles' } | Sort-Object Name | ForEach-Object { "$($_.Name) $($_.Length)" }) -join ', ' }
function close { hands key alt+f4 wait 2500; $left = @(Get-Process hemo -ErrorAction SilentlyContinue).Count; if ($left) { "  still running: $left"; Get-Process hemo | Stop-Process -Force; Start-Sleep 1 } }
function said { [Hands]::Shot("$PWD\out\said-$($script:n).png"); $script:n++; "  it says: $(names 'damaged|newer|saved')" }
function past { hands key ctrl+h wait 1500; "  history: $(names '^The page')"; [Hands]::Shot("$PWD\out\past-$($script:n).png"); $script:n++; hands key escape wait 300 }
'=== a usual day'; start_ours 'http://127.0.0.1:8765/one.html'; hands key ctrl+d wait 800 key enter wait 1500; hands key ctrl+l type '127.0.0.1:8765/two.html' key enter wait 2500; said; past; close; "  files: $(files)"
$at = (Get-ChildItem p -Recurse -File -Filter history | Select-Object -First 1).DirectoryName; "  they lie in $($at -replace '^.*\\p\\', '')"
foreach ($turn in 1, 2) { $r = New-Object Random (10 * $turn); $sums = @{}
  foreach ($f in 'history', 'tabs', 'cookies', 'forms', 'trails') { if (Test-Path "$at\$f") { $b = [IO.File]::ReadAllBytes("$at\$f"); if ($f -eq 'tabs') { $b = $b[0..([int]($b.Length / 2))] } else { $b = New-Object byte[] 700; $r.NextBytes($b) }; [IO.File]::WriteAllBytes("$at\$f", $b); $sums[$f] = (Get-FileHash "$at\$f").Hash } }
  "=== damaged, turn $turn`: $(($sums.Keys | Sort-Object) -join ', ')"; $url = if ($turn -eq 1) { 'three' } else { 'one' }; start_ours "http://127.0.0.1:8765/$url.html"; "  title: $([Hands]::Title())"; said; marks; past; close
  "  files: $(files)"; "  put aside: $(($sums.Keys | Sort-Object | ForEach-Object { if (Test-Path "$at\$_.kept") { if ((Get-FileHash "$at\$_.kept").Hash -eq $sums[$_]) { "$_ as it was" } else { "$_ ANOTHER ONE" } } else { "$_ NOT" } }) -join ', ')"
  '=== once more'; start_ours 'http://127.0.0.1:8765/two.html'; said; marks; past; close }
Stop-Process $server -Force; exit 0
