# Opens the window of the hemo in this folder, uses it as a person does, and leaves pictures of the screen in out/.
param([string]$Only = '')
$ErrorActionPreference = 'Continue'
mkdir out, site -Force | Out-Null
Add-Type -AssemblyName System.Drawing, System.Windows.Forms
Add-Type -Path .github\probe\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms
[Hands]::Sharp(); [Hands]::WholeWindows()
@'
<!doctype html><html lang=en><title>Tasks</title><style>body { font: 16px system-ui; margin: 24px } p { margin: 6px 0 } .long { height: 3000px; background: linear-gradient(#fff, #9cf) }</style>
<h1 id=lock onclick="this.requestPointerLock()">Tasks</h1><form onsubmit="event.preventDefault(); done.textContent = n.value; n.value = ''"><input id=n aria-label=New> <button>Add</button> <b id=done></b></form>
<textarea id=t cols=40 rows=3></textarea> <button id=fill onclick="document.documentElement.requestFullscreen()">Fill the screen</button> <a id=link href="/second.html">A link</a> <a id=keep href="/second.html" download=second.txt>Keep it</a> <a id=mail href="mailto:me@example.com">Write</a> <input type=file id=pick multiple>
<p style="font-size: 32px">&#x1F600; Gr&uuml;&szlig;e, &#x65E5;&#x672C;&#x8A9E;</p>
<p><button id=sound onclick="const c = new AudioContext, o = c.createOscillator(); o.connect(c.destination); o.start(); o.stop(c.currentTime + 4); say('sound ' + c.state)">Sound</button> <a id=blank target=_blank href="/second.html">In a tab</a> <span id=zoom style="cursor: zoom-in">zoom</span> <span id=grab style="cursor: grab">grab</span> <span id=move style="cursor: move">move</span> <button id=tell onclick="Notification.requestPermission().then(x => { say('notifications ' + x); const n = new Notification('Bread', { body: 'It is ready' }); n.onclick = () => say('clicked it'); n.onshow = () => say('it shows'); n.onerror = () => say('it failed') })">Tell me</button></p><div class=long></div>
<script>
// The title of the window tells what the page has heard.
let last = [], told = 0
const say = text => { last.push(text); last = last.slice(-6); clearTimeout(told); told = setTimeout(() => { document.title = last.join(' | ') + ` [${n.value}] [${t.value.replace(/\n/g, '\u21A9')}] ${Math.round(scrollY)} ${innerWidth}x${innerHeight}@${devicePixelRatio}` }, 60) }
const mods = e => ['ctrl', 'alt', 'shift', 'meta'].filter(m => e[m + 'Key']).join('+')
for (const type of ['keydown', 'keyup', 'mousedown', 'mouseup', 'contextmenu', 'compositionstart', 'compositionend', 'paste', 'copy']) addEventListener(type, e => say(`${type} ${e.key ?? e.button ?? e.data ?? ''}${e.code ? '/' + e.code : ''} ${mods(e)}`.trim()), true)
addEventListener('wheel', e => say(`wheel ${e.deltaX},${e.deltaY} ${mods(e)}`.trim()))
addEventListener('paste', async e => {
  const file = e.clipboardData.files[0], picture = file && await createImageBitmap(file)
  say([...e.clipboardData.types].join(',') + (picture ? ` ${file.name} ${picture.width}x${picture.height}` : ` <${e.clipboardData.getData('text/html')}>`))
})
for (const type of ['pointerdown', 'pointerup', 'pointercancel']) addEventListener(type, e => e.pointerType === 'mouse' || say(`${type} ${e.pointerType} ${Math.round(e.clientX)},${Math.round(e.clientY)}`))
for (const type of ['dragenter', 'drop']) addEventListener(type, async e => { e.preventDefault(); say(`${type} ${[...e.dataTransfer.types]} ${e.dataTransfer.getData('text')}${(await Promise.all([...e.dataTransfer.files].map(async f => f.name + ':' + await f.text()))).join()}`) })
addEventListener('dragover', e => e.preventDefault())
pick.onchange = async () => say('picked ' + (await Promise.all([...pick.files].map(async f => f.name + ':' + (await f.text()).trim()))).join())
for (const type of ['scroll', 'resize', 'fullscreenchange', 'focus', 'blur']) addEventListener(type, () => say(type))
document.addEventListener('visibilitychange', () => say(document.visibilityState))
document.addEventListener('pointerlockchange', () => say(document.pointerLockElement ? 'held' : 'free'))
addEventListener('mousemove', e => { if (document.pointerLockElement) say(`${e.movementX},${e.movementY}`) })
// For the script that tries all this: F9 asks where everything is.
addEventListener('keydown', e => e.key === 'F9' && setTimeout(() => document.title = 'at ' + [...document.querySelectorAll('[id]')].map(e => { const r = e.getBoundingClientRect(); return `${e.id} ${Math.round(r.x + Math.min(r.width / 2, 40))} ${Math.round(r.y + r.height / 2)}` }).join(' '), 200))
</script>
'@ | Set-Content site\index.html -Encoding utf8
'<!doctype html><title>Second</title><h1>Second</h1>' | Set-Content site\second.html -Encoding utf8
$server = Start-Process python '-m http.server 8765 --bind 127.0.0.1 --directory site' -PassThru -WindowStyle Hidden
foreach ($i in 1..50) { try { $null = Invoke-WebRequest http://127.0.0.1:8765/ -UseBasicParsing; break } catch { Start-Sleep -Milliseconds 200 } }
$n = 0
function shot($name) { $script:n++; [Hands]::Shot("$PWD\out\$('{0:00}' -f $script:n)-$name.png") }
function title($what) { hands wait 400; "$what`: $([Hands]::Title() -replace ' \S+ Hemoglobin$')"; look $what }
function place { $r = [Hands]::Place(); "$($r.X) $($r.Y) $($r.Width) $($r.Height)" }
# Places count from the upper left of the window in front.
function hands { [Hands]::Do(@($args | ForEach-Object { $_ })) }
Add-Type @"
using System; using System.Collections.Generic; using System.Linq; using System.Runtime.InteropServices; using System.Text;
public static class M {
  [DllImport("kernel32")] static extern IntPtr OpenProcess(uint access, bool inherits, int id); [DllImport("kernel32")] static extern bool CloseHandle(IntPtr h);
  [StructLayout(LayoutKind.Sequential)] struct Info { public IntPtr at, whole; public uint rights; public ushort part, zero; public IntPtr size; public uint state, now, kind, more; }
  [DllImport("kernel32")] static extern IntPtr VirtualQueryEx(IntPtr p, IntPtr at, out Info i, IntPtr n);
  [DllImport("kernel32")] static extern bool ReadProcessMemory(IntPtr p, IntPtr at, byte[] into, IntPtr n, out IntPtr got);
  static string Say(byte[] b, int from, int n) { var s = new StringBuilder(); for (int i = from; i < from + n && i < b.Length; i++) s.Append(b[i] >= 32 && b[i] < 127 ? (char)b[i] : '.'); return s.ToString(); }
  class Piece { public long at, size, first; public int parts; }
  /// The largest reservations with private memory: MB, how many parts, and what stands at the beginning, in the middle and near the end.
  public static string Private(int id, int most) { var p = OpenProcess(0x400 | 0x10, false, id); var all = new Dictionary<long, Piece>(); Info i; long at = 0;
    while (VirtualQueryEx(p, (IntPtr)at, out i, (IntPtr)Marshal.SizeOf(typeof(Info))) != IntPtr.Zero) { if (i.kind == 0x20000 && i.state == 0x1000) { long k = (long)i.whole; Piece x; if (!all.TryGetValue(k, out x)) { x = new Piece { at = k, first = (long)i.at }; all[k] = x; } x.size += (long)i.size; x.parts++; } at = (long)i.at + (long)i.size; if (at <= 0) break; }
    var s = new StringBuilder(); foreach (var x in all.Values.OrderByDescending(y => y.size).Take(most)) { s.AppendFormat("        {0,7:0.0} MB in {1,3} at {2:X}:", x.size / 1048576.0, x.parts, x.at); foreach (var off in new long[] { 0, x.size / 4, x.size / 2, x.size * 3 / 4 }) { var b = new byte[48]; IntPtr got; bool ok = ReadProcessMemory(p, (IntPtr)(x.first + (off & ~4095L)), b, (IntPtr)48, out got); s.Append(" |" + (ok ? BitConverter.ToString(b, 0, 12).Replace("-", "") + " " + Say(b, 0, 48) : "?")); } s.AppendLine(); }
    CloseHandle(p); return s.ToString(); }
}
"@
$script:mem = @{}
function pages { Get-CimInstance Win32_Process -Filter "Name='hemo.exe'" | Where-Object { $_.CommandLine -match '--page' } | Sort-Object CreationDate }
# Only what became more than 5 MB larger since the last look is told of at length.
function look($when) { $o = @(); foreach ($q in (pages)) { $mb = [int]($q.PrivatePageCount / 1MB); $o += "$($q.ProcessId):$mb"; $was = $script:mem[[int]$q.ProcessId]; if ($null -eq $was -or $mb -gt $was + 5) { "      $($q.ProcessId) $was -> $mb MB at '$when'"; [M]::Private($q.ProcessId, 9) }; $script:mem[[int]$q.ProcessId] = $mb }; "      memory at '$when': $($o -join ' ')" }
function part($name) { $script:is_on = -not $Only -or $Only -match $name; if ($script:is_on) { "--- $name" }; $script:is_on }
# The first start has to look at all fonts, once from the disk and once from memory, and the last one knows them.
$fonts = "$env:LOCALAPPDATA\Hemoglobin\Cache\fonts"
foreach ($start in 'first', 'again', 'last') {
    if ($start -eq 'again') { Remove-Item $fonts }
    $from = Get-Date
    $hemo = Start-Process .\hemo.exe 'http://127.0.0.1:8765/' -PassThru -NoNewWindow -RedirectStandardOutput out\hemo.txt -RedirectStandardError out\hemo-errors.txt
    $null = $hemo.Handle
    foreach ($i in 1..1000) { if ([Hands]::Find('Hemoglobin')) { break }; Start-Sleep -Milliseconds 10 }
    "The $start window came after $([int]((Get-Date) - $from).TotalMilliseconds) ms"
    foreach ($ms in 300, 700, 1500, 4000) { Start-Sleep -Milliseconds ([Math]::Max(1, $ms - ((Get-Date) - $from).TotalMilliseconds)); shot "$start-$ms" }
    "It took $([int]((Get-Process -Id $hemo.Id).CPU * 1000)) ms of the processor, and the list of fonts was there after $([int]((Get-Item $fonts).LastWriteTime - $from).TotalMilliseconds) ms"
    if ($start -ne 'last') { $r = [Hands]::Place(); [Hands]::Do(@('click', ($r.Width - 23), 18)); "it ended: $($hemo.WaitForExit(5000)), status $($hemo.ExitCode)" }
}
"There are $((Get-ChildItem C:\Windows\Fonts -Include *.ttf, *.ttc, *.otf -Recurse).Count) fonts"
"It is at $(place), and has $([Hands]::Things())"
# A mouse that never went anywhere is none to Windows.
hands move 500 500 by 1 1
# The bar of the window lies over the page.
hands key f9 wait 800; $said = [Hands]::Title() -split ' '; $at = @{}
for ($i = 1; $i + 2 -lt $said.Count; $i += 3) { $at[$said[$i]] = @([int]$said[$i + 1], ([int]$said[$i + 2] + 81)) }
$at.Keys | Sort-Object | ForEach-Object { "$_ $($at[$_])" } | Out-String | ForEach-Object { $_ -replace "`r?`n", ', ' }
Get-CimInstance Win32_Process -Filter "Name='hemo.exe'" | Format-Table ProcessId, ParentProcessId, @{n='private MB';e={[int]($_.PrivatePageCount/1MB)}}, @{n='working MB';e={[int]($_.WorkingSetSize/1MB)}}, CommandLine | Out-String -Width 200
Get-Content out\hemo.txt, out\hemo-errors.txt

look 'at first'
if (part Typing) {
    hands click $at.n type 'Buy bread'; title typed
    hands key ctrl+a key ctrl+x wait 200 click $at.t key ctrl+v wait 200 type ' and more'; title 'cut and pasted'; "clipboard: $(Get-Clipboard)"
    Set-Clipboard 'from elsewhere'; hands key ctrl+v; title pasted
    hands key enter type 'one two' key home type '<' key end type '>' key ctrl+left type '_'; title 'ends of lines'
    hands key num7 key shift+a key f13 key pause; title 'keys of all sorts'
}
if (part Clipboard) {
    $clip = [System.Windows.Forms.Clipboard]
    hands key escape click 500 600 key ctrl+a key ctrl+c; "clipboard: $([Hands]::ClipboardUsers(1500))"; "text: $($clip::GetText() -replace "`r`n", '\r\n')"; "html: $($clip::GetText('Html') -replace "`r?`n", ' ')"
    $data = New-Object System.Windows.Forms.DataObject; $data.SetText('bold'); $data.SetText("Version:0.9`r`nStartHTML:0000000105`r`nEndHTML:0000000160`r`nStartFragment:0000000105`r`nEndFragment:0000000116`r`n<b>bold</b>", 'Html'); $clip::SetDataObject($data, $true)
    hands click $at.t key ctrl+v; title 'text with HTML'
    $clip::SetImage((New-Object System.Drawing.Bitmap 30, 20)); hands key ctrl+v wait 400; title 'a picture'
    hands move 500 640 right 500 640 wait 500 key escape
}
if (part Files) {
    'one' | Set-Content out\one.txt -Encoding ascii; 'two' | Set-Content 'out\two words.txt' -Encoding ascii
    hands click $at.pick wait 2000; shot 'file-dialog'; hands type "$PWD\out\one.txt" key enter wait 1000; title 'a file'
    hands click $at.pick wait 2000 type "`"$PWD\out\one.txt`" `"$PWD\out\two words.txt`"" key enter wait 1000; title 'two files'
    [Hands]::Drop(@("$PWD\out\one.txt", "$PWD\out\two words.txt"), $null, 400, 500); Start-Sleep 1; title 'dropped files'; shot 'after-drop'
    [Hands]::Drop($null, 'some text', 400, 500); Start-Sleep 1; title 'a dropped text'
}
if (part Mouse) {
    hands move 500 500 wheel 0 -120 wait 600; title 'a notch'; hands wheel 0 360 wait 600; title 'and back'
    hands wheel 0 -30 wheel 0 -30 wheel 0 -30 wait 600; title 'a touchpad'; hands wheel 0 360 wait 400
    foreach ($x in 't', 'link', 'zoom', 'grab', 'move') { hands move $at[$x] wait 300; shot "pointer-$x"; look "pointer $x" }
    hands right 500 560 wait 500; shot menu; look 'the menu'; hands key escape
    hands click $at.link wait 800; title 'a link'; hands xbutton 1 wait 800; title 'back by the mouse'; hands xbutton 2 wait 800; title 'and forward'; hands key alt+left wait 800; title 'back by the key'
}
if (part Tabs) {
    hands middle $at.link wait 1000; shot 'link-in-a-tab'; hands down 320 18 drag 360 300 wait 500; shot 'tab-on-its-way'; hands up 360 300 wait 1500; shot 'tab-as-window'; title 'a tab as a window'
    hands key ctrl+w wait 1000; title 'and it is gone'; hands key ctrl+t wait 800 type 'example.com' wait 600; shot address; hands key escape wait 100 key ctrl+w wait 500; title 'after a tab came and went'
    hands key ctrl+n wait 2000; shot 'two-windows'; hands key ctrl+shift+w wait 1000; title 'after a window came and went'
}
if (part Restore) {
    # What a window is like when it comes back, after all sorts of things. Windows 10 makes a quarter and not a half of one that reaches behind the task bar.
    hands down 500 18 drag 500 -20 up 500 -42 wait 500
    foreach ($before in 'nothing', 'f11', 'double', 'win+left') {
        switch ($before) { 'f11' { hands key f11 wait 1000 key f11 wait 1000 } 'double' { hands click 600 18 2 wait 800 click 600 18 2 wait 800 } 'win+left' { hands key win+left wait 1500 key escape wait 500 } }
        $r = [Hands]::Place(); hands click ($r.Width - 115) 18 wait 1000; $away = [Hands]::State(); [Hands]::Restore(); hands wait 1000; "after $before`: $([Hands]::State())  ($away)"
    }
    shot restored; hands down 300 18 drag 400 70 drag 600 80 up 600 80 wait 800; "pulled off the edge: $(place)"
    # The parts after this one click on things at its left.
    $r = [Hands]::Place(); hands down 500 18 drag (550 - $r.X) (85 - $r.Y) up 0 0 wait 500; "and back: $(place)"
}
if (part Keyboards) {
    # The keys by their places: german = q+AltGr, ' then e, y, sz; french = the row of digits; us-international = ' then e, ' then space
    foreach ($k in @('00000407', 'german', @('altgr+@10', '@0D', '@12', '@15', '@0C', 'shift+@03')), @('0000040C', 'french', @('@02', '@03', 'shift+@02', 'altgr+@0B', '@1A', '@12')), @('00020409', 'us-international', @('@28', '@12', '@28', 'space', 'altgr+@1F')), @('00000419', 'russian', @('@10', '@11', 'ctrl+@1E')), @('00000409', 'english', @('@10', '@28'))) {
        hands click $at.t key ctrl+a key delete; [Hands]::Keyboard($k[0]); foreach ($x in $k[2]) { hands key $x }; title $k[1]
    }
}
if (part Reader) {
    # What Narrator, NVDA and test tools get, over UI Automation.
    Add-Type -AssemblyName UIAutomationClient, UIAutomationTypes, WindowsBase
    $A = [System.Windows.Automation.AutomationElement]; $walker = [System.Windows.Automation.TreeWalker]::ControlViewWalker
    function by($what, $is) { New-Object System.Windows.Automation.PropertyCondition $A::"${what}Property", $is }
    function does($e, $pattern) { $e.GetCurrentPattern(("System.Windows.Automation.${pattern}Pattern" -as [type])::Pattern) }
    function told($e) { $c = $e.Current; $r = $c.BoundingRectangle; "$($c.LocalizedControlType) '$($c.Name)'$(if ($c.HasKeyboardFocus) { ' with the focus' }) at $([int]$r.X),$([int]$r.Y) $([int]$r.Width)x$([int]$r.Height)" }
    function tree($e, $deep) { (' ' * 2 * $deep) + (told $e); for ($c = $walker.GetFirstChild($e); $c; $c = $walker.GetNextSibling($c)) { tree $c ($deep + 1) } }
    $ours = $A::RootElement.FindFirst('Children', (by ClassName 'Hemoglobin')); tree $ours 0
    $field = $ours.FindFirst('Descendants', (by Name 'New')); (does $field Value).SetValue('Milk'); $field.SetFocus(); hands wait 300; "it has '$((does $field Value).Current.Value)' and is $(told $A::FocusedElement)"
    (does ($ours.FindFirst('Descendants', (by Name 'Add'))) Invoke).Invoke(); hands wait 300
    $text = (does ($ours.FindFirst('Descendants', (by ControlType ([System.Windows.Automation.ControlType]::Document)))) Text).DocumentRange; "the page after Add: $($text.GetText(-1) -replace "`n", ' / ')"
    $found = $text.FindText('Keep it', $false, $true); "'$($found.GetText(-1))' is in $(told $found.GetEnclosingElement()), and there itself: $($found.GetBoundingRectangles())"
}
if (part Sound) {
    hands click $at.sound; "the loudest that came to the ears: $([Hands]::Peak(2500))"; title sound; shot sound; hands wait 2500
}
if (part Notices) {
    hands click $at.tell wait 1000; shot 'may-it'; hands click 645 188 wait 2000; shot notice; title 'a notification'
}
if (part Touch) {
    hands fingers 1 400 500 400 300 wait 1000; title 'a finger scrolls'; hands fingers 1 400 300 400 500 wait 1000
    hands key ctrl+home wait 500 fingers 1 $at.link $at.link wait 1000; title 'a tap on a link'; hands key alt+left wait 800
    hands fingers 2 400 400 300 400 500 400 600 400 wait 1000; title 'two fingers apart'; shot pinched; hands fingers 2 300 400 440 400 600 400 460 400 wait 1000 key ctrl+0 wait 500; title 'and together'; hands key ctrl+home wait 500
}
if (part Emoji) {
    hands click $at.t key ctrl+a key delete; look 'before emoji'; hands key win+. wait 2500; shot emoji; look 'the panel'; hands type smile wait 1500 key enter wait 500 key escape wait 500; title emoji
}
if (part Locks) {
    hands click $at.lock wait 500; title 'pointer lock'; hands by 30 10 by -5 7; title 'the mouse goes'; shot 'pointer-lock'; hands key escape wait 500; title 'no longer'
}
if (part Others) {
    hands click $at.keep wait 1500; shot download; "downloads: $(Get-ChildItem ~\Downloads | ForEach-Object { "$($_.Name) $($_.Length)" })"; Get-Content ~\Downloads\second.txt -Stream Zone.Identifier
    hands click $at.mail wait 1000; shot mailto; hands key escape
    hands key f12 wait 2000; shot 'developer-tools'; hands key f12 wait 800; title 'without them again'
    $was = [Hands]::Title(); Start-Process .\hemo.exe 'http://127.0.0.1:8765/second.html' -NoNewWindow; hands wait 1500; "a link from another program: $([Hands]::Title())"; hands key ctrl+w wait 500
    Start-Process notepad; hands wait 2000; shot notepad; Start-Process .\hemo.exe 'http://127.0.0.1:8765/second.html' -NoNewWindow; hands wait 1500; shot 'before-notepad'; Get-Process notepad | Stop-Process; hands key ctrl+w wait 500
}
if (part Print) {
    # A printer that writes into a file.
    $printed, $usual = 'C:\Users\Public\printed.pdf', (New-Object -ComObject WScript.Network)
    Add-PrinterPort $printed; Add-Printer 'Into a file' -DriverName 'Microsoft Print To PDF' -PortName $printed; $usual.SetDefaultPrinter('Into a file')
    hands key ctrl+p wait 3000; shot 'before-print'; hands key enter wait 700; shot prints; foreach ($i in 1..60) { if ((Test-Path $printed) -and (Get-Item $printed).Length) { break }; hands wait 500 }; hands wait 2500; shot printed; "printed: $((Get-Item $printed).Length) bytes"; Copy-Item $printed out
    # The one that everybody has asks for the name of a file, and the first time nobody gives it one.
    $usual.SetDefaultPrinter('Microsoft Print to PDF'); $printed = "$PWD\out\second.pdf"
    hands key ctrl+p wait 3000 key enter wait 3000; shot 'where-to'; hands key escape wait 1500; shot 'nowhere'; hands key enter wait 3000 type $printed key enter wait 8000; shot 'there'; "and: $((Get-Item $printed).Length) bytes"
}
if (part Window) {
    $was = place
    # So that its right edge and its lower one are on the screen.
    hands down 500 18 drag 460 -2 up 460 -2 wait 500; "moved by -40, -20 from $was`: $(place)"
    hands click 600 18 2 wait 800; "double click on the bar: $(place)"; shot large; title large; hands click 600 18 2 wait 800; "and once more: $(place)"
    # What one pulls at lies around what one sees.
    $r = [Hands]::Place(); $x, $y = ($r.Width + 2), ($r.Height + 2); hands down $x $y
    foreach ($by in 40, 80, 120, 60, 100) { hands drag ($x - $by) ($y - $by); shot "pulled-by-$by" }
    hands up ($x - 100) ($y - 100) wait 600; "smaller: $(place)"; title resized; shot smaller
    hands key f11 wait 1200; shot full; title 'full screen'; place; hands key f11 wait 1200; title 'no longer'; place
    $r = [Hands]::Place(); hands move ($r.Width - 69) 18 wait 1500; shot 'over-large-button'; hands click ($r.Width - 69) 18 wait 800; "by the button: $(place)"; $r = [Hands]::Place(); hands click ($r.Width - 69) 18 wait 800; "and back: $(place)"
    hands key alt+space wait 600; shot 'system-menu'; hands key escape right 500 18 wait 600; shot 'menu-of-bar'; hands key escape
    hands key win+left wait 1200; "Win+Left: $(place)"; shot left-half; hands key win+up wait 800 key win+down wait 800; "and Win+Up, Win+Down: $(place)"
    $r = [Hands]::Place(); hands click ($r.Width - 115) 18 wait 1000; "put away: $([Hands]::IsIconic()) $([Hands]::State())"; [Hands]::Restore(); foreach ($ms in 50, 200, 1000) { Start-Sleep -Milliseconds $ms; "back after $ms ms: $([Hands]::State())" }; title 'back again'
}
if (part Looks) {
    $themes = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize'
    Set-ItemProperty $themes AppsUseLightTheme 0; [Hands]::Changed(); Start-Sleep 2; shot dark
    Set-ItemProperty $themes AppsUseLightTheme 1; [Hands]::Changed(); Start-Sleep 1
    foreach ($k in 1, 2) { [Hands]::Scale($k); Start-Sleep 3; title "scale $k"; place; shot "scale-$k" }
    [Hands]::Scale(0); Start-Sleep 2; title 'as before'
}
if ([Environment]::OSVersion.Version.Build -lt 26100 -and (part Japanese)) {
    # The input method of Windows, which GitHub's machines have to fetch first, Windows 2025 for longer than anybody waits. Its draft is in the page, and
    # its words beside that. Nobody goes back to English: on these machines every program hangs then, Notepad too, in imjpapi!CImeBrokerThread::Terminate.
    Add-WindowsCapability -Online -Name Language.Basic~~~ja-JP~0.0.1.0 | Out-Null
    $l = New-WinUserLanguageList ja-JP; $l.Add('en-US'); Set-WinUserLanguageList $l -Force; hands wait 3000
    hands click $at.t key ctrl+a key delete; [Hands]::Keyboard('00000411')
    hands key '#19' wait 1500 type nihongo wait 1000; shot draft; title 'a draft'
    hands key space wait 1000 key space wait 1500; shot words; title 'words to pick from'; hands key enter wait 800; title 'written'
    # Whoever goes elsewhere leaves it as it is.
    hands type sushi wait 800 click $at.n wait 800; title 'left behind'; shot left; hands type kaki wait 800 key escape key escape wait 500; title 'given up'
    hands click 300 58 wait 500 type tokyo wait 1000; shot 'draft-in-the-bar'; hands key enter wait 500 key escape key escape wait 300
}
if (part End) {
    look 'the end'
    Get-CimInstance Win32_Process -Filter "Name='hemo.exe'" | Format-Table ProcessId, ParentProcessId, @{n='private MB';e={[int]($_.PrivatePageCount/1MB)}}, @{n='working MB';e={[int]($_.WorkingSetSize/1MB)}}, @{n='ms';e={($_.KernelModeTime + $_.UserModeTime)/1e4}}, CommandLine | Out-String -Width 200
    "It has $([Hands]::Things())"
    $r = [Hands]::Place(); hands click ($r.Width - 23) 18
    if ($hemo.WaitForExit(5000)) { "ended by its button with status $($hemo.ExitCode)" } else { 'still there after its button'; shot 'still-there' }
    Start-Sleep 1; "so many are left: $((Get-Process hemo -ErrorAction SilentlyContinue | Measure-Object).Count)"
}
Get-Content out\hemo.txt, out\hemo-errors.txt
Get-Process hemo -ErrorAction SilentlyContinue | Stop-Process -Force
Stop-Process $server
exit 0
