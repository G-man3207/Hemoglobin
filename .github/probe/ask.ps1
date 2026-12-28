# Which threads of ours wake while nothing happens, and where each of them waits: next/ with one page of the scene (quiet, spinner, clock: rest.html).
param([string]$Scene = 'quiet', [int]$Warm = 60, [int]$Take = 30)
$env:ORDERS = '1'
mkdir out, site -Force | Out-Null
Add-Type -Path .github\probe\count.cs -ReferencedAssemblies System.Core
Copy-Item .github\probe\rest.html site\rest.html
$server = Start-Process python '-m http.server 8123 --bind 127.0.0.1 --directory site' -PassThru -WindowStyle Hidden; Start-Sleep 2
$zip = Get-ChildItem next -Recurse -Filter hemoglobin-windows-x86_64.zip | Select-Object -First 1; & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName hemo.exe
$p = Start-Process .\hemo.exe "http://127.0.0.1:8123/rest.html?$Scene&vis" -PassThru -NoNewWindow; Start-Sleep $Warm
Get-CimInstance Win32_Process -Filter "Name='hemo.exe'" | ForEach-Object { "$($_.ProcessId) $($_.CommandLine -replace '.*hemo.exe"? ?', '')" }
[Count]::Threads($p.Id, $Take)
$cdb = 'C:\Program Files (x86)\Windows Kits\10\Debuggers\x64\cdb.exe'
if ($env:ORDERS) {
    # What the browser says to the process of the windows and back, one after the other: how many bytes each call asks for or gives, and the number of the news.
    'r $t0=0', 'bp KERNELBASE!ReadFile "r $t0=@$t0+1; .printf \"r%d \", @r8; .if (@$t0 > 400) { qd } .else { gc }"', 'bp KERNELBASE!WriteFile "r $t0=@$t0+1; .printf \"W%d:%d \", @r8, by(@rdx+4); .if (@$t0 > 400) { qd } .else { gc }"', 'bp user32!PostMessageW "r $t0=@$t0+1; .printf \"p%x \", @edx; .if (@$t0 > 400) { qd } .else { gc }"', 'g' | Set-Content orders.txt -Encoding ascii
    $w = Get-CimInstance Win32_Process -Filter "Name='hemo.exe'" | Where-Object CommandLine -like '*--user32*' | Select-Object -First 1
    "=== orders"; & $cdb -p $w.ProcessId -pd -cf orders.txt 2>&1 | Where-Object { $_ -match '\b(r|W|p)[0-9a-f]+' } | Select-Object -Last 6 | ForEach-Object { "$_" }
}
foreach ($x in Get-CimInstance Win32_Process -Filter "Name='hemo.exe'") { "=== stacks of $($x.ProcessId) $($x.CommandLine -replace '.*hemo.exe"? ?', '')"; & $cdb -p $x.ProcessId -pv -y 'srv*C:\symbols*https://msdl.microsoft.com/download/symbols' -c '.lines -d; ~*kn 14; q' 2>&1 | Where-Object { $_ -match '^\s+\d+\s+Id:|^[.#]?\s*\d+\s+Id:|^[0-9a-f]{2} ' } | ForEach-Object { $_ -replace '^([0-9a-f]{2}) [0-9a-f`]+ [0-9a-f`]+ ', '   $1 ' } }
Stop-Process $server -Force; Get-Process hemo -ErrorAction SilentlyContinue | Stop-Process -Force
exit 0
