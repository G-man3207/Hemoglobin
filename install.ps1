# Puts the newest release of Hemoglobin into %LOCALAPPDATA%\Programs\Hemoglobin. The same line again updates it.
#
#     irm https://raw.githubusercontent.com/G-man3207/Hemoglobin/main/install.ps1 | iex

# In a block, so that nothing of it stays in the PowerShell that runs it.
& {
    $ErrorActionPreference = 'Stop'
    # Windows PowerShell takes minutes for a download that says how far it is.
    $ProgressPreference = 'SilentlyContinue'
    $to = "$env:LOCALAPPDATA\Programs\Hemoglobin"
    $new = "$to\new"
    if (Test-Path $new) { Remove-Item $new -Recurse -Force }
    New-Item $new -ItemType Directory -Force | Out-Null
    try {
        Invoke-WebRequest https://github.com/G-man3207/Hemoglobin/releases/latest/download/hemoglobin-windows-x86_64.zip -OutFile "$new\file.zip" -UseBasicParsing
        & "$env:SystemRoot\System32\tar.exe" -xf "$new\file.zip" -C $new
        Remove-Item "$new\file.zip"
        # A page needs more of the system than the program itself.
        if (-not (& "$new\hemo.exe" --once open 'data:text/html,hello' | Select-String hello -Quiet)) { throw 'Hemoglobin does not run here. It needs Windows 10 or 11, and a processor of Intel or AMD with AVX2.' }
        # Nothing can take the place of a program that runs, but it can get another name, and goes on by that until it ends. The next time it goes.
        if (Test-Path "$to\hemo.exe") { Move-Item "$to\hemo.exe" "$to\$(New-Guid).old" }
        Move-Item "$new\*" $to -Force
        Remove-Item "$to\*.old" -Force -ErrorAction SilentlyContinue
    } finally { Remove-Item $new -Recurse -Force -ErrorAction SilentlyContinue }
    "$(& "$to\hemo.exe" --version) is in $to."
    # As it is written there: .NET would put the folders of today in the place of names such as %USERPROFILE%.
    $path = (Get-Item HKCU:\Environment).GetValue('Path', '', 'DoNotExpandEnvironmentNames')
    if (($path -split ';') -notcontains $to) {
        Set-ItemProperty HKCU:\Environment Path (@($path.TrimEnd(';'), $to) -ne '' -join ';') -Type ExpandString
        # Nothing goes with this one, but it tells everybody that there is something new.
        [Environment]::SetEnvironmentVariable('HEMO_NEWS', [NullString]::Value, 'User')
        $env:Path += ";$to"
        'That folder is in your PATH now. Terminals that are open already may have to start again.'
    }
    'Run "hemo help" for what agents and scripts can do. There is no window on Windows yet.'
}
