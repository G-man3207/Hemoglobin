# The public line, as people type it.
mkdir out -Force | Out-Null
irm https://raw.githubusercontent.com/G-man3207/Hemoglobin/main/install.ps1 | iex
"--- hemo by its name:"
hemo --version
hemo open https://example.com/
hemo quit
Get-ChildItem $env:LOCALAPPDATA\Programs\Hemoglobin | Format-Table Name, Length | Out-String
"--- once more, over it:"
irm https://raw.githubusercontent.com/G-man3207/Hemoglobin/main/install.ps1 | iex
exit 0
