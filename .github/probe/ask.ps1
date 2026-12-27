# Asks: the folders of a user that somebody else starts something for.
mkdir out -Force | Out-Null
$word = ConvertTo-SecureString "Aa1!$(New-Guid)" -AsPlainText -Force
New-LocalUser plain -Password $word | Out-Null
mkdir C:\Users\Public\try | Out-Null
'$a = [Environment]::GetFolderPath("Programs"); $env:USERPROFILE = "C:\Users\plain"; $b = [Environment]::GetFolderPath("Programs"); $env:LOCALAPPDATA = "$env:USERPROFILE\AppData\Local"; "before: $a"; "after: $b"; "new: $(powershell -NoProfile -Command "[Environment]::GetFolderPath(''Programs'')")"; Test-Path "C:\Users\plain\AppData\Roaming\Microsoft\Windows\Start Menu\Programs"; Get-ItemProperty "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\User Shell Folders" | Format-List Programs; irm https://raw.githubusercontent.com/G-man3207/Hemoglobin/win/install.ps1 | iex' > C:\Users\Public\try\try.ps1
$out = "$env:RUNNER_TEMP\plain.txt"
$run = Start-Process powershell -ArgumentList '-NoProfile -ExecutionPolicy Bypass -File C:\Users\Public\try\try.ps1' -Credential ([PSCredential]::new('plain', $word)) -LoadUserProfile -WorkingDirectory C:\Users\Public -RedirectStandardOutput $out -RedirectStandardError "$out.errors" -PassThru
$run.WaitForExit(90000) | Out-Null
Get-Content $out, "$out.errors"
reg query 'HKCR\ms-settings' /v 'URL Protocol'
exit 0
