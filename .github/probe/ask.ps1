# What people paste out of Word and Excel: what a page gets to read, and what stands in its editor afterwards, in Chrome, Edge and ours (next/).
$env:ONLY = 'Chrome|Edge'
mkdir out -Force | Out-Null
Add-Type -AssemblyName System.Drawing, System.Windows.Forms
Add-Type -Path .github\probe\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms
Add-Type @"
using System; using System.Runtime.InteropServices;
public static class L {
  [DllImport("user32", CharSet = CharSet.Unicode)] public static extern IntPtr FindWindowW(string k, string t); [DllImport("user32")] static extern bool SetForegroundWindow(IntPtr w); [DllImport("user32")] static extern bool ShowWindow(IntPtr w, int how); [DllImport("user32")] static extern void keybd_event(byte k, byte s, uint f, IntPtr m);
  public static void Front(IntPtr w) { foreach (var k in new[] { "CASCADIA_HOSTING_WINDOW_CLASS", "ConsoleWindowClass" }) { var t = FindWindowW(k, null); if (t != IntPtr.Zero) ShowWindow(t, 6); } keybd_event(0x12, 0, 0, IntPtr.Zero); ShowWindow(w, 9); SetForegroundWindow(w); keybd_event(0x12, 0, 2, IntPtr.Zero); System.Threading.Thread.Sleep(600); }
}
"@
[Hands]::Sharp(); $n = 0
function shot($name) { $script:n++; [Hands]::Shot("$PWD\out\$('{0:00}' -f $script:n)-$name.png") }
$log = "$PWD\out\said.txt"; '' | Set-Content $log -Encoding utf8
$server = Start-Process python ".github\probe\serve.py `"$log`"" -PassThru -WindowStyle Hidden; Start-Sleep 2
function said { $script:from = if ($script:from) { $script:from } else { 0 }; $all = @(Get-Content $log -Encoding utf8); $all | Select-Object -Skip $from | ForEach-Object { "    $_" }; $script:from = $all.Count }
# As the programs of Office put it there: where the HTML begins and ends, and the part that was copied.
function described($name) {
    $html = [IO.File]::ReadAllText("$PWD\.github\probe\$name.html").Replace("`r`n", "`n").Replace("`n", "`r`n"); $u = [Text.Encoding]::UTF8
    $head = "Version:1.0`r`nStartHTML:{0:0000000000}`r`nEndHTML:{1:0000000000}`r`nStartFragment:{2:0000000000}`r`nEndFragment:{3:0000000000}`r`nSourceURL:file:///C:\Users\Ada\Documents\Mappe1.xlsx`r`n"
    $at = ($head -f 0, 0, 0, 0).Length; $a, $b = '<!--StartFragment-->', '<!--EndFragment-->'
    $from = $u.GetByteCount($html.Substring(0, $html.IndexOf($a) + $a.Length)); $to = $u.GetByteCount($html.Substring(0, $html.IndexOf($b)))
    $bytes = $u.GetBytes(($head -f $at, ($at + $u.GetByteCount($html)), ($at + $from), ($at + $to)) + $html + "`0"); , (New-Object IO.MemoryStream (, $bytes))
}
function copies($name, $text, $picture) {
    $d = New-Object System.Windows.Forms.DataObject; $d.SetData('HTML Format', (described $name)); $d.SetText($text, 'UnicodeText'); $d.SetText("{\rtf1\ansi $name}", 'Rtf')
    if ($picture) { $b = New-Object Drawing.Bitmap 120, 40; $g = [Drawing.Graphics]::FromImage($b); $g.Clear([Drawing.Color]::Yellow); $d.SetImage($b); $d.SetText($text.Replace("`t", ','), 'CommaSeparatedValue') }
    [System.Windows.Forms.Clipboard]::SetDataObject($d, $true, 10, 100)
}
$m, $w = "M$([char]0xE5)nad`tSumma`r`nMai & Juni`t1 234,50`r`n", "Gr$([char]0xFC)$([char]0xDF)e`r`nEin fettes und ein rotes Wort, ein Link.`r`n$([char]0xB7)`tPunkt eins`r`nZelle 1`tZelle 2`r`n"
$samples = @(@('excel', $m, $true), @('word', $w, $false), @('inline', "two words $([char]0x2013) here", $false))
$browsers = @(@('Chrome', 'C:\Program Files\Google\Chrome\Application\chrome.exe', 'Chrome_WidgetWin_1'), @('Edge', 'C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe', 'Chrome_WidgetWin_1'))
$zip = Get-ChildItem next -Recurse -Filter hemoglobin-windows-x86_64.zip -ErrorAction SilentlyContinue | Select-Object -First 1
if ($zip) { & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName hemo.exe; $browsers += , @('ours', "$PWD\hemo.exe", 'Hemoglobin') }
if ($env:ONLY) { $browsers = @($browsers | Where-Object { $_[0] -match $env:ONLY }) }
foreach ($b in $browsers) {
    "=== $($b[0]) $(if ($b[0] -eq 'ours') { & $b[1] --version } else { (Get-Item $b[1]).VersionInfo.ProductVersion })"
    $page = "http://127.0.0.1:8765/paste.html?$($b[0])"
    Start-Process $b[1] $(if ($b[0] -eq 'ours') { $page } else { "--user-data-dir=$env:TEMP\paste-$($b[0]) --no-first-run --no-default-browser-check --window-position=40,20 --window-size=900,680 $page" }); Start-Sleep 7
    [L]::Front([L]::FindWindowW($b[2], $null)); [Hands]::Do(@('click', '440', '600', 'wait', '500', 'click', '440', '600', 'wait', '300'))
    foreach ($s in $samples) {
        "--- $($s[0])"; copies @s
        [Hands]::Do(@('key', 'f8', 'wait', '200', 'key', 'ctrl+v', 'wait', '1000')); shot "$($b[0])-$($s[0])"; [Hands]::Do(@('key', 'f9', 'wait', '200', 'key', 'ctrl+v', 'wait', '700', 'key', 'f8', 'wait', '200', 'key', 'ctrl+shift+v', 'wait', '700')); said
    }
    if ($b[0] -eq 'ours') { Get-Process hemo -ErrorAction SilentlyContinue | Stop-Process -Force } else { Get-Process chrome, msedge -ErrorAction SilentlyContinue | Stop-Process -Force }; Start-Sleep 1
}
Stop-Process $server -Force
exit 0
