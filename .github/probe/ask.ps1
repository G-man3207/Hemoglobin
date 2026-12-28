# Game controllers in Chrome and in ours (next/, if there): a driver that pretends one of an Xbox, ViGEmBus. What a page hears when it is plugged in, of each button and stick, and when it is gone, and what looking costs.
mkdir out -Force | Out-Null
Add-Type -AssemblyName System.Drawing, System.Windows.Forms
Add-Type -Path .github\probe\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms
[Hands]::Sharp(); function hands { [Hands]::Do(@($args | ForEach-Object { $_ })) }
$log = "$PWD\out\said.txt"; '' | Set-Content $log -Encoding utf8
$server = Start-Process python ".github\probe\serve.py `"$log`"" -PassThru -WindowStyle Hidden; Start-Sleep 2
function said { Start-Sleep -Milliseconds 350; $script:from = if ($script:from) { $script:from } else { 0 }; $all = @(Get-Content $log -Encoding utf8 | Where-Object { $_ -and $_ -notmatch '^### ' }); ($all | Select-Object -Skip $from | ForEach-Object { $_ -replace '^\w+: ' }) -join ' | '; $script:from = $all.Count }
Invoke-WebRequest https://github.com/nefarius/ViGEmBus/releases/download/v1.22.0/ViGEmBus_1.22.0_x64_x86_arm64.exe -OutFile vigem.exe -UseBasicParsing
$p = Start-Process .\vigem.exe '/exenoui', '/qn', '/norestart' -PassThru -Wait; "the driver: status $($p.ExitCode); $((Get-Service ViGEmBus -ErrorAction SilentlyContinue).Status); $(Get-PnpDevice -FriendlyName '*ViGEm*' -ErrorAction SilentlyContinue | ForEach-Object { "$($_.FriendlyName) $($_.Status)" })"
Invoke-WebRequest https://www.nuget.org/api/v2/package/Nefarius.ViGEm.Client/1.21.256 -OutFile client.zip -UseBasicParsing; Expand-Archive client.zip client; Get-ChildItem client -Recurse -Filter *.dll | ForEach-Object { $_.FullName -replace '.*client\\' }
Add-Type -Path (Get-ChildItem client -Recurse -Filter Nefarius.ViGEm.Client.dll | Select-Object -First 1).FullName
$client = New-Object Nefarius.ViGEm.Client.ViGEmClient
$B = [Nefarius.ViGEm.Client.Targets.Xbox360.Xbox360Button]; $S = [Nefarius.ViGEm.Client.Targets.Xbox360.Xbox360Slider]; $X = [Nefarius.ViGEm.Client.Targets.Xbox360.Xbox360Axis]
function through($who, $open) {
  "=== $who"; & $open "http://127.0.0.1:8765/pads.html?$who"; Start-Sleep 7; "  $(said)"
  $pad = $client.CreateXbox360Controller(); $pad.Connect(); Start-Sleep 4; "  plugged in: $(said)"
  $pad.SetButtonState($B::A, $true); Start-Sleep -Milliseconds 300; "  A down: $(said)"; $pad.SetButtonState($B::A, $false); "  A up: $(said)"
  foreach ($n in 'B', 'X', 'Y', 'LeftShoulder', 'RightShoulder', 'Back', 'Start', 'LeftThumb', 'RightThumb', 'Up', 'Down', 'Left', 'Right', 'Guide') { $pad.SetButtonState($B::$n, $true); Start-Sleep -Milliseconds 120; $x1 = said; $pad.SetButtonState($B::$n, $false); Start-Sleep -Milliseconds 60; $null = said; "  ${n}: $x1" }
  foreach ($n in 'LeftTrigger', 'RightTrigger') { foreach ($v in 20, 128, 255) { $pad.SetSliderValue($S::$n, [byte]$v); Start-Sleep -Milliseconds 120; "  $n $v`: $(said)" }; $pad.SetSliderValue($S::$n, [byte]0); $null = said }
  foreach ($n in 'LeftThumbX', 'LeftThumbY', 'RightThumbX', 'RightThumbY') { foreach ($v in 32767, -32768, 8000) { $pad.SetAxisValue($X::$n, [int16]$v); Start-Sleep -Milliseconds 120; "  $n $v`: $(said)" }; $pad.SetAxisValue($X::$n, [int16]0); $null = said }
  $all = @(); foreach ($k in 1..20) { $t = [Diagnostics.Stopwatch]::StartNew(); $had = @(Get-Content $log).Count; $pad.SetButtonState($B::A, ($k % 2 -eq 1)); while (@(Get-Content $log).Count -le $had -and $t.ElapsedMilliseconds -lt 1000) { }; $all += $t.ElapsedMilliseconds; Start-Sleep -Milliseconds 37 }; $null = said; "  from the button to the server: median $(($all | Sort-Object)[10]) ms, at most $(($all | Measure-Object -Maximum).Maximum)"
  $names = if ($who -eq 'ours') { 'hemo' } else { 'chrome' }; $t0 = (Get-Process $names | Measure-Object TotalProcessorTime.TotalMilliseconds -ErrorAction SilentlyContinue); $cost = { (Get-Process $names -ErrorAction SilentlyContinue | ForEach-Object { $_.TotalProcessorTime.TotalMilliseconds } | Measure-Object -Sum).Sum }
  $a = & $cost; Start-Sleep 5; "  looking costs $([int]((& $cost) - $a)) ms of the processor in 5 s"
  $second = $client.CreateXbox360Controller(); $second.Connect(); Start-Sleep 4; $second.SetButtonState($B::Y, $true); Start-Sleep -Milliseconds 200; "  a second one: $(said)"; $pad.Disconnect(); Start-Sleep 4; "  the first unplugged: $(said)"
  hands key ctrl+t wait 1500; $second.SetButtonState($B::Y, $false); $second.SetButtonState($B::X, $true); "  with another tab in front: $(said)"; $a = & $cost; Start-Sleep 5; "  and costs $([int]((& $cost) - $a)) ms in 5 s"; hands key ctrl+w wait 1200; "  back: $(said)"
  $second.Disconnect(); Start-Sleep 4; "  the second unplugged: $(said)"
}
$zip = Get-ChildItem next -Recurse -Filter hemoglobin-windows-x86_64.zip -ErrorAction SilentlyContinue | Select-Object -First 1
if ($zip) { & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName hemo.exe; through 'ours' { param($url) Start-Process .\hemo.exe $url; Start-Sleep 4; [Hands]::Restore() }; Get-Process hemo | Stop-Process -Force }
if ($env:ONLY -ne 'ours') { through 'chrome' { param($url) Start-Process "$env:ProgramFiles\Google\Chrome\Application\chrome.exe" "--no-first-run --no-default-browser-check --user-data-dir=$PWD\p $url" }; Get-Process chrome | Stop-Process -Force }
Stop-Process $server -Force
exit 0
