# Whether a website of a company gets a ticket of Kerberos from us, typed and by itself: Windows gets to know a realm without being in a domain (ksetup), and the browser runs with the tickets of anna (as runas /netonly does). curl of Windows and Edge beside it.
mkdir out -Force | Out-Null
Add-Type -AssemblyName System.Drawing, System.Windows.Forms
Add-Type -Path .github\probe\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms
Add-Type @'
using System; using System.ComponentModel; using System.Runtime.InteropServices;
public static class As {
  [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)] struct Start { public int size; public string a, desktop, title; public int x, y, w, h, cx, cy, fill, flags; public short show, more; public IntPtr b, i, o, e; }
  [StructLayout(LayoutKind.Sequential)] struct Made { public IntPtr process, thread; public int id, tid; }
  [DllImport("advapi32", CharSet = CharSet.Unicode, SetLastError = true)] static extern bool CreateProcessWithLogonW(string user, string domain, string password, int how, string program, string line, int flags, IntPtr env, string folder, ref Start s, out Made m);
  [DllImport("kernel32")] static extern uint WaitForSingleObject(IntPtr h, uint ms);
  /// Runs a program here, whose word to others is that of this user: LOGON_NETCREDENTIALS_ONLY.
  public static string Run(string user, string password, string line, int ms) { var s = new Start(); s.size = Marshal.SizeOf(typeof(Start)); Made m; if (!CreateProcessWithLogonW(user, null, password, 2, null, line, 0, IntPtr.Zero, Environment.CurrentDirectory, ref s, out m)) return new Win32Exception(Marshal.GetLastWin32Error()).Message; if (ms > 0) WaitForSingleObject(m.process, (uint)ms); return "runs"; }
}
'@
[Environment]::CurrentDirectory = "$PWD"; [Hands]::Sharp(); $n = 0; $pw = 'Secret-12345'
function shot($name) { $script:n++; [Hands]::Shot("$PWD\out\$('{0:00}' -f $script:n)-$name.png") }
function hands { [Hands]::Do(@($args | ForEach-Object { $_ })) }
$zip = Get-ChildItem next -Recurse -Filter hemoglobin-windows-x86_64.zip -ErrorAction SilentlyContinue | Select-Object -First 1; if ($zip) { & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName hemo.exe; "ours: $(& .\hemo.exe --version), $((Get-CimInstance Win32_OperatingSystem).Caption)" }
"`r`n127.0.0.1 krb.corp.test`r`n127.0.0.1 kdc.corp.test`r`n" | Add-Content "$env:SystemRoot\System32\drivers\etc\hosts"
$built = & dotnet build .github\probe\firm.csproj -c Release -o firm --nologo -v q 2>&1 | Select-Object -Last 3; if (-not (Test-Path firm\firm.exe)) { "not built: $built" }
Start-Process .\firm\firm.exe "out\firm.txt $pw" -WindowStyle Hidden -RedirectStandardError out\firm-errors.txt -RedirectStandardOutput out\firm-says.txt
foreach ($i in 1..60) { if (Test-Path out\firm.txt) { break }; Start-Sleep 1 }; "the firm: $(if (Test-Path out\firm.txt) { Get-Content out\firm.txt -Raw } else { "$(Get-Content out\firm-errors.txt -Raw)" })"
ksetup /addkdc CORP.TEST kdc.corp.test | Out-Null; ksetup /setrealmflags CORP.TEST tcpsupported | Out-Null; ksetup | ForEach-Object { "  $_" }
function mark { $script:a = @(Get-Content out\firm.txt).Count }
function tell { Start-Sleep -Milliseconds 400; Get-Content out\firm.txt | Select-Object -Skip $script:a | Select-Object -First 24 | ForEach-Object { "      $_" } }
$url = 'http://krb.corp.test:8090'
'=== curl of Windows'
mark; "  a typed name: $(curl.exe -s -m 30 --negotiate -u "anna@CORP.TEST:$pw" -o NUL -w '%{http_code}' $url/)"; tell
# On 2022 the service of Windows for signing in (lsass) ends as soon as a program begins with tickets from this KDC, also with curl, and the whole computer with it: there only a typed name.
$tickets = (Get-CimInstance Win32_OperatingSystem).Caption -notmatch '2022'
if ($tickets) { Set-Content out\as.cmd "curl.exe -s -m 30 --negotiate -u : -o NUL -w %%{http_code} $url/as > out\as.txt 2>&1`r`nklist > out\klist.txt" -Encoding ascii
mark; "  with her tickets: $([As]::Run('anna@CORP.TEST', $pw, "cmd /c out\as.cmd", 40000)) $(Get-Content out\as.txt -Raw)"; tell; Get-Content out\klist.txt | Where-Object { $_ -match '#|Server|Cached|KerbTicket' } | ForEach-Object { "      $_" } }
if ($zip) {
  function gone { Get-Process hemo -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 1; [Hands].GetField('last', 'NonPublic,Static').SetValue($null, [IntPtr]::Zero) }
  function go($url) { hands key ctrl+l wait 300 text $url key enter wait 2500 }
  '=== ours, a typed name'
  mark; Start-Process .\hemo.exe "$url/"; Start-Sleep 4; [Hands]::Restore(); hands wait 500; "  it asks: $([Hands]::Title())"; shot 'asks'; hands type 'anna@CORP.TEST' key tab type $pw key enter wait 4000; "  after that: $([Hands]::Title())"; tell; shot 'typed'
  mark; go "$url/again"; "  another page: $([Hands]::Title())"; tell
  mark; hands key enter wait 2500; hands key tab wait 100 key enter wait 2500; "  a form: $([Hands]::Title())"; tell; shot 'form'; gone
  if ($tickets) { '=== ours, with her tickets, in the intranet by the lists of Windows'
  $M = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Internet Settings\ZoneMap\Domains\corp.test\krb'; New-Item $M -Force | Out-Null; Set-ItemProperty $M http 1 -Type DWord
  mark; $line = "`"$PWD\hemo.exe`" $url/"; $r = [As]::Run('anna@CORP.TEST', $pw, $line, 0); "  $r"; Start-Sleep 5; [Hands]::Restore(); hands wait 500; "  $([Hands]::Title())"; tell; shot 'tickets'
  mark; go "$url/more"; "  another page: $([Hands]::Title())"; tell; gone
  Remove-Item $M -Recurse; mark; $r = [As]::Run('anna@CORP.TEST', $pw, $line, 0); "  not in the lists: $r"; Start-Sleep 5; [Hands]::Restore(); hands wait 500; "  $([Hands]::Title())"; tell; gone }
}
"errors of the firm: $((Get-Content out\firm-errors.txt -Raw) -replace '(?s)^(.{0,1500}).*', '$1')"
Get-Process firm, hemo -ErrorAction SilentlyContinue | Stop-Process -Force
exit 0
