# Whether a Windows that is in no domain can be made to say that its network is the one of its company (NLM_NETWORK_CATEGORY_DOMAIN_AUTHENTICATED), so that what needs that can be tried.
mkdir out -Force | Out-Null
function nets($what) {
  "--- $what"
  Get-NetConnectionProfile -ErrorAction SilentlyContinue | ForEach-Object { "  profile: $($_.Name) | $($_.InterfaceAlias) | $($_.NetworkCategory) | $($_.IPv4Connectivity)" }
  try {
    $m = [Activator]::CreateInstance([Type]::GetTypeFromCLSID([Guid]'DCB00C01-570F-4A9B-8D69-199FDBA5723B'))
    foreach ($n in $m.GetNetworks(1)) { "  as programs hear it: $($n.GetName()) category $($n.GetCategory()) domain $($n.GetDomainType()) connected $($n.IsConnected)" }
  } catch { "  $_" }
  try { $r = Invoke-WebRequest https://api.github.com/zen -UseBasicParsing -TimeoutSec 8; "  the internet: $($r.StatusCode)" } catch { "  the internet: $($_.Exception.Message)" }
}
"=== $((Get-CimInstance Win32_OperatingSystem).Caption)"
Get-Service NlaSvc, netprofm, Dnscache | ForEach-Object { "$($_.Name) $($_.Status) $($_.StartType) needed by $(($_.DependentServices | ForEach-Object Name) -join ',')" }
nets 'as it is'
$P = 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\NetworkList\Profiles'
Get-ChildItem $P | ForEach-Object { $x = Get-ItemProperty $_.PSPath; "  $($x.ProfileName): Category $($x.Category) CategoryType $($x.CategoryType) Managed $($x.Managed) NameType $($x.NameType)" }
Get-ChildItem $P | ForEach-Object { Set-ItemProperty $_.PSPath Category 2 -Type DWord }
nets 'the registry says 2, nothing was started again'
foreach ($s in 'netprofm', 'NlaSvc') {
  $t = Get-Date; try { Restart-Service $s -Force -ErrorAction Stop; "$s started again in $([int]((Get-Date) - $t).TotalMilliseconds) ms" } catch { "$s`: $($_.Exception.Message)" }
  Start-Sleep 4; nets "after $s"
}
Get-ChildItem $P | ForEach-Object { $x = Get-ItemProperty $_.PSPath; "  $($x.ProfileName): Category $($x.Category) CategoryType $($x.CategoryType) Managed $($x.Managed)" }
try { Set-NetConnectionProfile -NetworkCategory DomainAuthenticated -ErrorAction Stop; 'set by its command' } catch { "its command: $($_.Exception.Message)" }
nets 'at the end'
exit 0
