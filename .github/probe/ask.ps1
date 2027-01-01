# What Windows' own input methods do in ours and in Chrome: site.html (from exp/tmp/apps-ime) has a chat, a search, a form, a text and an editor, and tells serve.py what each key made of them. ONLY=ko|vi|ja|zh: the language, which Windows fetches first (some minutes); 'ko spy': only what Windows tells a window, 'ko ours': not Chrome.
$env:ONLY = 'ko ours'
$ErrorActionPreference = 'Continue'; mkdir out -Force | Out-Null; $ProgressPreference = 'SilentlyContinue'; $lang, $which = "$env:ONLY" -split ' '; if (-not $lang) { $lang = 'ko' }
Add-Type -AssemblyName System.Drawing, System.Windows.Forms; Add-Type -Path .github\probe\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms; [Hands]::Sharp(); $n = 0; function shot($what) { $script:n++; [Hands]::Shot("$PWD\out\$('{0:00}' -f $script:n)-$what.png") }
Add-Type @'
using System; using System.Runtime.InteropServices; using System.Text;
public static class T {
  [DllImport("user32")] static extern bool SetCursorPos(int x, int y); [DllImport("user32")] static extern void mouse_event(uint f, int x, int y, uint d, UIntPtr e);
  public static void Move(int x, int y) { SetCursorPos(x - 3, y); mouse_event(1, 0, 0, 0, UIntPtr.Zero); System.Threading.Thread.Sleep(30); SetCursorPos(x, y); mouse_event(1, 0, 0, 0, UIntPtr.Zero); System.Threading.Thread.Sleep(60); }
  public static void Tap(int x, int y) { Move(x, y); mouse_event(2, 0, 0, 0, UIntPtr.Zero); System.Threading.Thread.Sleep(40); mouse_event(4, 0, 0, 0, UIntPtr.Zero); System.Threading.Thread.Sleep(200); }
  [ComImport, Guid("71C6E74C-0F28-11D8-A82A-00065B84435C"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)] interface IProfiles { [PreserveSig] int Activate(uint type, ushort language, ref Guid method, ref Guid profile, IntPtr layout, uint how); [PreserveSig] int B(); [PreserveSig] int C(); [PreserveSig] int D(); [PreserveSig] int E(); [PreserveSig] int F(); [PreserveSig] int G(); [PreserveSig] int Active(ref Guid category, [Out, MarshalAs(UnmanagedType.LPArray, SizeConst = 128)] byte[] profile); }
  [ComImport, Guid("33C53A50-F456-4884-B049-85FD643ECFED")] class Profiles { }
  /// Turns a method on for the whole session, as Win+Space does.
  public static string On(ushort language, string method, string profile) { Guid m = new Guid(method), p = new Guid(profile); return "0x" + ((IProfiles)new Profiles()).Activate(1, language, ref m, ref p, IntPtr.Zero, 0x20000000 | 4 | 1).ToString("x"); }
  public static string Now() { var b = new byte[128]; var kind = new Guid("34745C63-B2F0-4784-8B67-5E12C8701A31"); int r = ((IProfiles)new Profiles()).Active(ref kind, b); var g = new byte[16]; Array.Copy(b, 8, g, 0, 16); return "0x" + r.ToString("x") + " kind " + BitConverter.ToInt32(b, 0) + ", language " + BitConverter.ToUInt16(b, 4).ToString("x4") + ", " + new Guid(g); }
}
'@
"$((Get-CimInstance Win32_OperatingSystem).Caption) $([Environment]::OSVersion.Version), languages: $((Get-WinUserLanguageList | ForEach-Object { "$($_.LanguageTag) ($($_.InputMethodTips -join ' '))" }) -join ', ')"
$zip = Get-ChildItem next -Recurse -Filter hemoglobin-windows-x86_64.zip | Select-Object -First 1; & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName hemo.exe; .\hemo.exe --version
$tag, $code, $method, $profile = @{ ko = 'ko-KR', 0x412, '{A028AE76-01B1-46C2-99C4-ACD9858AE02F}', '{B5FE1F02-D5F2-4445-9C03-C568F23C99A1}'; ja = 'ja-JP', 0x411, '{03B5835F-F03C-411B-9CE2-AA23E1171E36}', '{A76C93D9-5523-4E90-AAFA-4DB112F9AC76}'; zh = 'zh-CN', 0x804, '{81D4E9C9-1D3B-41BC-9E6C-4B40BF79E35E}', '{FA550B04-5AD7-411F-A5AC-CA038EC515D7}'; vi = 'vi-VN', 0x42A, '{C2CB2CF0-AF47-413E-9780-8BC3A3C16068}', '{5FB02EC5-0A77-4684-B4FA-DEF8A2195628}' }[$lang]
$c = [Diagnostics.Stopwatch]::StartNew(); $cap = Get-WindowsCapability -Online -Name "Language.Basic~~~$tag~0.0.1.0"; "Language.Basic for ${tag}: $($cap.State)"
if ("$($cap.State)" -ne 'Installed') { try { $r = Add-WindowsCapability -Online -Name $cap.Name -ErrorAction Stop; "  fetched after $([int]$c.Elapsed.TotalSeconds) s, restart needed: $($r.RestartNeeded)" } catch { "  not fetched: $_" } }
"what there is: $((Get-ChildItem "$env:SystemRoot\System32\IME" -ErrorAction SilentlyContinue | ForEach-Object { "$($_.Name) $(@(Get-ChildItem $_.FullName -Recurse -File -ErrorAction SilentlyContinue).Count)" }) -join ', '); $(Test-Path "HKLM:\SOFTWARE\Microsoft\CTF\TIP\$method")"
$list = New-WinUserLanguageList $tag; "its list: $($list[0].InputMethodTips -join ' ')"; if (-not ($list[0].InputMethodTips -match [regex]::Escape($method))) { $list[0].InputMethodTips.Add("$('{0:X4}' -f $code):$method$profile") }; $list.Add('en-US'); Set-WinUserLanguageList $list -Force; Start-Sleep 2
"the user's: $((Get-WinUserLanguageList | ForEach-Object { "$($_.LanguageTag) ($($_.InputMethodTips -join ' '))" }) -join ', ')"
if (-not (Get-Process ctfmon -ErrorAction SilentlyContinue)) { Start-Process "$env:SystemRoot\System32\ctfmon.exe"; Start-Sleep 2 }; "ctfmon runs: $(@(Get-Process ctfmon -ErrorAction SilentlyContinue).Count), now: $([T]::Now())"
$log = "$PWD\out\said.txt"; '' | Set-Content $log; $server = Start-Process python ".github\probe\serve.py `"$log`"" -PassThru -WindowStyle Hidden; foreach ($i in 1..80) { & "$env:SystemRoot\System32\curl.exe" -s -o NUL http://127.0.0.1:8765/there; if ($LASTEXITCODE -eq 0) { break }; Start-Sleep -Milliseconds 500 }
function said($who, $what) { $all = @(Get-Content $log -Encoding UTF8); for ($i = $all.Count - 2; $i -ge 0; $i--) { if ($all[$i] -eq "### /$who-$what") { return $all[$i + 1] } } }
$rows = @{ ko = @('chat', 'g k', 'enter'), @('chat', 'g k s r m f', 'enter'), @('find', 'g k s r m f', 'enter'), @('name', 'g k', 'enter'), @('chat', 'g k s r m f', 'space enter'), @('mail', 'g k', 'enter g k'), @('note', 'g k', 'enter g k'), @('chat', 'g k s', 'backspace backspace enter'), @('mail', 'g k', 'left home'), @('chat', 'g k', 'tab')
  vi = @('chat', 'v i e e t j', 'enter'), @('find', 'v i e e t j', 'enter'), @('name', 'v i e e t j', 'enter'), @('mail', 'v i e e t j', 'enter v'), @('chat', 'v i e e t j', 'space enter')
  ja = @('chat', 'n i h o n g o', 'enter enter'), @('chat', 'n i h o n g o', 'space enter enter'), @('find', 'n i h o n g o', 'space enter enter'), @('mail', 'n i h o n g o', 'space enter enter')
  zh = @('chat', 'n i h a o', 'enter enter'), @('chat', 'n i h a o', 'space enter'), @('find', 'n i h a o', 'space enter'), @('mail', 'n i h a o', 'space enter') }[$lang]
$text = [Text.Encoding]::UTF8; [Console]::OutputEncoding = $text
foreach ($who in 'ours', 'chrome') { if ($which -and "$which" -notmatch $who) { continue }; $url = "http://127.0.0.1:8765/site.html?who=$who"; "=== $who"
  if ($who -eq 'ours') { $was = $env:LOCALAPPDATA; $env:LOCALAPPDATA = "$PWD\d"; mkdir d -Force | Out-Null; Start-Process .\hemo.exe $url; $env:LOCALAPPDATA = $was } else { Start-Process "$env:ProgramFiles\Google\Chrome\Application\chrome.exe" "--user-data-dir=$env:TEMP\ime-chrome", '--no-first-run', '--no-default-browser-check', '--window-position=0,0', '--window-size=1300,900', $url }
  Start-Sleep 8; $s = [Windows.Forms.Screen]::PrimaryScreen.Bounds; $p = $null; foreach ($i in 0..5) { [T]::Move([int]($s.Width / 2) + $i * 7, [int]($s.Height / 2) + $i * 5); Start-Sleep -Milliseconds 400; $p = said $who 'places'; if ($p) { break } }; "in front: $([Hands]::Front()); places: $p"; if (-not $p) { shot "$who-no-places"; continue }; $p = $p | ConvertFrom-Json
  # Ours tells no page where its window is: the page lies at the right and the lower edge of that.
  if ($who -eq 'ours') { $r = [Hands]::Place(); $p.dx = $r.Right - $p.w; $p.dy = $r.Bottom - $p.h; "  the window: $r, the page from $($p.dx),$($p.dy)" }
  function tap($id) { [T]::Tap($p.dx + $p.$id[0], $p.dy + $p.$id[1]) }
  tap 'chat'; "  the method: $([T]::On($code, $method, $profile)), now $([T]::Now())"; Start-Sleep 1
  if ($lang -eq 'ko') { [Hands]::Do(@('key', '#15')) }; if ($lang -eq 'ja') { [Hands]::Do(@('key', '#F2')) }; Start-Sleep -Milliseconds 500; shot "$who-method"
  $k = 0; foreach ($row in $rows) { $k++; $id, $keys, $then = $row; tap 'reset'; tap $id; Start-Sleep -Milliseconds 250; foreach ($key in $keys -split ' ') { [Hands]::Do(@('key', $key, 'wait', 130)) }; Start-Sleep -Milliseconds 200; shot "$who-$k-typed"; "  [$k] $id, $keys"; "      typed:     $(said $who 'now')"
    foreach ($key in $then -split ' ') { [Hands]::Do(@('key', $key, 'wait', 400)); "      $($key.PadRight(10)) $(said $who 'now')" }; shot "$who-$k-end" }
  Get-Process hemo, chrome -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 2 }
# What Windows tells a window meanwhile, one after the other: spy.c.
$vs = & "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe" -latest -products * -property installationPath
cmd /c "`"$vs\VC\Auxiliary\Build\$(if ($env:PROCESSOR_ARCHITECTURE -eq 'ARM64') { 'vcvarsarm64' } else { 'vcvars64' }).bat`" >nul && cl /nologo /O2 .\.github\probe\spy.c /Fespy.exe /link /SUBSYSTEM:WINDOWS /ENTRY:mainCRTStartup" | Select-String 'error|warning'
$spy = Start-Process .\spy.exe "$PWD\out\spy.txt" -PassThru; Start-Sleep 2; [T]::Tap(400, 300); $null = [T]::On($code, $method, $profile); Start-Sleep 1; if ($lang -eq 'ko') { [Hands]::Do(@('key', '#15')) }; if ($lang -eq 'ja') { [Hands]::Do(@('key', '#F2')) }; Start-Sleep -Milliseconds 500
"=== what a window hears; in front: $([Hands]::Front())"; foreach ($row in $rows) { [Hands]::Do(@('key', 'f9', 'wait', 200)); foreach ($key in "$($row[1]) $($row[2])" -split ' ') { [Hands]::Do(@('key', $key, 'wait', 150)) } }; [Hands]::Do(@('key', 'f9', 'wait', 300)); shot 'spy'; Stop-Process $spy -Force; Get-Content out\spy.txt -Encoding UTF8
Stop-Process $server -Force; exit 0
