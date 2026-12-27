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
function title($what) { hands wait 400; "$what`: $([Hands]::Title() -replace ' \S+ Hemoglobin$')" }
function place { $r = [Hands]::Place(); "$($r.X) $($r.Y) $($r.Width) $($r.Height)" }
# Places count from the upper left of the window in front.
function hands { [Hands]::Do(@($args | ForEach-Object { $_ })) }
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
    foreach ($x in 't', 'link', 'zoom', 'grab', 'move') { hands move $at[$x] wait 300; shot "pointer-$x" }
    hands right 500 560 wait 500; shot menu; hands key escape
    hands click $at.link wait 800; title 'a link'; hands xbutton 1 wait 800; title 'back by the mouse'; hands xbutton 2 wait 800; title 'and forward'; hands key alt+left wait 800; title 'back by the key'
}
if (part Tabs) {
    hands middle $at.link wait 1000; shot 'link-in-a-tab'; hands down 320 18 drag 360 300 wait 500; shot 'tab-on-its-way'; hands up 360 300 wait 1500; shot 'tab-as-window'; title 'a tab as a window'
    hands key ctrl+w wait 1000; title 'and it is gone'; hands key ctrl+t wait 800 type 'example.com' wait 600; shot address; hands key escape wait 100 key ctrl+w wait 500; title 'after a tab came and went'
    hands key ctrl+n wait 2000; shot 'two-windows'; hands key ctrl+shift+w wait 1000; title 'after a window came and went'
}
if (part Restore) {
    # What a window is like when it comes back, after all sorts of things.
    foreach ($before in 'nothing', 'f11', 'double', 'win+left') {
        switch ($before) { 'f11' { hands key f11 wait 1000 key f11 wait 1000 } 'double' { hands click 600 18 2 wait 800 click 600 18 2 wait 800 } 'win+left' { hands key win+left wait 1500 key escape wait 500 } }
        $r = [Hands]::Place(); hands click ($r.Width - 115) 18 wait 1000; $away = [Hands]::State(); [Hands]::Restore(); hands wait 1000; "after $before`: $([Hands]::State())  ($away)"
    }
    shot restored; hands key win+down wait 500; [Hands]::Restore(); hands wait 500
}
if (part Keyboards) {
    # The keys by their places: german = q+AltGr, ' then e, y, sz; french = the row of digits; us-international = ' then e, ' then space
    foreach ($k in @('00000407', 'german', @('altgr+@10', '@0D', '@12', '@15', '@0C', 'shift+@03')), @('0000040C', 'french', @('@02', '@03', 'shift+@02', 'altgr+@0B', '@1A', '@12')), @('00020409', 'us-international', @('@28', '@12', '@28', 'space', 'altgr+@1F')), @('00000419', 'russian', @('@10', '@11', 'ctrl+@1E')), @('00000409', 'english', @('@10', '@28'))) {
        hands click $at.t key ctrl+a key delete; [Hands]::Keyboard($k[0]); foreach ($x in $k[2]) { hands key $x }; title $k[1]
    }
}
if (part Sound) {
    hands click $at.sound; "the loudest that came to the ears: $([Hands]::Peak(2500))"; title sound; shot sound; hands wait 2500
}
if (part Notices) {
    hands click $at.tell wait 1000; shot 'may-it'; hands click 645 188 wait 2000; shot notice; title 'a notification'
}
if (part Touch) {
    hands fingers 1 400 500 400 300 wait 1000; title 'a finger scrolls'; hands fingers 1 400 300 400 500 wait 1000
    hands fingers 1 $at.link $at.link wait 1000; title 'a tap on a link'; hands key alt+left wait 800
    hands fingers 2 400 400 300 400 500 400 600 400 wait 1000; title 'two fingers apart'; shot pinched; hands fingers 2 300 400 440 400 600 400 460 400 wait 1000 key ctrl+0 wait 500; title 'and together'
}
if (part Emoji) {
    hands click $at.t key ctrl+a key delete key win+. wait 2500; shot emoji; hands type smile wait 1500 key enter wait 500 key escape wait 500; title emoji
}
if (part Locks) {
    hands click $at.lock wait 500; title 'pointer lock'; hands by 30 10 by -5 7; title 'the mouse goes'; shot 'pointer-lock'; hands key escape wait 500; title 'no longer'
}
if (part Others) {
    hands click $at.keep wait 1500; shot download; "downloads: $(Get-ChildItem ~\Downloads | ForEach-Object { "$($_.Name) $($_.Length)" })"; Get-Content ~\Downloads\second.txt -Stream Zone.Identifier
    hands click $at.mail wait 1000; shot mailto; hands key escape
    $was = [Hands]::Title(); Start-Process .\hemo.exe 'http://127.0.0.1:8765/second.html' -NoNewWindow; hands wait 1500; "a link from another program: $([Hands]::Title())"; hands key ctrl+w wait 500
    Start-Process notepad; hands wait 2000; shot notepad; Start-Process .\hemo.exe 'http://127.0.0.1:8765/second.html' -NoNewWindow; hands wait 1500; shot 'before-notepad'; Get-Process notepad | Stop-Process; hands key ctrl+w wait 500
}
if (part Print) {
    # A printer that writes into a file.
    $printed, $usual = 'C:\Users\Public\printed.pdf', (New-Object -ComObject WScript.Network)
    Add-PrinterPort $printed; Add-Printer 'Into a file' -DriverName 'Microsoft Print To PDF' -PortName $printed; $usual.SetDefaultPrinter('Into a file')
    hands key ctrl+p wait 3000; shot 'before-print'; hands key enter wait 700; shot prints; hands wait 6000; shot printed; "printed: $((Get-Item $printed).Length) bytes"; Copy-Item $printed out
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

Add-Type @"
using System; using System.Runtime.InteropServices; using System.Text;
public static class Look {
  [StructLayout(LayoutKind.Sequential)] public struct P { public int x, y; }
  [StructLayout(LayoutKind.Sequential)] struct Arrow { public int size, flags; public IntPtr shape; public int x, y; }
  [StructLayout(LayoutKind.Sequential)] struct Info { public int size, flags; public IntPtr active, focus, capture, menu, move, caret; public int a, b, c, d; }
  [DllImport("user32")] static extern bool GetCursorPos(out P p);
  [DllImport("user32")] static extern bool GetCursorInfo(ref Arrow a);
  [DllImport("user32")] static extern IntPtr WindowFromPoint(P p);
  [DllImport("user32")] static extern IntPtr GetForegroundWindow();
  [DllImport("user32")] static extern bool IsHungAppWindow(IntPtr w);
  [DllImport("user32")] static extern bool GetGUIThreadInfo(uint t, ref Info i);
  [DllImport("user32")] static extern uint GetWindowThreadProcessId(IntPtr w, out uint p);
  [DllImport("user32")] static extern IntPtr SendMessageTimeoutW(IntPtr w, uint m, IntPtr a, IntPtr b, uint f, uint ms, out IntPtr r);
  [DllImport("user32", CharSet = CharSet.Unicode)] static extern int GetClassNameW(IntPtr w, StringBuilder s, int n);
  [DllImport("user32", CharSet = CharSet.Unicode)] static extern IntPtr FindWindowW(string kind, string title);
  static string Name(IntPtr w) { var s = new StringBuilder(100); GetClassNameW(w, s, 100); uint p; GetWindowThreadProcessId(w, out p); string n = ""; try { n = System.Diagnostics.Process.GetProcessById((int)p).ProcessName; } catch { } return n + "/" + s + "/" + w.ToInt64().ToString("x"); }
  [DllImport("user32", CharSet = CharSet.Unicode)] static extern IntPtr LoadKeyboardLayoutW(string id, uint how);
  [DllImport("user32")] static extern bool PostMessageW(IntPtr w, uint what, IntPtr a, IntPtr b);
  [DllImport("user32")] static extern IntPtr GetKeyboardLayout(uint t);
  /// Another keyboard for the first window of this kind, and whether that still answers.
  public static string Switch(string kind, string id) {
    var w = FindWindowW(kind, null); if (w == IntPtr.Zero) return "no " + kind; uint pid; var t = GetWindowThreadProcessId(w, out pid); IntPtr r;
    PostMessageW(w, 0x50, IntPtr.Zero, LoadKeyboardLayoutW(id, 1)); System.Threading.Thread.Sleep(1500);
    var from = DateTime.Now; var ok = SendMessageTimeoutW(w, 0, IntPtr.Zero, IntPtr.Zero, 2, 3000, out r) != IntPtr.Zero;
    return string.Format("{0} answers {1} after {2} ms, keyboard {3:x}", kind, ok, (int)(DateTime.Now - from).TotalMilliseconds, GetKeyboardLayout(t).ToInt64());
  }
  public static string Now() {
    P p; GetCursorPos(out p); var a = new Arrow { size = Marshal.SizeOf(typeof(Arrow)) }; GetCursorInfo(ref a); var ours = FindWindowW("Hemoglobin", null); uint pid; var t = GetWindowThreadProcessId(ours, out pid);
    var i = new Info { size = Marshal.SizeOf(typeof(Info)) }; GetGUIThreadInfo(t, ref i); IntPtr r;
    var from = DateTime.Now; var ok = SendMessageTimeoutW(ours, 0, IntPtr.Zero, IntPtr.Zero, 2, 1000, out r) != IntPtr.Zero;
    return string.Format("at {0},{1} pointer {2} {3:x}, under it {4}, in front {5}, hangs {6}, answers {7} in {8} ms, flags {9:x} focus {10} capture {11} menu {12}", p.x, p.y, a.flags, a.shape.ToInt64(), Name(WindowFromPoint(p)), Name(GetForegroundWindow()), IsHungAppWindow(ours), ok, (int)(DateTime.Now - from).TotalMilliseconds, i.flags, Name(i.focus), Name(i.capture), Name(i.menu));
  }
}
"@


function stack($name) {
    $cdb = 'C:\Program Files (x86)\Windows Kits\10\Debuggers\x64\cdb.exe'
    foreach ($id in (Get-Process $name -ErrorAction SilentlyContinue).Id) { "--- stack of $name $id"; & $cdb -p $id -pv -y 'srv*C:\symbols*https://msdl.microsoft.com/download/symbols' -c '.lines -d; ~*kn 60; q' 2>&1 | Where-Object { $_ -match 'Suspend|imjp|Ime|combase|RPCRT4|MSCTF|hemo\+|COMDLG|ole32|InputS' } | Out-String -Width 200 }
}
function ime { Get-CimInstance Win32_Process | Where-Object Name -match 'ime|ctfmon|TextInput|dllhost|RuntimeBroker' | ForEach-Object { "  $($_.Name) $($_.ProcessId) $($_.CommandLine)" } }
    "UAC: $((Get-ItemProperty HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System).EnableLUA)"; whoami /groups | findstr Label
    Add-WindowsCapability -Online -Name Language.Basic~~~ja-JP~0.0.1.0 | Out-Null
    $l = New-WinUserLanguageList ja-JP; $l.Add('en-US'); Set-WinUserLanguageList $l -Force; hands wait 3000
    ime
    # First a program of Windows itself, in which the same happens.
    Set-Content out\note.txt ''; Start-Process notepad out\note.txt; hands wait 2000
    "to Japanese: $([Look]::Switch('Notepad', '00000411'))"
    $send = New-Object -ComObject WScript.Shell
    $x = [Hands].GetMethod('Strike', [Reflection.BindingFlags]'NonPublic,Static')
    foreach ($k in 0x19, 0x4E, 0x49, 0x48, 0x4F, 0x4E, 0x47, 0x4F) { foreach ($up in $false, $true) { $null = $x.Invoke($null, @([uint32]$k, $up)) }; Start-Sleep -Milliseconds 200 }
    Start-Sleep 1; shot 'notepad-draft'; foreach ($up in $false, $true) { $null = $x.Invoke($null, @([uint32]0x0D, $up)) }; Start-Sleep 1
    foreach ($up in $false, $true) { $null = $x.Invoke($null, @([uint32]0x19, $up)) }; Start-Sleep 1
    "to English: $([Look]::Switch('Notepad', '00000409'))"; shot 'notepad-english'
    ime
    stack notepad
    foreach ($n in 1..4) { Start-Sleep 5; "Notepad $($n * 5) s later: $([Look]::Switch('Notepad', '00000409'))" }
    Stop-Process -Name notepad -Force; Start-Sleep 1
    # Now ours.
    [Hands]::Restore(); hands click $at.t; "to Japanese: $([Look]::Switch('Hemoglobin', '00000411'))"
    hands key '#19' wait 1500 type nihongo wait 1000 key enter wait 500 key '#19' wait 500
    "to English: $([Look]::Switch('Hemoglobin', '00000409'))"
    ime
    foreach ($n in 1..6) { Start-Sleep 20; "Hemoglobin $($n * 20) s later: $([Look]::Switch('Hemoglobin', '00000409'))" }
}
if (part End) {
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
