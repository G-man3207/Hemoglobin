# How often Win+Left puts the window at the left half of the screen: right after a menu was closed with Escape, and after a pause.
mkdir out -Force | Out-Null
Add-Type -AssemblyName System.Drawing, System.Windows.Forms
Add-Type -Path .github\probe\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms
[Hands]::Sharp(); function hands { [Hands]::Do(@($args | ForEach-Object { $_ })) }
function place { $r = [Hands]::Place(); "$($r.X) $($r.Y) $($r.Width) $($r.Height)" }
$zip = Get-ChildItem next -Recurse -Filter hemoglobin-windows-x86_64.zip | Select-Object -First 1; & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName hemo.exe; & .\hemo.exe --version
Start-Process .\hemo.exe 'data:text/html,<title>snap</title><h1>snap</h1>'; Start-Sleep 6; [Hands]::Restore(); hands wait 800
foreach ($pause in 0, 400) {
  $ok = 0; $all = @()
  foreach ($i in 1..15) {
    hands key alt+space wait 600 key escape right 500 18 wait 600 key escape; if ($pause) { hands wait $pause }
    hands key win+left wait 1000; $p = place; if ($p -match '^0 0 512 ') { $ok++; hands key win+right wait 700 key escape wait 300 } else { $all += $p }
    [Hands]::Restore(); hands wait 300; if ((place) -match '^(0|512) 0 512 ') { hands key win+down wait 600; [Hands]::Restore(); hands wait 400 }
  }
  "with a pause of $pause ms: $ok of 15; otherwise: $(($all | Select-Object -Unique) -join ', ')"
}
Get-Process hemo -ErrorAction SilentlyContinue | Stop-Process -Force
exit 0
