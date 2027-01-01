# WHAT AN INPUT METHOD OF WINDOWS WRITES RIGHT AFTER CTRL+L, while the page is still asked whether it wants that key: does the address get it, all of it, and the page nothing? The page takes 0 to 1500 ms, and the search goes to waits.py, which says what it was asked for.
$env:ONLY = 'ko old next plain'
# ONLY='ko|ja|zh|vi [next] [old] [plain]': the language, which Windows fetches first, and the builds; plain: no field of the page has the keyboard, as on most pages. ONLY='emoji ...': the panel of Win+. instead.
$ErrorActionPreference = 'Continue'; mkdir out -Force | Out-Null; $ProgressPreference = 'SilentlyContinue'; $words = @("$env:ONLY" -split ' ' | Where-Object { $_ }); $lang = $words[0]; $mine = @($words | Where-Object { $_ -in 'next', 'old' }); if (-not $mine) { $mine = 'old', 'next' }
Add-Type -AssemblyName System.Drawing, System.Windows.Forms; Add-Type -Path .github\probe\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms; [Hands]::Sharp(); $shots = 0; function shot($what) { $script:shots++; [Hands]::Shot("$PWD\out\$('{0:00}' -f $script:shots)-$what.png") }; function hands { [Hands]::Do(@($args | ForEach-Object { $_ })) }
[Console]::OutputEncoding = [Text.Encoding]::UTF8
Add-Type @'
using System; using System.Runtime.InteropServices; using System.Text;
public static class T {
  [DllImport("user32", CharSet = CharSet.Unicode)] static extern IntPtr FindWindowW(string kind, string title); [DllImport("user32")] static extern bool ShowWindow(IntPtr w, int how);
  public static void Hide() { foreach (var k in new[] { "CASCADIA_HOSTING_WINDOW_CLASS", "ConsoleWindowClass" }) { var w = FindWindowW(k, null); if (w != IntPtr.Zero) ShowWindow(w, 6); } }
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
"$((Get-CimInstance Win32_OperatingSystem).Caption) $([Environment]::OSVersion.Version)"
$tag, $code, $method, $profile = @{ ko = 'ko-KR', 0x412, '{A028AE76-01B1-46C2-99C4-ACD9858AE02F}', '{B5FE1F02-D5F2-4445-9C03-C568F23C99A1}'; ja = 'ja-JP', 0x411, '{03B5835F-F03C-411B-9CE2-AA23E1171E36}', '{A76C93D9-5523-4E90-AAFA-4DB112F9AC76}'; zh = 'zh-CN', 0x804, '{81D4E9C9-1D3B-41BC-9E6C-4B40BF79E35E}', '{FA550B04-5AD7-411F-A5AC-CA038EC515D7}'; vi = 'vi-VN', 0x42A, '{C2CB2CF0-AF47-413E-9780-8BC3A3C16068}', '{5FB02EC5-0A77-4684-B4FA-DEF8A2195628}' }[$lang]
if ($lang -ne 'emoji') {
$c = [Diagnostics.Stopwatch]::StartNew(); $cap = Get-WindowsCapability -Online -Name "Language.Basic~~~$tag~0.0.1.0"; "Language.Basic for ${tag}: $($cap.State)"
if ("$($cap.State)" -ne 'Installed') { try { $r = Add-WindowsCapability -Online -Name $cap.Name -ErrorAction Stop; "  fetched after $([int]$c.Elapsed.TotalSeconds) s, restart needed: $($r.RestartNeeded)" } catch { "  not fetched: $_" } }
"what there is: $((Get-ChildItem "$env:SystemRoot\System32\IME" -ErrorAction SilentlyContinue | ForEach-Object { "$($_.Name) $(@(Get-ChildItem $_.FullName -Recurse -File -ErrorAction SilentlyContinue).Count)" }) -join ', '); $(Test-Path "HKLM:\SOFTWARE\Microsoft\CTF\TIP\$method")"
$list = New-WinUserLanguageList $tag; "its list: $($list[0].InputMethodTips -join ' ')"; if (-not ($list[0].InputMethodTips -match [regex]::Escape($method))) { $list[0].InputMethodTips.Add("$('{0:X4}' -f $code):$method$profile") }; $list.Add('en-US'); Set-WinUserLanguageList $list -Force; Start-Sleep 2
"the user's: $((Get-WinUserLanguageList | ForEach-Object { "$($_.LanguageTag) ($($_.InputMethodTips -join ' '))" }) -join ', ')"
if (-not (Get-Process ctfmon -ErrorAction SilentlyContinue)) { Start-Process "$env:SystemRoot\System32\ctfmon.exe"; Start-Sleep 2 }; "ctfmon runs: $(@(Get-Process ctfmon -ErrorAction SilentlyContinue).Count), now: $([T]::Now())"
}
$asks = @(Get-Process WWAHost, CloudExperienceHost*, UserOOBEBroker -ErrorAction SilentlyContinue); if ($asks) { $asks | Stop-Process -Force; Start-Sleep 4; [System.Windows.Forms.SendKeys]::SendWait('{ESC}'); Start-Sleep 1 }
$server = Start-Process python '-u .github\probe\waits.py' -PassThru -WindowStyle Hidden; Start-Sleep 2; $at = 'http://127.0.0.1:8765'; $web = New-Object Net.WebClient; $web.Encoding = [Text.Encoding]::UTF8; if ($words -contains 'plain') { $null = $web.DownloadString("$at/field?0"); 'the page has no field' }
# Keys, those that finish the word, and nothing more: what comes of them is the same for every kind of wait, or something got lost.
$rows = @{ ko = @('g k s r m f', ''), @('d k s s u d', ''); ja = @('n i h o n g o', 'enter'), @('n i h o n g o', 'space enter'); zh = @('n i h a o', 'space'), @('m i f a n', 'space'); vi = @('v i e e t j', ''), @('c h a f o', ''); emoji = @() }[$lang]
function since($n) { @($web.DownloadString("$at/since?$n") -split "`n" | Where-Object { $_ }) }
foreach ($who in $mine) { $zip = Get-ChildItem $who -Recurse -Filter hemoglobin-windows-x86_64.zip -ErrorAction SilentlyContinue | Select-Object -First 1; if (-not $zip) { "no $who"; continue }; mkdir "p-$who" -Force | Out-Null; & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName -C "p-$who"; $exe = ".\p-$who\hemo.exe"
  $was = $env:LOCALAPPDATA; $env:LOCALAPPDATA = "$PWD\d-$who"; $own = "$env:LOCALAPPDATA\Hemoglobin\Profiles\default"; mkdir $own -Force | Out-Null; [IO.File]::WriteAllText("$own\search", "$at/search?q=%s`n"); "=== ${who}: $(& $exe --version)"
  Start-Process $exe "$at/first"; $env:LOCALAPPDATA = $was; Start-Sleep 8; [T]::Hide(); Start-Sleep 1; [Hands]::Restore(); hands click 300 120 wait 500
  if ($lang -ne 'emoji') { "  the method: $([T]::On($code, $method, $profile)), now $([T]::Now())"; Start-Sleep 1; if ($words -contains 'plain') { hands key ctrl+l wait 1800 }; if ($lang -eq 'ko') { hands key '#15' }; if ($lang -eq 'ja') { hands key '#F2' }; Start-Sleep -Milliseconds 500; shot "$who-method"; if ($words -contains 'plain') { hands key escape wait 300 key escape wait 300 } }
  # How long the page takes, the pause behind Ctrl+L, the time for each key, and whether Enter comes at once as well.
  foreach ($kind in @(0, 1500, 130, ''), @(0, 0, 20, ''), @(0, 0, 60, ''), @(0, 0, 130, ''), @(600, 0, 40, ''), @(600, 0, 130, ''), @(600, 300, 130, ''), @(1500, 0, 130, ''), @(1500, 0, 60, 'quick'), @(300, 0, 60, 'quick')) { $busy, $pause, $each, $quick = $kind; if (-not $rows) { break }; $null = $web.DownloadString("$at/busy?$busy"); hands key escape wait 200 key f5 wait 900
    $r = 0; foreach ($row in $rows) { $r++; $keys, $then = $row; $all = @(); foreach ($i in 1..4) { $n = [int]$web.DownloadString("$at/count")
        try { hands key escape wait 100 click 300 120 wait 250 key ctrl+l; if ($pause) { hands wait $pause }; foreach ($k in $keys -split ' ') { hands key $k wait $each }
          if (-not $quick) { $left = $busy + 500 - $pause; if ($left -gt 0) { hands wait $left } }; if ($i -eq 1) { shot "$who-$busy-$pause-$each-$r" }
          foreach ($k in @("$then enter" -split ' ' | Where-Object { $_ })) { hands key $k wait $(if ($quick) { 60 } else { 300 }) } } catch { $all += "$($_.Exception.InnerException.Message)"; continue }
        foreach ($t in 1..60) { if ((since $n) -match '^/search') { break }; Start-Sleep -Milliseconds 50 }; Start-Sleep -Milliseconds 400; $all += (since $n | ForEach-Object { $_ -replace '^/search\?q=', '' }) -join ' ' }
      "  the page takes $busy ms, $pause ms behind Ctrl+L, $each for each key$(if ($quick) { ', Enter at once' }): [$keys $then] $(($all | Group-Object | Sort-Object Count -Descending | ForEach-Object { "$($_.Count) x '$($_.Name)'" }) -join ', ')" } }
  if ($lang -eq 'emoji') { foreach ($busy in 0, 6000) { $null = $web.DownloadString("$at/busy?$busy"); hands key escape wait 200 key f5 wait 900; foreach ($i in 1..3) { $n = [int]$web.DownloadString("$at/count"); [T]::Hide(); [Hands]::Restore()
      try { hands key escape wait 100 click 300 120 wait 250 key ctrl+l wait $(if ($busy) { 200 } else { 700 }) key 'win+.' wait 3000; shot "$who-panel-$busy-$i"; hands key enter wait 700; shot "$who-picked-$busy-$i"; $early = (since $n) -join ' '; if ($busy) { hands wait 3500 }; shot "$who-there-$busy-$i"; hands click 800 58 wait 400; shot "$who-then-$busy-$i"; hands key enter wait 900 } catch { "  $($_.Exception.InnerException.Message)"; continue }
      "  the page takes $busy ms, Win+. and Enter, ${i}: by then '$early', in the end '$((since $n) -join ' ')'" } } }
  Get-Process hemo -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 2 }
Stop-Process $server -Force -ErrorAction SilentlyContinue; exit 0
