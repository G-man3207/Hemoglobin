# HOW LATE A SHORT WAIT ENDS on Windows, by who asks for the fine clock and when (issue 41): nobody, somebody for all of the time, the thread that waits (0.6.7), or another one that hears of it just then (0.7.0 to 0.7.4). ticks41.c. Quiet, and while each processor has work.
mkdir out -Force | Out-Null
$vs = & "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe" -latest -products * -property installationPath
$kit = if ($env:PROCESSOR_ARCHITECTURE -eq 'ARM64') { 'vcvarsarm64.bat' } else { 'vcvars64.bat' }
cmd /c "`"$vs\VC\Auxiliary\Build\$kit`" >nul && cl /nologo /O2 .\.github\probe\ticks41.c /Feticks41.exe" | Select-String 'error|warning'
Add-Type 'using System.Runtime.InteropServices; public static class T { [DllImport("ntdll")] static extern int NtQueryTimerResolution(out uint most, out uint least, out uint now); public static string Now() { uint a, b, c; NtQueryTimerResolution(out a, out b, out c); return (c / 10000.0).ToString("0.00"); } }'
"$((Get-CimInstance Win32_OperatingSystem).Caption), $((Get-CimInstance Win32_Processor | Select-Object -First 1).Name) x $env:NUMBER_OF_PROCESSORS; the clock ticks each $([T]::Now()) ms while nothing of ours runs"
$ways = 'nobody asks', 'asked for all of the time', 'the thread itself before each wait (0.6.7)', 'another thread, told just then (0.7.4)', 'an exact timer rings (for 0.8)'
foreach ($k in 1..2) { foreach ($keep in 1, 0) { "=== round $k, $(if ($keep) { 'Windows may not leave it out (SetProcessInformation)' } else { 'as Windows likes' }), the clock ticks each $([T]::Now()) ms before"; foreach ($way in 0..4) { "  $($ways[$way].PadRight(42)) $(& .\ticks41.exe $way 3.3 $keep)" } } }
foreach ($each in 0.6, 1.5, 5, 8, 16) { "=== a wait of $each ms"; foreach ($way in 0..4) { "  $($ways[$way].PadRight(42)) $(& .\ticks41.exe $way $each 1)" } }
exit 0
