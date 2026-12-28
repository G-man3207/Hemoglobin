# How often the picture of a song is in the display that Windows has for media: fifteen times alone, and fifteen times right after a sound without one.
$env:ONLY = 'center'
mkdir out -Force | Out-Null
Add-Type -AssemblyName System.Drawing, System.Windows.Forms, UIAutomationClient, UIAutomationTypes, System.Runtime.WindowsRuntime
Add-Type -Path .github\probe\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms
[Hands]::Sharp(); function hands { [Hands]::Do(@($args | ForEach-Object { $_ })) }; function title($what) { "$what`: $([Hands]::Title())" }
. .github\probe\more.ps1
$server = Start-Process python ".github\probe\serve.py `"$PWD\out\said.txt`"" -PassThru -WindowStyle Hidden; Start-Sleep 2
$zip = Get-ChildItem next -Recurse -Filter hemoglobin-windows-x86_64.zip | Select-Object -First 1; & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName hemo.exe; & .\hemo.exe --version
Start-Process .\hemo.exe 'about:blank'; Start-Sleep 6; [Hands]::Restore(); hands wait 500
function look($ms) { $s = session; if (-not $s) { return "nothing after $ms" }; $p = await ($s.TryGetMediaPropertiesAsync()) ([Windows.Media.Control.GlobalSystemMediaTransportControlsSessionMediaProperties, Windows.Media.Control, ContentType = WindowsRuntime]); "'$($p.Title)' $(if ($p.Thumbnail) { 'there' } else { 'none' })" }
# ONLY=long: twelve times what the trial of the whole window does before its song: the buttons of the display, the keys for media, and the computer going to sleep. Where the picture
# is missing: does it come with a pause, with other words, with another picture?
# ONLY=quick: new pictures, with other words so many milliseconds later: how often each comes without its picture.
# ONLY=center: a sound, a notification and Win+N as in the trial of the whole window, and then the song in a new tab, ten times each, with and without each of them.
if ($env:ONLY -eq 'center') {
  $null = [Windows.UI.Notifications.ToastNotificationManager, Windows.UI.Notifications, ContentType = WindowsRuntime]
  foreach ($way in 'nothing', 'win+n', 'win+a', 'buttons', 'win+n, buttons') {
    $all = @(); Get-Process hemo -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 2; Start-Process .\hemo.exe 'about:blank'; Start-Sleep 5; [Hands]::Restore(); hands wait 500
    foreach ($i in 1..10) {
      hands key ctrl+l wait 300 type 'http://127.0.0.1:8765/song.html?plain' key enter wait 1500 click 300 400 wait 1300
      if ($way -match 'win\+n') { hands key win+n wait 2000 key escape wait 500 }; if ($way -match 'win\+a') { hands key win+a wait 2000 key escape wait 500 }
      if ($way -match 'buttons') { $s = session; if ($s) { $null = await ($s.TryPauseAsync()) ([bool]); hands wait 800; $null = await ($s.TrySkipNextAsync()) ([bool]) }; hands wait 500 key '#B3' wait 800 key '#B0' wait 500 key '#B3' wait 800 }
      hands key ctrl+t wait 500; hands key ctrl+shift+tab wait 500; hands key ctrl+w wait 1200
      hands key ctrl+l wait 300 type 'http://127.0.0.1:8765/song.html' key enter wait 2500 click 160 440 wait 2500; $all += look; hands key ctrl+t wait 500; hands key ctrl+shift+tab wait 500; hands key ctrl+w wait 700
    }
    "after ${way}: $(($all | Group-Object | Sort-Object Count -Descending | ForEach-Object { "$($_.Count) times $($_.Name)" }) -join '; ')"
  }
  Get-Process hemo -ErrorAction SilentlyContinue | Stop-Process -Force; Stop-Process $server -Force; exit 0
}
# ONLY=link: ten fresh starts, each with a sound, then the shortcut in the start menu made anew or left alone, and three seconds later the song.
if ($env:ONLY -eq 'link') {
  $path = "$([Environment]::GetFolderPath('Programs'))\Hemoglobin.lnk"; $all = @()
  foreach ($i in 1..20) {
    $anew = $i % 2 -eq 1; Get-Process hemo -ErrorAction SilentlyContinue | Stop-Process -Force; if ($anew) { Remove-Item $path -ErrorAction SilentlyContinue }; Start-Sleep 2
    Start-Process .\hemo.exe 'http://127.0.0.1:8765/song.html?plain'; Start-Sleep 5; [Hands]::Restore(); hands wait 500 click 300 400 wait 2000
    if ($anew) { $link = (New-Object -ComObject WScript.Shell).CreateShortcut($path); $link.TargetPath = "$PWD\hemo.exe"; $link.Save() }; hands wait 3000
    hands key ctrl+t wait 500 type 'http://127.0.0.1:8765/song.html' key enter wait 2500 click 160 440 wait 2500; $a = look; hands wait 3000; $b = look; $id = $(try { (session).SourceAppUserModelId } catch { '' })
    "$i $(if ($anew) { 'made anew' } else { 'left alone' }): $a, 3 s later $b, known as $id"
  }
} elseif ($env:ONLY -eq 'quick') {
  hands key ctrl+l wait 300 type 'http://127.0.0.1:8765/song.html' key enter wait 2500 click 160 440 wait 2500; "it begins: $(look)"; $all = @()
  foreach ($i in 1..96) { hands key q wait 900; $l = look; $all += [pscustomobject]@{ Wait = $(if ($l -match 'after (-?\d+)') { $Matches[1] } else { 9999 }); Is = ($l -replace '^.* ', ''); All = $l } }
  $all | Group-Object Wait | Sort-Object { [int]$_.Name } | ForEach-Object { "other words after $($_.Name) ms: $(($_.Group | Where-Object Is -eq 'none').Count) of $($_.Count) without" }; "the last ones: $(($all | Select-Object -Last 3 | ForEach-Object All) -join '; ')"
} elseif ($env:ONLY -eq 'long') {
  Add-Type 'using System; using System.Runtime.InteropServices; public static class Spot { [DllImport("user32", CharSet = CharSet.Unicode)] public static extern IntPtr FindWindowW(string kind, string title); [DllImport("user32")] public static extern bool PostMessageW(IntPtr w, uint what, IntPtr a, IntPtr b); }'
  function power($what) { $null = [Spot]::PostMessageW([Spot]::FindWindowW('Hemoglobin', $null), 0x218, [IntPtr]$what, [IntPtr]::Zero); hands wait 900 }
  $link = (New-Object -ComObject WScript.Shell).CreateShortcut("$([Environment]::GetFolderPath('Programs'))\Hemoglobin.lnk"); $link.TargetPath = "$PWD\hemo.exe"; $link.Save(); hands wait 3000
  foreach ($i in 1..12) {
    hands key ctrl+l wait 300 type 'http://127.0.0.1:8765/song.html?plain' key enter wait 1500 click 300 400 wait 1300
    $t = [Hands]::Title(); if ($i -le 2) { [Hands]::Shot("$PWD\out\plain-$i.png") }; $s = session; $first = [bool]$s; if ($s) { $null = await ($s.TryPauseAsync()) ([bool]); hands wait 800; $null = await ($s.TrySkipNextAsync()) ([bool]) }
    hands wait 500 key '#B3' wait 800 key '#B0' wait 500 key '#B3' wait 800 key '#B3' wait 800; power 4; power 0x12; hands key '#B3' wait 800; power 4; power 0x12
    hands key ctrl+t wait 500; hands key ctrl+shift+tab wait 500; hands key ctrl+w wait 1200
    hands key ctrl+l wait 300 type 'http://127.0.0.1:8765/song.html' key enter wait 2500 click 160 440 wait 2500; $a = look; if ($i -le 2) { [Hands]::Shot("$PWD\out\song-$i.png") }; hands wait 3000; $b = look; $say = "$i`: $a, 3 s later $b; before it '$t', in the display $first; now '$([Hands]::Title())' in front of '$([Hands]::Front())'"
    if ($b -match 'none') {
      hands key '#B3' wait 1000; $say += "; paused $(look)"; hands key '#B3' wait 1000; $say += "; goes on $(look)"
      hands key w wait 1500; $say += "; other words $(look)"; hands key p wait 1500; $say += "; another picture $(look)"
    }
    $say; hands key ctrl+t wait 500; hands key ctrl+shift+tab wait 500; hands key ctrl+w wait 700
  }
} else {
foreach ($before in $false, $true) {
  $all = @()
  foreach ($i in 1..15) {
    if ($before) { hands key ctrl+t wait 500 type 'http://127.0.0.1:8765/song.html?plain' key enter wait 1200 click 300 400 wait 1300 key ctrl+w wait 700 }
    hands key ctrl+t wait 500 type 'http://127.0.0.1:8765/song.html' key enter wait 1200 click 300 400 wait 1500; $a = look 1500; hands wait 1500; $b = look 3000; $all += "$a | $b"; hands key ctrl+w wait 700
  }
  "$(if ($before) { 'after a sound without one' } else { 'alone' }): $(($all | Group-Object | Sort-Object Count -Descending | ForEach-Object { "$($_.Count) times $($_.Name)" }) -join '; ')"
}
}
Get-Process hemo -ErrorAction SilentlyContinue | Stop-Process -Force; Stop-Process $server -Force
exit 0
