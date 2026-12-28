# How often the picture of a song is in the display that Windows has for media: fifteen times alone, and fifteen times right after a sound without one.
mkdir out -Force | Out-Null
Add-Type -AssemblyName System.Drawing, System.Windows.Forms, UIAutomationClient, UIAutomationTypes, System.Runtime.WindowsRuntime
Add-Type -Path .github\probe\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms
[Hands]::Sharp(); function hands { [Hands]::Do(@($args | ForEach-Object { $_ })) }; function title($what) { "$what`: $([Hands]::Title())" }
. .github\probe\more.ps1
$server = Start-Process python ".github\probe\serve.py `"$PWD\out\said.txt`"" -PassThru -WindowStyle Hidden; Start-Sleep 2
$zip = Get-ChildItem next -Recurse -Filter hemoglobin-windows-x86_64.zip | Select-Object -First 1; & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName hemo.exe; & .\hemo.exe --version
Start-Process .\hemo.exe 'about:blank'; Start-Sleep 6; [Hands]::Restore(); hands wait 500
function look($ms) { $s = session; if (-not $s) { return "nothing after $ms" }; $p = await ($s.TryGetMediaPropertiesAsync()) ([Windows.Media.Control.GlobalSystemMediaTransportControlsSessionMediaProperties, Windows.Media.Control, ContentType = WindowsRuntime]); "'$($p.Title)' $(if ($p.Thumbnail) { 'there' } else { 'none' })" }
foreach ($before in $false, $true) {
  $all = @()
  foreach ($i in 1..15) {
    if ($before) { hands key ctrl+t wait 500 type 'http://127.0.0.1:8765/song.html?plain' key enter wait 1200 click 300 400 wait 1300 key ctrl+w wait 700 }
    hands key ctrl+t wait 500 type 'http://127.0.0.1:8765/song.html' key enter wait 1200 click 300 400 wait 1500; $a = look 1500; hands wait 1500; $b = look 3000; $all += "$a | $b"; hands key ctrl+w wait 700
  }
  "$(if ($before) { 'after a sound without one' } else { 'alone' }): $(($all | Group-Object | Sort-Object Count -Descending | ForEach-Object { "$($_.Count) times $($_.Name)" }) -join '; ')"
}
Get-Process hemo -ErrorAction SilentlyContinue | Stop-Process -Force; Stop-Process $server -Force
exit 0
