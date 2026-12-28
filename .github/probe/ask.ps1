# Files in shared folders of a network, as people in offices have them: as S: and as \\NAME\team, opened by the Explorer, from the address bar, chosen for a page, dropped, and downloads that go there. In ours (next/) and in Chrome.
$env:ONLY = 'ours'
mkdir out -Force | Out-Null
Add-Type -AssemblyName System.Drawing, System.Windows.Forms, UIAutomationClient, UIAutomationTypes
Add-Type -Path .github\probe\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms
Add-Type @"
using System; using System.Runtime.InteropServices;
public static class L {
  [DllImport("user32", CharSet = CharSet.Unicode)] public static extern IntPtr FindWindowW(string k, string t); [DllImport("user32")] static extern bool SetForegroundWindow(IntPtr w); [DllImport("user32")] static extern bool ShowWindow(IntPtr w, int how); [DllImport("user32")] static extern void keybd_event(byte k, byte s, uint f, IntPtr m);
  public static void Front(IntPtr w) { foreach (var k in new[] { "CASCADIA_HOSTING_WINDOW_CLASS", "ConsoleWindowClass" }) { var t = FindWindowW(k, null); if (t != IntPtr.Zero) ShowWindow(t, 6); } keybd_event(0x12, 0, 0, IntPtr.Zero); ShowWindow(w, 9); SetForegroundWindow(w); keybd_event(0x12, 0, 2, IntPtr.Zero); System.Threading.Thread.Sleep(600); }
  [DllImport("user32")] static extern bool SetCursorPos(int x, int y); [DllImport("user32")] static extern void mouse_event(uint f, int x, int y, uint d, IntPtr m);
  public static void Go(int x, int y) { SetCursorPos(x, y); mouse_event(1, 1, 0, 0, IntPtr.Zero); System.Threading.Thread.Sleep(15); mouse_event(1, -1, 0, 0, IntPtr.Zero); System.Threading.Thread.Sleep(15); } public static void Button(uint f) { mouse_event(f, 0, 0, 0, IntPtr.Zero); System.Threading.Thread.Sleep(30); }
}
"@
[Hands]::Sharp(); $n = 0
function shot($name) { $script:n++; [Hands]::Shot("$PWD\out\$('{0:00}' -f $script:n)-$name.png") }
function hands { [Hands]::Do(@($args | ForEach-Object { $_ })) }
$log = "$PWD\out\said.txt"; '' | Set-Content $log -Encoding utf8
$server = Start-Process python ".github\probe\serve.py `"$log`"" -PassThru -WindowStyle Hidden; Start-Sleep 2
function said { Start-Sleep -Milliseconds 200; $script:from = if ($script:from) { $script:from } else { 0 }; $all = @(Get-Content $log -Encoding utf8 | Where-Object { $_ }); ($all | Select-Object -Skip $from) -join ' | '; $script:from = $all.Count }
$A = [System.Windows.Automation.AutomationElement]; $S = [System.Windows.Automation.TreeScope]; $any = [System.Windows.Automation.Condition]::TrueCondition
function ours { $A::RootElement.FindAll($S::Children, (New-Object System.Windows.Automation.PropertyCondition $A::ClassNameProperty, 'Hemoglobin')) }
function named($name) { foreach ($w in ours) { foreach ($e in $w.FindAll($S::Descendants, $any)) { if ($e.Current.Name -match $name) { $e } } } }
function press($e) { $e.GetCurrentPattern([System.Windows.Automation.InvokePattern]::Pattern).Invoke() }
$zip = Get-ChildItem next -Recurse -Filter hemoglobin-windows-x86_64.zip | Select-Object -First 1; & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName hemo.exe
$pc = $env:COMPUTERNAME; mkdir C:\share\sub, C:\share\dl -Force | Out-Null
$page = '<!doctype html><meta charset=utf-8><title>none</title><link rel=stylesheet href=a.css><script src=a.js></script><h1 id=h>Hallo</h1><img id=i src=bild.svg><a id=l href="sub/zwei ü.html">next</a><script>onload = () => document.title = `Seite ${getComputedStyle(h).color} ${i.naturalWidth} ${self.a}`</script>'
[IO.File]::WriteAllText('C:\share\seite.html', $page); [IO.File]::WriteAllText('C:\share\a.css', 'h1 { color: rgb(1, 2, 3) } a { position: absolute; left: 20px; top: 200px; font-size: 40px }'); [IO.File]::WriteAllText('C:\share\a.js', 'self.a = 7'); [IO.File]::WriteAllText('C:\share\bild.svg', '<svg xmlns="http://www.w3.org/2000/svg" width="55" height="20"><rect width="55" height="20" fill="red"/></svg>')
[IO.File]::WriteAllText("C:\share\sub\zwei $([char]0xFC).html", '<title>Zwei</title>'); [IO.File]::WriteAllText('C:\share\notiz.txt', 'eine Notiz')
[IO.File]::WriteAllText('C:\Users\Public\boese.html', "<!doctype html><title>none</title><img id=i src=`"file://$pc/team/bild.svg`"><a id=l style=`"position: absolute; left: 20px; top: 200px; font-size: 40px`" href=`"file://$pc/team/seite.html`">out</a><script>onload = () => document.title = `"Boese `" + i.naturalWidth</script>")
New-SmbShare -Name team -Path C:\share -FullAccess Everyone | Out-Null; net use S: "\\$pc\team" | Out-Null; "S: is there: $(Test-Path S:\seite.html), \\NAME: $(Test-Path "\\$pc\team\seite.html")"
function title { ([Hands]::Title()) -replace [regex]::Escape($pc), 'NAME' -replace $pc.ToLower(), 'name' }
if ($env:ONLY -ne 'ours') {
  '=== Chrome'
  $c = 'C:\Program Files\Google\Chrome\Application\chrome.exe'; Add-Type -Name T -Namespace W -MemberDefinition '[DllImport("user32", CharSet = CharSet.Unicode)] public static extern int GetWindowTextW(System.IntPtr w, System.Text.StringBuilder t, int n); [DllImport("user32")] public static extern System.IntPtr GetForegroundWindow();'
  function front { $t = New-Object Text.StringBuilder 400; $null = [W.T]::GetWindowTextW([W.T]::GetForegroundWindow(), $t, 400); "$t" -replace [regex]::Escape($pc), 'NAME' -replace $pc.ToLower(), 'name' }
  Start-Process $c '--no-first-run --no-default-browser-check --user-data-dir=C:\chrome-one about:blank'; Start-Sleep 8; [L]::Front([L]::FindWindowW('Chrome_WidgetWin_1', [NullString]::Value))
  foreach ($x in 'S:\seite.html', "\\$pc\team\seite.html", "\\$pc\team\", "file://$pc/team/seite.html", "`"\\$pc\team\seite.html`"", 'C:\Users\Public\boese.html') { hands key ctrl+t wait 900 text $x key enter wait 2500; "  $($x.Replace($pc, 'NAME')): $(front)"; shot chrome }
  Get-Process chrome -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 2
}
'=== ours: opened by the Explorer'
foreach ($x in 'C:\share\seite.html', 'S:\seite.html', "\\$pc\team\seite.html") { $t = Get-Date; Start-Process .\hemo.exe "--link `"$x`""; foreach ($k in 1..200) { Start-Sleep -Milliseconds 100; if ((title) -match '^Seite|^Can') { break } }; $ms = [int]((Get-Date) - $t).TotalMilliseconds; [L]::Front([L]::FindWindowW('Hemoglobin', [NullString]::Value)); "  $($x.Replace($pc, 'NAME')): $(title), after $ms ms"; shot opened; Start-Sleep 1 }
'=== from the address bar'
foreach ($x in 'S:\seite.html', 'S:\', "\\$pc\team\seite.html", "\\$pc\team\", "\\$pc\team\sub", "file://$pc/team/seite.html", "`"\\$pc\team\seite.html`"", 'C:\Users\Public\boese.html') { hands key ctrl+t wait 500 text $x key enter wait 2000; "  $($x.Replace($pc, 'NAME')): $(title)"; shot bar }
hands click 200 330 wait 2000; "  a link of that page there: $(title)"; shot link
hands key ctrl+t wait 500 text "\\$pc\team\seite.html" key enter wait 1500 click 200 330 wait 1500; "  a link beside it: $(title)"; hands key f5 wait 1500; "  loaded again: $(title)"; hands key alt+left wait 1500; "  back: $(title)"
"=== an agent, and a person at a command line"
"  open: $((& .\hemo.exe open "\\$pc\team\seite.html" 2>&1 | Out-String).Trim() -replace $pc, 'NAME')"; & .\hemo.exe "\\$pc\team\seite.html" 2>&1 | Out-Null; Start-Sleep 3; "  a person: $(title)"
'=== a server that does not answer'
[L]::Front([L]::FindWindowW('Hemoglobin', [NullString]::Value)); $t = Get-Date; hands key ctrl+t wait 500 text '\\10.255.255.1\team\seite.html' wait 100; $ms = [int]((Get-Date) - $t).TotalMilliseconds; $a = ours | Select-Object -First 1; $slow = 0
foreach ($k in 1..60) { $t2 = Get-Date; try { $null = $a.FindFirst($S::Children, $any) } catch {}; $x = [int]((Get-Date) - $t2).TotalMilliseconds; if ($x -lt 300) { break }; $slow += $x }; "  typed in $ms ms, then the window hung for $slow ms more"
shot slow; $t = Get-Date; hands key enter wait 1500; "  asked for: $(title)"; $t = Get-Date; hands key ctrl+t wait 400; "  another tab meanwhile: $(title), $([int]((Get-Date) - $t).TotalMilliseconds) ms"; shot meanwhile; hands key ctrl+w wait 400; foreach ($k in 1..40) { if ((title) -match '^Can|Hemoglobin$' -and (title) -notmatch 'New tab') { Start-Sleep 1 } else { break } }; "  and in the end: $(title)"; shot end
'=== chosen for a page'
hands key ctrl+t wait 500 text 'http://127.0.0.1:8765/shares.html' key enter wait 2000; $null = said
foreach ($x in 'S:\notiz.txt', "\\$pc\team\notiz.txt") { hands click 60 105 wait 2500; shot chooser; hands text $x key enter wait 2500; "  $($x.Replace($pc, 'NAME')): $((said) -replace $pc, 'NAME'), in front: $([Hands]::Front())"; shot chosen; hands key escape wait 500 }
'=== downloads that go there'
Get-Process hemo -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 2
foreach ($x in "\\$pc\team\dl", 'S:\dl') {
  Set-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\User Shell Folders' '{374DE290-123F-4565-9164-39C4925E467B}' $x -Type ExpandString
  Remove-Item C:\share\dl\* -Force -ErrorAction SilentlyContinue; Start-Process .\hemo.exe 'http://127.0.0.1:8765/shares.html'; Start-Sleep 5; $e = named '^Keep$' | Select-Object -First 1; if ($e) { try { press $e } catch { "  $_" } }; Start-Sleep 3; "  $($x.Replace($pc, 'NAME')): $((Get-ChildItem C:\share\dl | ForEach-Object { "$($_.Name) $($_.Length)" }) -join ', ')"; shot download
  Get-Process hemo -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 2
}
"=== dropped"; Start-Process .\hemo.exe 'http://127.0.0.1:8765/shares.html'; Start-Sleep 5; [L]::Front([L]::FindWindowW('Hemoglobin', [NullString]::Value)); $null = said
[Hands]::Drop(@("\\$pc\team\notiz.txt"), $null, 60, 105); Start-Sleep 2; "  on the field: $((said) -replace $pc, 'NAME')"; shot dropped
[Hands]::Drop(@("\\$pc\team\seite.html"), $null, 500, 500); Start-Sleep 2; "  on the page: $(title)"; shot dropped
Get-Process hemo -ErrorAction SilentlyContinue | Stop-Process -Force
Stop-Process $server -Force; net use S: /delete /y | Out-Null
exit 0
