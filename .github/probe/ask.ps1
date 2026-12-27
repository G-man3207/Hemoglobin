# Asks: the folders of a user that somebody else starts something for.
mkdir out -Force | Out-Null
$word = ConvertTo-SecureString "Aa1!$(New-Guid)" -AsPlainText -Force
New-LocalUser plain -Password $word | Out-Null
mkdir C:\Users\Public\try | Out-Null
'cd C:\Users\Public\try; "$env:LOCALAPPDATA $env:USERPROFILE $([Environment]::GetFolderPath("Programs"))"; irm https://raw.githubusercontent.com/G-man3207/Hemoglobin/win/install.ps1 | iex; [Environment]::GetEnvironmentVariable("Path", "User"); hemo --once open https://example.com/; whoami' > C:\Users\Public\try\try.ps1
$out = "$env:RUNNER_TEMP\plain.txt"
$run = Start-Process powershell -ArgumentList '-NoProfile -ExecutionPolicy Bypass -File C:\Users\Public\try\try.ps1' -Credential ([PSCredential]::new('plain', $word)) -LoadUserProfile -UseNewEnvironment -WorkingDirectory C:\Users\Public -RedirectStandardOutput $out -RedirectStandardError "$out.errors" -PassThru
$run.WaitForExit(90000) | Out-Null
Get-Content $out, "$out.errors"
reg query 'HKCR\ms-settings' /v 'URL Protocol'
exit 0
