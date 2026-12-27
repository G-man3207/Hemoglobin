$ErrorActionPreference = 'Continue'
& "$env:SystemRoot\System32\tar.exe" -xf hemoglobin-windows-x86_64.zip
function ask($name, $what) { "== $name"; $p = Start-Process .\hemo.exe "--serve $name `"`" 1280x800@1.0 `"`" `"`"" -PassThru -NoNewWindow -RedirectStandardOutput "$name.txt" -RedirectStandardError "$name.err"; Start-Sleep 1; (Measure-Command { & .\hemo.exe --session $name open $what 2>&1 | Select-Object -First 4 | Out-Host }).TotalMilliseconds; Start-Sleep 1; "still there: $(-not $p.HasExited) $(if ($p.HasExited) { $p.ExitCode })"; Get-Content "$name.txt", "$name.err"; & .\hemo.exe --session $name quit 2>&1 | Out-Host }
ask one 'data:text/html,hello'; ask two 'https://example.com/'; ask three 'about:blank'; ask four 'data:text/html,again'
"== as people do it"; & .\hemo.exe open 'data:text/html,<p>before' 2>&1 | Out-Host; & .\hemo.exe open 'data:text/html,<p>after' 2>&1 | Out-Host; & .\hemo.exe quit 2>&1 | Out-Host
