# What a bare window hears of a pen that pretends, without and with the property that turns pressing and holding off.
mkdir out -Force | Out-Null
Add-Type -AssemblyName System.Drawing, System.Windows.Forms
Add-Type -Path .github\probe\pen.cs -ReferencedAssemblies System.Drawing
Add-Type -Path .github\probe\raw.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms
foreach ($property in $false, $true) {
    "===== with the property: $property"; $null = [Raw]::Open($property); Start-Sleep 1
    function pen { [Pen]::Do(100, 100, @($args | ForEach-Object { $_ })); Start-Sleep -Milliseconds 300 }
    pen near 300 200 wait 60; "--- near$([Raw]::Said())"
    pen down 300 200 300 wait 700 up wait 60; "--- pressed for 0.7 s$([Raw]::Said())"
    pen down 300 200 300 go 400 250 300 up wait 60; "--- a line$([Raw]::Said())"
    pen rubber 1 near 300 200 wait 60 down 300 200 300 wait 60 up wait 60 rubber 0 wait 30; "--- the rubber$([Raw]::Said())"
    pen barrel 1 near 300 200 down 300 200 300 wait 60 up barrel 0 wait 60; "--- the button at its side$([Raw]::Said())"
    pen near 300 15 down 300 15 300 wait 40 go 350 60 300 wait 40 up wait 60; "--- by its title$([Raw]::Said())`n  now at $([Raw]::Place())"
    pen away; [Raw]::Shut(); Start-Sleep 1
}
exit 0
