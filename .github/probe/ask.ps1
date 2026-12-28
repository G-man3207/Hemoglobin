# Game controllers in Firefox and in ours (next/, if there). The machines have none, and no driver that pretends some runs there, so pads.c takes the place of the system's XInput1_4.dll: what a page hears when one is plugged in, of each button and stick, and when it is gone, and what looking costs.
$env:ONLY = 'ours'
mkdir out -Force | Out-Null
Add-Type -AssemblyName System.Drawing, System.Windows.Forms
Add-Type -Path .github\probe\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms
[Hands]::Sharp(); function hands { [Hands]::Do(@($args | ForEach-Object { $_ })) }
$log = "$PWD\out\said.txt"; '' | Set-Content $log -Encoding utf8
$server = Start-Process python ".github\probe\serve.py `"$log`"" -PassThru -WindowStyle Hidden; Start-Sleep 2
function said { Start-Sleep -Milliseconds 350; $script:from = if ($script:from) { $script:from } else { 0 }; $all = @(Get-Content $log -Encoding utf8 | Where-Object { $_ -and $_ -notmatch '^### ' }); ($all | Select-Object -Skip $from | ForEach-Object { $_ -replace '^\w+: ' }) -join ' | '; $script:from = $all.Count }
$vs = & "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe" -latest -products * -property installationPath
cmd /c "`"$vs\VC\Auxiliary\Build\vcvars64.bat`" >nul && cl /nologo /O2 /LD .github\probe\pads.c /link /DEF:.github\probe\pads.def /OUT:XInput1_4.dll" | Out-Null
$there = "$env:SystemRoot\System32\XInput1_4.dll"; "the system's own: $(if (Test-Path $there) { (Get-Item $there).VersionInfo.FileVersion } else { 'none' }); ours: $((Get-Item XInput1_4.dll).Length) bytes"
if (Test-Path $there) { takeown /f $there | Out-Null; icacls $there /grant 'Administrators:F' | Out-Null; Move-Item $there "$there.was" -Force }; Copy-Item XInput1_4.dll $there
$map = [IO.MemoryMappedFiles.MemoryMappedFile]::CreateOrOpen('hemo_pads', 80); $at = $map.CreateViewAccessor()
$pads = 0..3 | ForEach-Object { @{ there = 0; n = 0; b = 0; lt = 0; rt = 0; lx = 0; ly = 0; rx = 0; ry = 0 } }
function set_pad($i, $what) { $p = $pads[$i]; foreach ($k in $what.Keys) { $p[$k] = $what[$k] }; $p.n++; $o = $i * 20; $at.Write($o + 4, [uint32]$p.n); $at.Write($o + 8, [uint16]$p.b); $at.Write($o + 10, [byte]$p.lt); $at.Write($o + 11, [byte]$p.rt); $j = 12; foreach ($k in 'lx', 'ly', 'rx', 'ry') { $at.Write($o + $j, [int16]$p[$k]); $j += 2 }; $at.Write($o, [byte]$p.there) }
$bits = [ordered]@{ B = 0x2000; X = 0x4000; Y = 0x8000; LB = 0x100; RB = 0x200; Back = 0x20; Start = 0x10; LeftStick = 0x40; RightStick = 0x80; Up = 1; Down = 2; Left = 4; Right = 8; Guide = 0x400 }
Add-Type 'using System.Runtime.InteropServices; public static class XI { [DllImport("XInput1_4.dll")] static extern uint XInputGetState(uint i, byte[] s); public static string Say(uint i) { var s = new byte[16]; uint a = XInputGetState(i, s); return a + ": " + System.BitConverter.ToString(s); } }'
"nothing there says $([XI]::Say(0))"; set_pad 0 @{ there = 1; b = 0x1000; lt = 7; lx = -2 }; "and one says $([XI]::Say(0))"; set_pad 0 @{ there = 0; b = 0; lt = 0; lx = 0 }
function through($who, $open, $before = $false) {
  "=== $who$(if ($before) { ', plugged in before' })"; if ($before) { set_pad 0 @{ there = 1 } }; & $open "http://127.0.0.1:8765/pads.html?$who"; Start-Sleep 7; "  $(said)"
  set_pad 0 @{ there = 1 }; Start-Sleep 4; "  plugged in: $(said)"
  set_pad 0 @{ b = 0x1000 }; Start-Sleep -Milliseconds 300; "  A down: $(said)"; set_pad 0 @{ b = 0 }; "  A up: $(said)"
  foreach ($n in $bits.Keys) { set_pad 0 @{ b = $bits[$n] }; Start-Sleep -Milliseconds 120; $x1 = said; set_pad 0 @{ b = 0 }; Start-Sleep -Milliseconds 60; $null = said; "  ${n}: $x1" }
  foreach ($n in 'lt', 'rt') { foreach ($v in 20, 128, 255) { set_pad 0 @{ $n = $v }; Start-Sleep -Milliseconds 120; "  $n $v`: $(said)" }; set_pad 0 @{ $n = 0 }; $null = said }
  foreach ($n in 'lx', 'ly', 'rx', 'ry') { foreach ($v in 32767, -32768, 8000) { set_pad 0 @{ $n = $v }; Start-Sleep -Milliseconds 120; "  $n $v`: $(said)" }; set_pad 0 @{ $n = 0 }; $null = said }
  $all = @(); foreach ($k in 1..20) { $t = [Diagnostics.Stopwatch]::StartNew(); $had = @(Get-Content $log).Count; set_pad 0 @{ b = $(if ($k % 2) { 0x1000 } else { 0 }) }; while (@(Get-Content $log).Count -le $had -and $t.ElapsedMilliseconds -lt 1000) { }; $all += $t.ElapsedMilliseconds; Start-Sleep -Milliseconds 37 }; $null = said; "  from the button to the server: median $(($all | Sort-Object)[10]) ms, at most $(($all | Measure-Object -Maximum).Maximum)"
  $names = if ($who -eq 'ours') { 'hemo' } else { 'firefox' }; $cost = { (Get-Process $names -ErrorAction SilentlyContinue | ForEach-Object { $_.TotalProcessorTime.TotalMilliseconds } | Measure-Object -Sum).Sum }
  $a = & $cost; Start-Sleep 5; "  looking costs $([int]((& $cost) - $a)) ms of the processor in 5 s"
  set_pad 1 @{ there = 1 }; Start-Sleep 4; set_pad 1 @{ b = 0x8000 }; Start-Sleep -Milliseconds 200; "  a second one: $(said)"; set_pad 0 @{ there = 0 }; Start-Sleep 4; "  the first unplugged: $(said)"
  hands key ctrl+t wait 1500; set_pad 1 @{ b = 0x4000 }; "  with another tab in front: $(said)"; $a = & $cost; Start-Sleep 5; "  and costs $([int]((& $cost) - $a)) ms in 5 s"; hands key ctrl+w wait 1200; "  back: $(said)"
  set_pad 1 @{ there = 0; b = 0 }; Start-Sleep 4; "  the second unplugged: $(said)"
}
$zip = Get-ChildItem next -Recurse -Filter hemoglobin-windows-x86_64.zip -ErrorAction SilentlyContinue | Select-Object -First 1
if ($zip) { & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName hemo.exe; through 'ours' { param($url) Start-Process .\hemo.exe $url; Start-Sleep 4; [Hands]::Restore() }; Get-Process hemo | Stop-Process -Force }
# Chrome asks Windows.Gaming.Input today, which knows nothing of ours. Firefox asks XInput.
if ($env:ONLY -ne 'ours') { mkdir ff -Force | Out-Null; 'user_pref("browser.aboutwelcome.enabled", false); user_pref("datareporting.policy.dataSubmissionEnabled", false); user_pref("browser.shell.checkDefaultBrowser", false);' | Set-Content ff\user.js -Encoding ascii
  through 'firefox' { param($url) Start-Process "$env:ProgramFiles\Mozilla Firefox\firefox.exe" "-no-remote -profile $PWD\ff $url"; Start-Sleep 6 } $true; Get-Process firefox | Stop-Process -Force }
Stop-Process $server -Force
exit 0
