# Where this computer is, as Windows tells a program that nobody installed from its store: what each of its switches does, what the question looks like, what comes and when.
mkdir out -Force | Out-Null
Add-Type -AssemblyName System.Drawing, System.Windows.Forms, System.Runtime.WindowsRuntime
Add-Type -Path .github\probe\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms
[Hands]::Sharp(); $n = 0; function shot($name) { $script:n++; [Hands]::Shot("$PWD\out\$('{0:00}' -f $script:n)-$name.png") }
$AsTask = ([System.WindowsRuntimeSystemExtensions].GetMethods() | Where-Object { $_.Name -eq 'AsTask' -and $_.GetParameters().Count -eq 1 -and $_.GetParameters()[0].ParameterType.Name -eq 'IAsyncOperation`1' })[0]
function await($op, $type, $ms = 15000) { $t = $AsTask.MakeGenericMethod($type).Invoke($null, @($op)); try { if (-not $t.Wait($ms)) { return "nothing within $ms ms" } } catch { return "FAILED: $($_.Exception.InnerException.InnerException.Message) $($_.Exception.InnerException.InnerException.HResult.ToString('x'))" }; $t.Result }
$G = [Windows.Devices.Geolocation.Geolocator, Windows.Devices.Geolocation, ContentType = WindowsRuntime]
$S = [Windows.Devices.Geolocation.GeolocationAccessStatus, Windows.Devices.Geolocation, ContentType = WindowsRuntime]; $P = [Windows.Devices.Geolocation.Geoposition, Windows.Devices.Geolocation, ContentType = WindowsRuntime]
$store = 'SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\location'
function state { "    the machine: $((Get-ItemProperty "HKLM:\$store" -ErrorAction SilentlyContinue).Value), the user: $((Get-ItemProperty "HKCU:\$store" -ErrorAction SilentlyContinue).Value), desktop programs: $((Get-ItemProperty "HKCU:\$store\NonPackaged" -ErrorAction SilentlyContinue).Value); service: $((Get-Service lfsvc -ErrorAction SilentlyContinue).Status) $((Get-Service lfsvc -ErrorAction SilentlyContinue).StartType)" }
function asks($what) {
    "--- $what"; state; $t = Get-Date; "    may I: $(await ($G::RequestAccessAsync()) $S 6000) after $([int]((Get-Date) - $t).TotalMilliseconds) ms"; shot ($what -replace '\W+', '-')
    $g = New-Object $G.FullName -ErrorAction SilentlyContinue; if (-not $g) { $g = [Activator]::CreateInstance($G) }; "    status: $($g.LocationStatus)"; $t = Get-Date; $p = await ($g.GetGeopositionAsync()) $P; $c = $p.Coordinate
    if ($c) { "    a place after $([int]((Get-Date) - $t).TotalMilliseconds) ms: rounded to $([Math]::Round($c.Point.Position.Latitude, 0)), $([Math]::Round($c.Point.Position.Longitude, 0)), good to $([int]$c.Accuracy) m, from $($c.PositionSource), altitude '$($c.Altitude)', heading '$($c.Heading)', speed '$($c.Speed)', at $($c.Timestamp)" } else { "    $p" }; "    status: $($g.LocationStatus)"
}
function put($machine, $user, $desktop) { foreach ($x in @('HKLM:', $machine, ''), @('HKCU:', $user, ''), @('HKCU:', $desktop, '\NonPackaged')) { New-Item "$($x[0])\$store$($x[2])" -Force -ErrorAction SilentlyContinue | Out-Null; Set-ItemProperty "$($x[0])\$store$($x[2])" Value $x[1] } }
asks 'as it is'
Set-Service lfsvc -StartupType Manual -ErrorAction SilentlyContinue; Start-Service lfsvc -ErrorAction SilentlyContinue; asks 'with its service'
put 'Allow' 'Allow' 'Allow'; Restart-Service lfsvc -ErrorAction SilentlyContinue; Start-Sleep 2; asks 'all on'
put 'Allow' 'Allow' 'Deny'; Start-Sleep 1; asks 'not for desktop programs'
put 'Allow' 'Deny' 'Allow'; Start-Sleep 1; asks 'not for the user'
put 'Deny' 'Allow' 'Allow'; Restart-Service lfsvc -ErrorAction SilentlyContinue; Start-Sleep 2; asks 'not on this machine'
Get-ChildItem "HKCU:\$store\NonPackaged" -ErrorAction SilentlyContinue | ForEach-Object { "    noted: $($_.PSChildName) $(($_.Property | ForEach-Object { $_ }) -join ',')" }
exit 0
