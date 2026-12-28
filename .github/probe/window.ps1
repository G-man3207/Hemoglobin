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
    hands fingers 2 400 400 300 400 500 400 600 400 wait 1000; title 'two fingers apart'; shot pinched; hands fingers 2 300 400 440 400 600 400 460 400 wait 1000 key ctrl+0 wait 500; title 'and together'; hands key ctrl+home wait 500; hands key ctrl+home wait 500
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
if (part Reader) {
    . .github\probe\reader.ps1
    $w = window_of; "asked for the first time: $((Measure-Command { $script:w = window_of }).TotalMilliseconds) ms"
    "--- everything, as it is"; $took = Measure-Command { $script:said = tree $w }; $said; "$($said.Count) things in $([int]$took.TotalMilliseconds) ms"
    "--- what a reader stops at"; tree $w $Tree::ControlViewWalker
    $doc = $w.FindFirst($Scope::Descendants, (New-Object System.Windows.Automation.PropertyCondition $A::ControlTypeProperty, ([System.Windows.Automation.ControlType]::Document)))
    "the page: $(line_of $doc)"
    $text = $doc.GetCurrentPattern([System.Windows.Automation.TextPattern]::Pattern); $all = $text.DocumentRange
    "its text: $($all.GetText(-1) -replace "`n", '\n')"
    $r = $all.Clone(); $r.ExpandToEnclosingUnit('Word'); $words = @($r.GetText(-1)); foreach ($i in 1..12) { if (-not $r.Move('Word', 1)) { break }; $words += $r.GetText(-1) }; "by words: $(($words | ForEach-Object { "[$($_ -replace "`n", '\n')]" }) -join '')"
    $found = $all.FindText('Keep it', $false, $true); "found: '$($found.GetText(-1))' in $(line_of $found.GetEnclosingElement()), at $($found.GetBoundingRectangles())"
    $field = one 'New'; "a field: $(line_of $field)"; $field.GetCurrentPattern([System.Windows.Automation.ValuePattern]::Pattern).SetValue('Milk'); "it holds: $($field.GetCurrentPattern([System.Windows.Automation.ValuePattern]::Pattern).Current.Value)"
    $field.SetFocus(); Start-Sleep -Milliseconds 300; "the focus: $(line_of ($A::FocusedElement))"
    (one 'Add').GetCurrentPattern([System.Windows.Automation.InvokePattern]::Pattern).Invoke(); Start-Sleep -Milliseconds 300; title 'after Add'
    $p = $A::FromPoint((New-Object System.Windows.Point (([Hands]::Place()).X + $at.link[0]), (([Hands]::Place()).Y + $at.link[1]))); "at the link: $(line_of $p)"
    (one 'Menu').GetCurrentPattern([System.Windows.Automation.InvokePattern]::Pattern).Invoke(); Start-Sleep 1; "--- the menu"; tree ($w.FindFirst($Scope::Descendants, (New-Object System.Windows.Automation.PropertyCondition $A::ControlTypeProperty, ([System.Windows.Automation.ControlType]::Menu)))); "the focus: $(line_of ($A::FocusedElement))"; shot 'reader-menu'; hands key escape
}
if (part Nvda) {
    if (-not (Test-Path C:\nvda)) {
        Invoke-WebRequest (((Invoke-RestMethod https://api.github.com/repos/nvaccess/nvda/releases/latest).assets | Where-Object name -like 'nvda_*.exe' | Select-Object -First 1).browser_download_url) -OutFile C:\nvda.exe -UseBasicParsing
        Start-Process C:\nvda.exe '--create-portable-silent --portable-path=C:\nvda --minimal' -Wait
    }
    # Without its questions at the first start.
    mkdir C:\nvda\userConfig -Force | Out-Null; "[general]`n`tshowWelcomeDialogAtStartup = False`n[update]`n`tautoCheck = False`n`taskedAllowUsageStats = True" | Set-Content C:\nvda\userConfig\nvda.ini -Encoding ascii
    Start-Process C:\nvda\nvda.exe '--log-level=12 --log-file=C:\nvda.log --minimal --disable-addons'; hands wait 12000
    $script:read = 0; $script:quoted = '''((?:[^''\\]|\\.)*)''|"((?:[^"\\]|\\.)*)"'
    function says($what) {
        hands wait 900; $all = Get-Content C:\nvda.log; $new = $all[$script:read..($all.Count)]; $script:read = $all.Count
        $words = @($new | Where-Object { $_ -like 'Speaking *' } | ForEach-Object { @([regex]::Matches($_, $script:quoted) | ForEach-Object { $_.Groups[1].Value + $_.Groups[2].Value } | Where-Object { $_ -notmatch '^en(_US)?$' }) -join ', ' })
        "$what`: " + ($words -join ' | ')
        $new | Where-Object { $_ -match '^(ERROR|CRITICAL)' } | Select-Object -First 3 | ForEach-Object { "    $_" }
    }
    says 'at the start'
    hands key ctrl+l; says 'the address'; hands key escape; says 'back in the page'
    hands key ctrl+home; says 'to the start'; foreach ($i in 1..8) { hands key down; says "down $i" }
    hands key ctrl+home; says 'to the start again'; hands key h; says 'next heading'; hands key k; says 'next link'; hands key k; says 'and the next'; hands key b; says 'next button'; hands key e; says 'next field'; hands key d; says 'next landmark'
    hands key ctrl+home key ctrl+right; says 'a word'; hands key ctrl+right; says 'and one more'; hands key right; says 'a letter'
    hands click $at.n; says 'a click into the field'; hands type 'Tea'; says 'typed'; hands key tab; says 'tab'; hands key enter; says 'enter'
    Start-Process notepad; hands wait 1500; [Hands]::Restore(); says 'back from another program'; Get-Process notepad -ErrorAction SilentlyContinue | Stop-Process; [Hands]::Restore()
    hands click ([Hands]::Place().Width - 25) 58; says 'our menu'; hands key down; says 'down'; hands key down; says 'down'; hands key escape; says 'escape'
    Copy-Item C:\nvda.log out\nvda.log
    Start-Process C:\nvda\nvda.exe '--quit' -Wait
}
if (part Narrator) {
    New-Item HKCU:\Software\Microsoft\Narrator\NarratorHome -Force | Out-Null; Set-ItemProperty HKCU:\Software\Microsoft\Narrator\NarratorHome AutoStart 0; Set-ItemProperty HKCU:\Software\Microsoft\Narrator\NarratorHome MinimizeType 0
    Start-Process narrator; hands wait 9000; shot 'narrator-came'; Get-Process *narr* | ForEach-Object { "$($_.Name) $($_.MainWindowTitle)" }
    [Hands]::Restore(); hands wait 1500
    # What it said last, which it puts on the clipboard for whoever asks.
    function tells($what) { hands wait 1300; Set-Clipboard '-'; hands key caps+ctrl+x wait 500; "$what`: $(Get-Clipboard)" }
    tells 'at the start'; shot 'narrator'
    hands key ctrl+l; tells 'the address'; hands key escape; tells 'back in the page'
    hands key ctrl+home; tells 'to the start'; hands key caps+space; tells 'scan mode'
    foreach ($i in 1..6) { hands key down; tells "down $i" }
    hands key ctrl+home; tells 'to the start again'; hands key h; tells 'next heading'; hands key k; tells 'next link'; hands key b; tells 'next button'; hands key f; tells 'next field'; hands key d; tells 'next landmark'
    hands key caps+space; hands click $at.n; tells 'a click into the field'; hands type 'Tea'; tells 'typed'; hands key tab; tells 'tab'; shot 'narrator-tab'
    hands click ([Hands]::Place().Width - 25) 58; tells 'our menu'; hands key down; tells 'down'; hands key down; tells 'down'; hands key escape; tells 'escape'
    Get-Process Narrator -ErrorAction SilentlyContinue | Stop-Process -Force
}
if (part Large) {
    . .github\probe\reader.ps1
    "<!doctype html><title>Large</title><h1>Large</h1>$((1..1500 | ForEach-Object { "<p>This is paragraph $_ with <a href='/second.html?$_'>link $_</a> in it.</p>$(if ($_ % 50 -eq 0) { "<h2>Chapter $($_ / 50)</h2>" })" }) -join '')" | Set-Content site\large.html -Encoding utf8
    hands key ctrl+l type 'http://127.0.0.1:8765/large.html' key enter wait 2500; $w = window_of
    $page = { $w.FindFirst($Scope::Descendants, (New-Object System.Windows.Automation.PropertyCondition $A::ControlTypeProperty, ([System.Windows.Automation.ControlType]::Document))) }
    "the page: $((Measure-Command { $script:doc = & $page }).TotalMilliseconds) ms"
    foreach ($again in 1, 2) { "all links: $((Measure-Command { $script:links = $doc.FindAll($Scope::Descendants, (New-Object System.Windows.Automation.PropertyCondition $A::ControlTypeProperty, ([System.Windows.Automation.ControlType]::Hyperlink))) }).TotalMilliseconds) ms for $($links.Count)" }
    $text = $doc.GetCurrentPattern([System.Windows.Automation.TextPattern]::Pattern); "all text: $((Measure-Command { $script:words = $text.DocumentRange.GetText(-1) }).TotalMilliseconds) ms for $($words.Length) letters"
    $r = $text.DocumentRange.Clone(); $r.ExpandToEnclosingUnit('Line'); "100 lines: $((Measure-Command { foreach ($i in 1..100) { $null = $r.Move('Line', 1); $null = $r.GetText(-1) } }).TotalMilliseconds) ms, now at $($r.GetText(-1))"
    Get-CimInstance Win32_Process -Filter "Name='hemo.exe'" | Format-Table ProcessId, @{n='private MB';e={[int]($_.PrivatePageCount/1MB)}}, @{n='ms';e={($_.KernelModeTime + $_.UserModeTime)/1e4}}, CommandLine | Out-String -Width 200
    hands key alt+left wait 800
}
if (part Kinds) {
    # Things of all kinds, with NVDA, which has to be there from the part Nvda.
    @'
<!doctype html><html lang=en><meta charset=utf-8><title>Kinds</title>
<header><h1>The shop</h1></header><nav aria-label=Main><ul><li><a href=/second.html aria-current=page>Bread</a><li><a href=/second.html>Milk</a></ul></nav>
<main><h2>Prices</h2><table><caption>Today</caption><tr><th>What<th>Price<tr><th scope=row>Tea<td>3 euros<tr><th scope=row>Coffee<td>4 euros</table>
<h3>Order</h3><form aria-label=Order><label>Name <input id=name value=Ada required></label> <label><input type=checkbox id=gift checked> A gift</label> <fieldset><legend>Size</legend><label><input type=radio name=s> Small</label> <label><input type=radio name=s checked> Large</label></fieldset>
<label>Day <select id=day><option>Monday<option selected>Tuesday</select></label> <label>How many <input type=range id=many min=1 max=5 value=2></label> <button id=buy type=button aria-expanded=false aria-describedby=hint>Buy</button> <span id=hint>You can still go back</span></form>
<p>Some <b>bold</b> words, a <a href=/second.html>link in them</a>, and <span lang=de>Guten Tag</span>.</p><img src=/pic.png alt="A loaf"> <div role=status id=said></div><div role=alert id=cry></div></main>
<script>buy.onclick = () => { buy.setAttribute('aria-expanded', 'true'); setTimeout(() => said.textContent = 'The basket has 2 things', 1500); setTimeout(() => cry.textContent = 'The bread is burning', 4000) }</script>
'@ | Set-Content site\kinds.html -Encoding utf8
    Start-Process C:\nvda\nvda.exe '--log-level=12 --log-file=C:\nvda2.log --minimal --disable-addons'; hands wait 9000; Copy-Item C:\nvda.log C:\nvda1.log -ErrorAction SilentlyContinue; [Hands]::Restore()
    function heard($what) { hands wait 900; $all = @(Get-Content C:\nvda2.log -Encoding utf8); $new = $all[$script:heard_so_far..($all.Count)]; $script:heard_so_far = $all.Count; $words = @($new | Where-Object { $_ -like 'Speaking *' } | ForEach-Object { @([regex]::Matches($_, $script:quoted) | ForEach-Object { $_.Groups[1].Value + $_.Groups[2].Value } | Where-Object { $_ -notmatch '^en(_US)?$' }) -join ', ' }); "$what`: " + ($words -join ' | '); $new | Where-Object { $_ -match '^(ERROR|CRITICAL)' } | Select-Object -First 3 | ForEach-Object { "    $_" } }
    $script:heard_so_far = 0
    hands key ctrl+l type 'http://127.0.0.1:8765/kinds.html' key enter wait 3000; heard 'it came'; hands key ctrl+home; heard 'the start'
    foreach ($i in 1..24) { hands key down; heard "down $i" }
    hands key ctrl+home; heard 'the start'
    foreach ($k in 'd', 'd', 'h', '2', '3', 't', 'l', 'x', 'r', 'c', 'e', 'b', 'g', 'f') { hands key $k; heard "key $k" }
    hands key ctrl+home key t; heard 'the table'; hands key down; heard 'its first cell'; foreach ($k in 'ctrl+alt+down', 'ctrl+alt+right', 'ctrl+alt+down', 'ctrl+alt+left') { hands key $k; heard $k }
    hands key ctrl+home; heard 'the start'; foreach ($i in 1..9) { hands key tab; heard "tab $i" }
    hands key ctrl+home key b key b; heard 'at the button'; hands key space; heard 'pressed'; hands wait 1500; heard 'the status'; hands wait 2500; heard 'the alert'
    Start-Process C:\nvda\nvda.exe '--quit' -Wait; Copy-Item C:\nvda2.log out\nvda-kinds.log
}
if ($Only -match 'Snap|Pull|Media|Shuts|Pip') {
    Add-Type @"
using System; using System.Runtime.InteropServices;
public static class Spot {
  [StructLayout(LayoutKind.Sequential)] public struct R { public int a, b, c, d; }
  [DllImport("user32", CharSet = CharSet.Unicode)] public static extern IntPtr FindWindowW(string kind, string title);
  [DllImport("user32")] public static extern bool GetWindowRect(IntPtr w, out R r);
  [DllImport("user32")] public static extern bool ShowWindow(IntPtr w, int how);
  [DllImport("user32")] public static extern bool SetForegroundWindow(IntPtr w);
  [DllImport("user32")] public static extern bool PostMessageW(IntPtr w, uint what, IntPtr a, IntPtr b);
  [DllImport("user32")] public static extern bool SetWindowPos(IntPtr w, IntPtr after, int x, int y, int cx, int cy, uint how);
  public static IntPtr Get(string kind) { return FindWindowW(kind, null); }
  [DllImport("user32")] static extern bool SetCursorPos(int x, int y);
  [DllImport("user32")] static extern void mouse_event(uint how, int x, int y, uint data, IntPtr more);
  public static void Mouse(uint how) { mouse_event(how, 0, 0, 0, IntPtr.Zero); System.Threading.Thread.Sleep(60); }
  public static void Go(int x, int y, int toX, int toY) { for (int i = 1; i <= 20; i++) { SetCursorPos(x + (toX - x) * i / 20, y + (toY - y) * i / 20); mouse_event(1, 0, 0, 0, IntPtr.Zero); System.Threading.Thread.Sleep(15); } System.Threading.Thread.Sleep(150); }
  public static string At(string kind) { R r; GetWindowRect(Get(kind), out r); return r.a + "," + r.b + " " + (r.c - r.a) + "x" + (r.d - r.b); }
}
"@
    function keys { [Hands]::Do(@($args | ForEach-Object { $_ })) }
}
if ($Only -match 'Toasts|Media|Dialog|Drags|Spelling|Links|Contrast|Sheets|Letters|Jumps') { . .github\probe\more.ps1 }
if ($Only -match 'Toasts|Media|Dialog|Drags|Spelling|Links|Contrast') {
    @'
<!doctype html><html lang=en><meta charset=utf-8><title>More</title><style>body { font: 16px system-ui; margin: 24px } p { margin: 10px 0 } img { width: 60px; height: 40px }</style>
<p><a id=link href="/second.html?a=1&b=2">The second page</a> <img id=pic src="/pic.png" alt="A picture"> <span id=words>These words go along</span></p>
<p><button id=toasts>Notify</button> <button id=play>Play</button> <input type=file id=pics accept="image/*" multiple> <input type=file id=sheet accept=".csv"></p>
<p><textarea id=t cols=40 rows=4 lang=en></textarea></p>
<script>
let last = []; const say = text => { last.push(text); last = last.slice(-6); document.title = last.join(' | ') }
navigator.serviceWorker?.register('/sw.js'); navigator.serviceWorker?.addEventListener('message', e => say(e.data))
toasts.onclick = async () => { say(await Notification.requestPermission()); const r = await navigator.serviceWorker.ready
  for (const i of [1, 2, 3]) await r.showNotification(`Bread ${i}`, { body: `Loaf <${i}> & "butter"`, tag: `t${i}`, actions: [{ action: `eat${i}`, title: 'Eat it' }, { action: `later${i}`, title: 'Later' }] }); say('showed 3') }
play.onclick = async () => { const n = 8000 * 20, b = new DataView(new ArrayBuffer(44 + n)); [...'RIFF'].forEach((c, i) => b.setUint8(i, c.charCodeAt())); b.setUint32(4, 36 + n, true); [...'WAVEfmt '].forEach((c, i) => b.setUint8(8 + i, c.charCodeAt())); b.setUint32(16, 16, true); b.setUint16(20, 1, true); b.setUint16(22, 1, true); b.setUint32(24, 8000, true); b.setUint32(28, 8000, true); b.setUint16(32, 1, true); b.setUint16(34, 8, true); [...'data'].forEach((c, i) => b.setUint8(36 + i, c.charCodeAt())); b.setUint32(40, n, true); for (let i = 0; i < n; i++) b.setUint8(44 + i, 128 + 40 * Math.sin(i / 3))
  const a = window.a = new Audio(URL.createObjectURL(new Blob([b], { type: 'audio/wav' }))); a.loop = true; for (const x of ['play', 'pause']) a.addEventListener(x, () => say(x + 's')); await a.play()
  navigator.mediaSession.metadata = new MediaMetadata({ title: 'A long sound', artist: 'The probe', album: 'Of windows' }); for (const x of ['nexttrack', 'previoustrack']) navigator.mediaSession.setActionHandler(x, () => say(x)) }
for (const e of [pics, sheet]) e.onchange = () => say(e.id + ' ' + [...e.files].map(f => f.name))
addEventListener('dragstart', e => say('drags')); addEventListener('dragend', e => say('ends ' + e.dataTransfer.dropEffect))
addEventListener('keydown', e => e.key === 'F9' && setTimeout(() => document.title = 'at ' + [...document.querySelectorAll('[id]')].map(e => { const r = e.getBoundingClientRect(); return `${e.id} ${Math.round(r.x + Math.min(r.width / 2, 40))} ${Math.round(r.y + r.height / 2)}` }).join(' '), 200))
</script>
'@ | Set-Content site\more.html -Encoding utf8
    'addEventListener("install", () => skipWaiting()); addEventListener("activate", e => e.waitUntil(clients.claim())); const tell = async what => { for (const c of await clients.matchAll()) c.postMessage(what) }; addEventListener("notificationclick", e => { e.notification.close(); e.waitUntil(tell(`clicked ${e.notification.title} ${e.action}`)) }); addEventListener("notificationclose", e => e.waitUntil(tell(`closed ${e.notification.title}`)))' | Set-Content site\sw.js -Encoding ascii
    $b = New-Object System.Drawing.Bitmap 120, 80; $g = [System.Drawing.Graphics]::FromImage($b); $g.Clear([System.Drawing.Color]::Tomato); $g.FillEllipse([System.Drawing.Brushes]::Gold, 30, 10, 60, 60); $g.Dispose(); $b.Save("$PWD\site\pic.png"); $b.Dispose()
    function open_more { hands key ctrl+l type 'http://127.0.0.1:8765/more.html' key enter wait 1500 click 440 500 key f9 wait 800; $said = [Hands]::Title() -split ' '; $script:in = @{}; for ($i = 1; $i + 2 -lt $said.Count; $i += 3) { $script:in[$said[$i]] = @([int]$said[$i + 1], ([int]$said[$i + 2] + 81)) } }
    open_more; "$(($in.Keys | Sort-Object | ForEach-Object { "$_ $($in[$_])" }) -join ', ')"
}
if (part Toasts) {
    hands click $in.toasts wait 1000; shot 'may-it'; $yes = 0
    . .github\probe\reader.ps1; try { (one 'Allow').GetCurrentPattern([System.Windows.Automation.InvokePattern]::Pattern).Invoke() } catch { "no button: $_"; hands click 645 188 }
    hands wait 700; shot 'toast-1'; hands wait 1500; shot 'toast-2'; title 'notifications'; toasts 'in the center'
    Get-ItemProperty HKCU:\Software\Classes\AppUserModelId\Hemoglobin -ErrorAction SilentlyContinue | Format-List DisplayName, IconUri
    # By the button of the one that shows, while another program lies in front of us.
    Start-Process notepad; hands wait 1200; [Hands]::Do(@('key', 'escape')); "before: $([Hands]::Front())"
    # Windows 2025 shows none on these machines, where nobody is to be disturbed. Its search finds no window for the other's, so here is where the button is on a screen of 1024x768.
    if ([Environment]::OSVersion.Version.Build -lt 26100) { $r = [Hands]::Place(); hands click (742 - $r.X) (683 - $r.Y) wait 1800; title 'after a click on its button'; "in front: $([Hands]::Front())"; shot 'toast-clicked' }
    hands key win+n wait 2000; shot 'center'; hands key escape wait 500; toasts 'left'
    Get-Process notepad -ErrorAction SilentlyContinue | Stop-Process
}
if (part Media) {
    hands click $in.play wait 1500; title 'plays'; plays 'the display'; shot 'plays'
    $s = session; if ($s) { "pause: $(await ($s.TryPauseAsync()) ([bool]))"; hands wait 800; title 'paused'; plays 'then'; "next: $(await ($s.TrySkipNextAsync()) ([bool]))"; hands wait 500; title 'next' }
    hands key '#B3' wait 800; title 'the key to play'; plays 'then'; hands key '#B0' wait 500; title 'the key for the next one'; hands key '#B3' wait 800; title 'the key again'; plays 'at last'
    # The computer goes to sleep and is back, as Windows says it to each window: WM_POWERBROADCAST. One that was paused before stays so.
    function sleeps { $null = [Spot]::PostMessageW([Spot]::Get('Hemoglobin'), 0x218, [IntPtr]4, [IntPtr]::Zero); hands wait 900 }; function wakes { $null = [Spot]::PostMessageW([Spot]::Get('Hemoglobin'), 0x218, [IntPtr]0x12, [IntPtr]::Zero); hands wait 900 }
    hands key '#B3' wait 800; plays 'before it sleeps'; sleeps; title 'asleep'; plays 'asleep'; wakes; title 'awake'; plays 'awake'; hands key '#B3' wait 800; plays 'paused by hand'; sleeps; wakes; plays 'after another sleep'
    hands key ctrl+t wait 500; hands key ctrl+shift+tab wait 500; hands key ctrl+w wait 1200; plays 'after its tab closed'; open_more
}
if (part Song) {
    # The display for media: the picture, how far it is, and somebody who goes elsewhere in it.
    # As install.ps1 has it: from the start menu Windows knows what a program is called.
    $link = (New-Object -ComObject WScript.Shell).CreateShortcut("$([Environment]::GetFolderPath('Programs'))\Hemoglobin.lnk"); $link.TargetPath = "$PWD\hemo.exe"; $link.Save(); hands wait 3000
    . .github\probe\more.ps1
    @'
<!doctype html><html lang=en><meta charset=utf-8><title>Song</title><canvas id=c width=256 height=256></canvas><p><button id=go style="width:300px;height:80px">Play</button><script>
const x = c.getContext('2d'); x.fillStyle = '#c03'; x.fillRect(0, 0, 256, 256); x.fillStyle = '#fd0'; x.fillRect(64, 64, 128, 128)
// 200 seconds of a quiet tone.
const n = 8000 * 200, b = new Uint8Array(44 + n), d = new DataView(b.buffer), w = (at, t) => [...t].forEach((c, i) => b[at + i] = c.charCodeAt(0))
w(0, 'RIFF'); d.setUint32(4, 36 + n, true); w(8, 'WAVEfmt '); d.setUint32(16, 16, true); d.setUint16(20, 1, true); d.setUint16(22, 1, true); d.setUint32(24, 8000, true); d.setUint32(28, 8000, true); d.setUint16(32, 1, true); d.setUint16(34, 8, true); w(36, 'data'); d.setUint32(40, n, true)
for (let i = 0; i < n; i++) b[44 + i] = 128 + 20 * Math.sin(i / 8000 * 2 * Math.PI * 220)
const a = new Audio(URL.createObjectURL(new Blob([b], { type: 'audio/wav' }))); const tell = t => document.title = `${t} ${a.currentTime.toFixed(1)} of ${a.duration.toFixed(1)}`
const name = title => navigator.mediaSession.metadata = new MediaMetadata({ title, artist: 'The bakers', album: 'Loaves', artwork: [{ src: c.toDataURL(), sizes: '256x256', type: 'image/png' }] })
go.onclick = () => { a.play(); name('The bread song') }
// w: other words with the same picture. p: another picture.
onkeydown = e => { if (e.key === 'w') name('Other words'); if (e.key === 'p') { x.fillRect(0, 0, 90, 90); name('Another picture') } }
a.onplay = () => tell('plays'); a.onpause = () => tell('rests'); a.onseeked = () => tell('went to')
</script>
'@ | Set-Content site\song.html -Encoding utf8
    function song($what) {
        $s = session; if (-not $s) { return "$what`: nothing plays" }; $t = $s.GetTimelineProperties(); $i = $s.GetPlaybackInfo(); $c = $i.Controls
        $p = await ($s.TryGetMediaPropertiesAsync()) ([Windows.Media.Control.GlobalSystemMediaTransportControlsSessionMediaProperties, Windows.Media.Control, ContentType = WindowsRuntime])
        $pic = if ($p.Thumbnail) { 'there' } else { 'none' }
        "$what`: $($i.PlaybackStatus) '$($p.Title)' by '$($p.Artist)'; at $([Math]::Round($t.Position.TotalSeconds, 1)) of $([Math]::Round($t.EndTime.TotalSeconds, 1)), can go from $([Math]::Round($t.MinSeekTime.TotalSeconds, 1)) to $([Math]::Round($t.MaxSeekTime.TotalSeconds, 1)), goes by hand $($c.IsPlaybackPositionEnabled); picture $pic; the page: $([Hands]::Title() -replace ' \S+ Hemoglobin$')"
    }
    hands key ctrl+t wait 500 type 'http://127.0.0.1:8765/song.html' key enter wait 2500 click 160 440 wait 2500; song 'it plays'; hands wait 6000; song 'six seconds later'
    $s = session; "asked to go to 150: $(await ($s.TryChangePlaybackPositionAsync(1500000000)) ([bool]))"; hands wait 1500; song 'after that'
    "asked to pause: $(await ($s.TryPauseAsync()) ([bool]))"; hands wait 1000; song 'paused'; hands wait 6000; song 'and six seconds later'
    hands key win+a wait 2500; shot 'song-quick-settings'; hands key escape wait 500 key win+n wait 2500; shot 'song-notices'; hands key escape wait 500
    "played again: $(await ($s.TryPlayAsync()) ([bool]))"; hands wait 1500; $on = song 'on it goes'; $on; if ($on -match 'picture none') { hands key w wait 1500; song 'WITHOUT ITS PICTURE, now other words'; hands key p wait 1500; song 'and another picture' }; hands key ctrl+w wait 1500; song 'the tab is gone'
    # Only a build that shall say so writes that.
    if (Test-Path C:\Users\Public\hemo-media.txt) { Get-Content C:\Users\Public\hemo-media.txt }
}
if (part Loads) {
    # The button in the task bar while files come: one whose size is known, one more beside it, and one whose size nobody says.
    @'
import http.server, time
class H(http.server.BaseHTTPRequestHandler):
    protocol_version = 'HTTP/1.1'
    def do_GET(s):
        size, known, seconds = 40_000_000, 'open' not in s.path, 12
        s.send_response(200); s.send_header('Content-Type', 'application/octet-stream'); s.send_header('Content-Disposition', 'attachment; filename="%s.bin"' % s.path.strip('/'))
        s.send_header(*('Content-Length', str(size)) if known else ('Connection', 'close')); s.end_headers()
        try:
            for _ in range(100): s.wfile.write(b'x' * (size // 100)); time.sleep(seconds / 100)
        except OSError: pass
        s.close_connection = True
    def log_message(s, *a): pass
http.server.ThreadingHTTPServer(('127.0.0.1', 8767), H).serve_forever()
'@ | Set-Content site\slow.py -Encoding ascii
    $slow = Start-Process python site\slow.py -PassThru -WindowStyle Hidden; Start-Sleep 1
    function bar($name) { shot "loads-$name"; $s = [System.Windows.Forms.Screen]::PrimaryScreen.Bounds; $b = New-Object System.Drawing.Bitmap $s.Width, 48; $g = [System.Drawing.Graphics]::FromImage($b); $g.CopyFromScreen(0, ($s.Height - 48), 0, 0, $b.Size); $green = 0; $gold = 0; for ($x = 0; $x -lt $b.Width; $x++) { for ($y = 0; $y -lt 48; $y += 1) { $c = $b.GetPixel($x, $y); if ($c.G -gt 120 -and $c.G -gt 1.4 * $c.R -and $c.G -gt 1.3 * $c.B) { $green++ } } }; "$name`: $green green pixels in the task bar" }
    bar 'nothing'; hands key ctrl+l type '127.0.0.1:8767/one' key enter wait 4000; bar 'a-third'; hands key ctrl+l type '127.0.0.1:8767/two' key enter wait 4000; bar 'two-of-them'; hands wait 14000; bar 'both-there'
    hands key ctrl+l type '127.0.0.1:8767/open' key enter wait 3000; bar 'nobody-knows'; hands wait 1000; bar 'nobody-knows-2'; hands wait 12000; bar 'there'; "files: $((Get-ChildItem ~\Downloads *.bin | ForEach-Object { "$($_.Name) $($_.Length)" }) -join ', ')"; Remove-Item ~\Downloads\*.bin; Stop-Process $slow -Force
}
if (part Where) {
    # Where this computer is: the question of ours, the settings of Windows that say no, and a place, which GitHub's machines have by their address.
    . .github\probe\reader.ps1
    '<!doctype html><html lang=en><title>Where</title><button id=go style="width:300px;height:80px">Where am I?</button><script>let n = 0; const good = p => { const c = p.coords; document.title = `place ${++n}: ${Math.round(c.latitude)} ${Math.round(c.longitude)} within ${Math.round(c.accuracy)} m, altitude ${c.altitude}, heading ${c.heading}, speed ${c.speed}, ${Math.round((Date.now() - p.timestamp) / 1000)} s old` }, bad = e => document.title = `error ${e.code} ${e.message}`; go.onclick = () => { document.title = "asked"; navigator.geolocation.getCurrentPosition(good, bad, { timeout: 15000 }) }; addEventListener("keydown", async e => { if (e.key === "w") navigator.geolocation.watchPosition(good, bad); if (e.key === "q") document.title = (await navigator.permissions.query({ name: "geolocation" })).state })</script>' | Set-Content site\where.html -Encoding utf8
    $store = 'SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\location'
    function put($machine, $user, $desktop) { foreach ($x in @('HKLM:', $machine, ''), @('HKCU:', $user, ''), @('HKCU:', $desktop, '\NonPackaged')) { New-Item "$($x[0])\$store$($x[2])" -Force -ErrorAction SilentlyContinue | Out-Null; Set-ItemProperty "$($x[0])\$store$($x[2])" Value $x[1] }; Set-Service lfsvc -StartupType Manual; Restart-Service lfsvc -ErrorAction SilentlyContinue; Start-Sleep 2 }
    function buttons { @((window_of).FindAll($Scope::Descendants, (New-Object System.Windows.Automation.PropertyCondition $A::ControlTypeProperty, ([System.Windows.Automation.ControlType]::Button))) | ForEach-Object { $_.Current.Name }) -join ' | ' }
    # Windows 11 asks the user itself, over the whole screen, when location is off for the computer: on a screen of 1024x768 its Yes is at 364,462 and its No at 656,462.
    function windows_asks($say) { $f = [Hands]::Front(); if ($f -match '^(Hemoglobin|CASCADIA|Console)') { return "Windows doesn't ask" }; "Windows asks: $f"; shot "where-windows-$say"; $r = [Hands]::Place(); hands click ($(if ($say -eq 'yes') { 364 } else { 656 }) - $r.X) (462 - $r.Y) wait 3000 }
    put 'Deny' 'Allow' 'Allow'
    hands key ctrl+t wait 500 type 'http://127.0.0.1:8765/where.html' key enter wait 2000 click 160 160 wait 1500; title 'asked'; "buttons: $(buttons)"; shot 'where-asks'
    $yes = one 'Allow'; if ($yes) { $yes.GetCurrentPattern([System.Windows.Automation.InvokePattern]::Pattern).Invoke(); hands wait 3000 } else { 'nobody to say yes to' }
    windows_asks 'no'; title 'Windows says no'; shot 'where-off'; hands key q; title 'the permission'
    hands click 160 160 wait 3000; windows_asks 'yes'; hands wait 4000; title 'once more, and yes to Windows'; shot 'where-on'
    put 'Allow' 'Allow' 'Deny'; hands click 160 160 wait 3000; windows_asks 'no'; title 'not for desktop programs'
    put 'Allow' 'Allow' 'Allow'; hands click 160 160 wait 4000; title 'all on'; shot 'where-there'; hands key w wait 3000; title 'watched'; hands wait 5000; title 'five seconds later'
    $noted = { "$((Get-ChildItem "HKCU:\$store\NonPackaged" -ErrorAction SilentlyContinue | ForEach-Object { $k = Get-ItemProperty $_.PSPath; "$($_.PSChildName -replace '.*#') $($k.Value) start $($k.LastUsedTimeStart) stop $($k.LastUsedTimeStop)" }) -join '; ')" }
    "what Windows noted: $(& $noted)"; hands key ctrl+w wait 2500; "after its tab closed: $(& $noted)"; shot 'where-closed'; hands wait 15000; "15 s later: $(& $noted)"; shot 'where-closed-later'; hands wait 30000; "and 30 s after that: $(& $noted)"; shot 'where-closed-last'
}
if (part Folder) {
    # A website that takes a folder, by the chooser of Windows.
    '<!doctype html><html lang=en><title>Folder</title><input type=file webkitdirectory id=pick style="width:300px;height:60px"><script>pick.onchange = async () => document.title = "took " + (await Promise.all([...pick.files].map(async f => f.webkitRelativePath + ":" + (await f.text()).trim()))).sort().join(", "); pick.oncancel = () => document.title = "nobody took one"</script>' | Set-Content site\folder.html -Encoding utf8
    mkdir 'C:\Users\Public\Letters\inner' -Force | Out-Null; 'one' | Set-Content C:\Users\Public\Letters\one.txt -Encoding ascii; 'two' | Set-Content C:\Users\Public\Letters\inner\two.txt -Encoding ascii
    hands key ctrl+t wait 500 type 'http://127.0.0.1:8765/folder.html' key enter wait 2000 click 80 140 wait 2500; shot 'folder-chooser'; "in front: $([Hands]::Front())"; hands key escape wait 800; title 'escape'
    hands click 80 140 wait 2500 type 'C:\Users\Public\Letters' wait 800; shot 'folder-typed'; hands key enter wait 1500; shot 'folder-after'; "in front: $([Hands]::Front())"; if ([Hands]::Front() -match '32770') { hands key enter wait 1500 }; shot 'folder-asks'; . .github\probe\reader.ps1
    $go = (window_of).FindFirst($Scope::Descendants, (New-Object System.Windows.Automation.PropertyCondition $A::NameProperty, 'Upload this folder')); if ($go) { $go.GetCurrentPattern([System.Windows.Automation.InvokePattern]::Pattern).Invoke(); hands wait 1500 } else { 'nobody asks whether all of it goes' }
    title 'a folder'; shot 'folder-taken'; hands key ctrl+w wait 500
}
if (part Dialog) {
    mkdir C:\pics -Force | Out-Null; Copy-Item site\pic.png C:\pics\one.png; Copy-Item site\pic.png C:\pics\two.jpg; 'x' | Set-Content C:\pics\words.txt; 'a,b' | Set-Content C:\pics\table.csv
    hands click $in.pics wait 2500; shot 'dialog-first'; hands type 'C:\pics' key enter wait 1200; shot 'dialog-pictures'; hands type 'one.png' key enter wait 1000; title 'a picture'
    hands click $in.pics wait 2500; shot 'dialog-again'; hands key escape wait 500; hands click $in.sheet wait 2500; shot 'dialog-csv'; hands type 'table.csv' key enter wait 1000; title 'a table'
}
if (part Drags) {
    [Taker]::Shape('Hemoglobin', 0, 0, 545, 700); hands wait 800; "our window: $(place)"; open_more; [Taker]::Open(560, 120, 420, 420); $r = [Hands]::Place()
    function drags($what, $from) { hands down $from drag ($from[0] + 30) ($from[1] + 6) drag 480 300 wait 300; shot "drag-$what-out"; hands drag (760 - $r.X) (330 - $r.Y) wait 600; shot "drag-$what"; hands up 0 0 wait 900; "$what`: $([Taker]::Said())"; title "  the page" }
    drags 'link' $in.link; drags 'picture' $in.pic
    hands click $in.words 3 wait 1200; drags 'words' $in.words
    hands click $in.words wait 200 down $in.link drag 400 200 drag (760 - $r.X) (330 - $r.Y) wait 300 key escape wait 300 up 0 0 wait 500; "escaped: $([Taker]::Said())"; title '  the page'
    [Taker]::Close()
    mkdir C:\drop -Force | Out-Null; Start-Process explorer C:\drop; hands wait 3000; "the Explorer: $([Taker]::Put('CabinetWClass', 540, 60, 480, 560))"; hands wait 800
    foreach ($x in @('link', $in.link), @('picture', $in.pic)) { hands down $x[1] drag ($x[1][0] + 30) ($x[1][1] + 6) drag 480 300 drag (800 - $r.X) (400 - $r.Y) wait 800; shot "explorer-$($x[0])"; hands up 0 0 wait 2000 }
    shot 'explorer-after'; Get-ChildItem C:\drop | ForEach-Object { "$($_.Name) $($_.Length)" }; Get-ChildItem C:\drop\*.url | ForEach-Object { Get-Content $_ }; Get-ChildItem C:\drop\*.png | ForEach-Object { Get-Content $_ -Stream Zone.Identifier -ErrorAction SilentlyContinue }
    # A download, out of the list of them.
    . .github\probe\reader.ps1; [Hands]::Restore(); hands wait 600 key ctrl+l type 'http://127.0.0.1:8765/pic.png' key enter wait 1200 key ctrl+s wait 1800 key ctrl+j wait 900; shot 'downloads'; "downloads: $((Get-ChildItem ~\Downloads | ForEach-Object Name) -join ' ')"
    $row = (window_of).FindAll($Scope::Descendants, [System.Windows.Automation.Condition]::TrueCondition) | Where-Object { $_.Current.Name -like 'pic*.png*' -and $_.Current.ControlType -eq [System.Windows.Automation.ControlType]::Button } | Select-Object -Last 1
    if ($row) { $q = $row.Current.BoundingRectangle; "the row: $(line_of $row)"; Remove-Item C:\drop\*; $x0 = [int]($q.X - $r.X + 20); $y0 = [int]($q.Y - $r.Y + $q.Height / 2); hands down $x0 $y0 drag ($x0 + 25) ($y0 + 4) wait 200 drag 480 300 drag (800 - $r.X) (400 - $r.Y) wait 800; shot 'explorer-download'; hands up 0 0 wait 2000; "in the folder: $((Get-ChildItem C:\drop | ForEach-Object { "$($_.Name) $($_.Length)" }) -join ', ')" }
    [Taker]::End('CabinetWClass'); hands wait 800; [Hands]::Restore(); hands wait 500
    # A tab: out of its strip, over the bar of another window, and into nothing.
    hands key escape wait 200 key escape key ctrl+t wait 800 type 'http://127.0.0.1:8765/second.html' key enter wait 1200; shot 'two-tabs'
    hands down 320 18 drag 360 80 drag (700 - $r.X) (400 - $r.Y) wait 700; shot 'tab-out'; hands up 0 0 wait 2000; shot 'tab-its-window'; "its window: $(place)"; title 'it has'
    hands down 150 18 drag 150 90 wait 200; $h = [Hands]::Place(); hands drag (300 - $h.X) (30 - $h.Y) wait 700; shot 'tab-over-the-other'; hands up 0 0 wait 1500; shot 'tab-back'
    [Taker]::Shape('Hemoglobin', 26, 26, 989, 661); hands wait 800
}
if (part Spelling) {
    [Hands]::Restore(); open_more; hands click $in.t type 'This is a helo to the wrold and more ' text ([string][char]0x441 + [char]0x43B + [char]0x43E + [char]0x432 + [char]0x43E + ' ') wait 4000; shot 'spelling'; hands right ($in.t[0] + 60) ($in.t[1] - 30) wait 1500; shot 'spelling-menu'; hands key down wait 100 key enter wait 800; title 'right'; shot 'spelling-right'; hands key escape
}
if (part Links) {
    $app = 'Software\Clients\StartMenuInternet\Hemoglobin\Capabilities'; $exe = "$PWD\hemo.exe"
    foreach ($e in @('Software\Classes\HemoglobinPage', '', 'Web page'), @('Software\Classes\HemoglobinPage\shell\open\command', '', "`"$exe`" --link `"%1`""), @($app, 'ApplicationName', 'Hemoglobin'), @($app, 'ApplicationDescription', 'A web browser'), @("$app\URLAssociations", 'http', 'HemoglobinPage'), @("$app\URLAssociations", 'https', 'HemoglobinPage'), @("$app\FileAssociations", '.html', 'HemoglobinPage'), @("$app\FileAssociations", '.htm', 'HemoglobinPage'), @('Software\RegisteredApplications', 'Hemoglobin', $app)) { $k = [Microsoft.Win32.Registry]::CurrentUser.CreateSubKey($e[0]); $k.SetValue($e[1], $e[2]); $k.Close() }
    . .github\probe\reader.ps1; [Hands]::Changed()
    (one 'Menu').GetCurrentPattern([System.Windows.Automation.InvokePattern]::Pattern).Invoke(); hands wait 800; shot 'our-menu'
    $about = (window_of).FindAll($Scope::Descendants, [System.Windows.Automation.Condition]::TrueCondition) | Where-Object { $_.Current.Name -like 'About Hemo*' } | Select-Object -First 1; $about.GetCurrentPattern([System.Windows.Automation.InvokePattern]::Pattern).Invoke(); hands wait 1200; shot 'about'
    try { (one 'Open them here').GetCurrentPattern([System.Windows.Automation.InvokePattern]::Pattern).Invoke() } catch { "no such button: $_" }; hands wait 6000; shot 'windows-asks'; "in front: $([Hands]::Front())"
    $set = $A::RootElement.FindFirst($Scope::Descendants, (New-Object System.Windows.Automation.PropertyCondition $A::NameProperty, 'Set default')); if ($set) { $set.GetCurrentPattern([System.Windows.Automation.InvokePattern]::Pattern).Invoke() } elseif ([Environment]::OSVersion.Version.Build -ge 26100) { $r = [Hands]::Place(); hands click (742 - $r.X) (180 - $r.Y) }; hands wait 3500; shot 'chosen'
    foreach ($k in 'UserChoice', 'UserChoiceLatest', 'UserChoiceLatest\ProgId') { "$k`: $((Get-ItemProperty "HKCU:\Software\Microsoft\Windows\Shell\Associations\UrlAssociations\https\$k" -ErrorAction SilentlyContinue).ProgId)" }
    Get-Process SystemSettings -ErrorAction SilentlyContinue | Stop-Process; [Taker]::Front('Hemoglobin'); hands wait 1500; shot 'and-we-know'; hands key escape
}
if (part Contrast) {
    Start-Process 'C:\Windows\Resources\Ease of Access Themes\hcblack.theme'; hands wait 5000; shot 'high-contrast'; Get-Process SystemSettings -ErrorAction SilentlyContinue | Stop-Process; [Taker]::Front('Hemoglobin'); hands wait 1000; shot 'high-contrast-ours'
    Start-Process 'C:\Windows\Resources\Themes\aero.theme'; hands wait 5000; Get-Process SystemSettings -ErrorAction SilentlyContinue | Stop-Process; [Taker]::Front('Hemoglobin'); hands wait 1000
}
if (part Letters) {
    Copy-Item .github\probe\letters.html site\letters.html; "screens: $([Glass]::All()); now: $([Glass]::Set(1920, 1080))"; hands wait 2500
    $tuner = "HKCU:\Software\Microsoft\Avalon.Graphics\$(([System.Windows.Forms.Screen]::PrimaryScreen.DeviceName) -replace '^\\\\\.\\')"
    "tuned for all: $(Get-ItemProperty ($tuner -replace '^HKCU', 'HKLM') -ErrorAction SilentlyContinue | Out-String) for the user: $(Get-ItemProperty $tuner -ErrorAction SilentlyContinue | Out-String)"; "DirectWrite: $([Write]::Says())"
    function edge($name) { $edge = "$env:TEMP\edge-$name"; Start-Process 'C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe' "--user-data-dir=$edge --no-first-run --no-default-browser-check --disable-features=msEdgeWelcomePage --kiosk http://127.0.0.1:8765/letters.html --edge-kiosk-type=fullscreen"; hands wait 8000; shot "letters-edge-$name"; Get-Process msedge -ErrorAction SilentlyContinue | Stop-Process -Force; hands wait 800 }
    foreach ($k in 0, 2) {
        [Hands]::Scale($k); hands wait 2500; edge $k; [Taker]::Front('Hemoglobin')
        hands key ctrl+l type 'http://127.0.0.1:8765/letters.html' key enter wait 1200 key f11 wait 1800; shot "letters-ours-$k"; title "ours at $k"; hands key f11 wait 1000
    }
    [Hands]::Scale(0); hands wait 1500
    # As somebody has it who went through the tuner for ClearType: gamma, contrast and level.
    foreach ($t in @(1000, 0, 100), @(1800, 0, 100), @(1000, 100, 100), @(2200, 100, 100), @(1800, 200, 100), @(1800, 50, 0)) {
        $null = New-Item $tuner -Force; $i = 0; foreach ($key in 'GammaLevel', 'EnhancedContrastLevel', 'ClearTypeLevel') { Set-ItemProperty $tuner $key $t[$i] -Type DWord; $i++ }; Set-ItemProperty $tuner PixelStructure 1 -Type DWord
        "tuned to $t`: DirectWrite: $([Write]::Says())"; edge ($t -join '-')
    }
    Remove-Item $tuner -Recurse -ErrorAction SilentlyContinue
    "back: $([Glass]::Set(1024, 768))"; hands wait 2000
}
if (part Sheets) {
    . .github\probe\reader.ps1; "now: $([Glass]::Set(1920, 1080))"; hands wait 2500
    '<!doctype html><html lang=en><meta charset=utf-8><title>Fields</title><style>body { font: 16px system-ui; margin: 24px } p { margin: 12px 0 }</style><p><input type=date id=date value=2026-12-27> <input type=time id=time value=05:00> <input type=color id=color value="#cc3355"> <select id=pick><option>Monday<option>Tuesday<option>Wednesday</select></p><p><button id=alert onclick="alert(`Something happened`)">Alert</button> <button id=prompt onclick="prompt(`What is your name?`, `Ada`)">Prompt</button> <button id=where onclick="navigator.geolocation.getCurrentPosition(() => {}, () => {})">Where</button> <input list=l id=list><datalist id=l><option>Apple<option>Banana</datalist></p><form action="/second.html"><input id=user name=user autocomplete=username value=ada> <input id=word type=password autocomplete=current-password value=secret123> <button id=sign>Sign in</button></form><script>addEventListener("keydown", e => e.key === "F9" && setTimeout(() => document.title = "at " + [...document.querySelectorAll("[id]")].map(e => { const r = e.getBoundingClientRect(); return `${e.id} ${Math.round((r.x + Math.min(r.width / 2, 40)) * devicePixelRatio)} ${Math.round((r.y + r.height / 2) * devicePixelRatio)}` }).join(" "), 200))</script>' | Set-Content site\fields.html -Encoding utf8

    foreach ($k in 0, 1, 2) {
        [Hands]::Scale($k); hands wait 2500; $size = @('100', '125', '150')[$k]; $z = @(1, 1.25, 1.5)[$k]
        hands key ctrl+t wait 900; shot "new-tab-$size"; hands type 'taskz' wait 800; shot "address-$size"; hands key escape key ctrl+w wait 500
        foreach ($what in 'Bookmarks', 'History', 'Downloads', 'Passwords', 'Clear history', 'Search engine', 'Find in page', 'Let an agent', 'Print', 'About') {
            (one 'Menu').GetCurrentPattern([System.Windows.Automation.InvokePattern]::Pattern).Invoke(); hands wait 600; if ($what -eq 'Bookmarks') { shot "menu-$size" }
            $it = (window_of).FindAll($Scope::Descendants, (New-Object System.Windows.Automation.PropertyCondition $A::ControlTypeProperty, ([System.Windows.Automation.ControlType]::MenuItem))) | Where-Object { $_.Current.Name -like "$what*" } | Select-Object -First 1
            if (-not $it -or -not $it.Current.IsEnabled) { "no $what"; hands key escape wait 300; continue }
            $it.GetCurrentPattern([System.Windows.Automation.InvokePattern]::Pattern).Invoke(); hands wait $(if ($what -eq 'Print') { 3000 } else { 1300 }); shot "$($what -replace ' ', '-')-$size"; hands key escape wait 400
        }
        # The tabs at the side, put away and back on top.
        hands key ctrl+shift+s wait 1000; shot "side-$size"; hands key ctrl+shift+s wait 900; shot "side-away-$size"; hands move 2 300 by 1 0 wait 900; shot "side-over-$size"; hands move 600 400 key f10 wait 700; shot "menu-by-f10-$size"
        try { (window_of).FindAll($Scope::Descendants, (New-Object System.Windows.Automation.PropertyCondition $A::ControlTypeProperty, ([System.Windows.Automation.ControlType]::MenuItem))) | Where-Object { $_.Current.Name -like 'Tabs on top*' } | Select-Object -First 1 | ForEach-Object { $_.GetCurrentPattern([System.Windows.Automation.InvokePattern]::Pattern).Invoke() }; hands wait 900 } catch { "$_" }
        hands key f12 wait 2000; shot "tools-$size"; hands key f12 wait 600
        try { (one 'About this site').GetCurrentPattern([System.Windows.Automation.InvokePattern]::Pattern).Invoke(); hands wait 800; shot "site-$size"; hands key escape wait 300 } catch { "$_" }
        hands key ctrl+l type 'http://127.0.0.1:8765/fields.html' key enter wait 1500 key f9 wait 800; $said = [Hands]::Title() -split ' '; $f = @{}; for ($i = 1; $i + 2 -lt $said.Count; $i += 3) { if ($said[$i + 1] -match '^\d+$') { $f[$said[$i]] = @([int]$said[$i + 1], ([int]$said[$i + 2] + [int](81 * $z))) } }
        foreach ($what in 'date', 'time', 'color', 'pick', 'alert', 'prompt', 'where', 'list') { if ($f[$what]) { hands click $f[$what] wait 900; if ($what -eq 'list') { hands type 'a' wait 500 }; shot "$what-$size"; hands key escape wait 400 } }
        if ($f.sign) { hands click $f.sign wait 1300; shot "save-password-$size"; hands key escape wait 300 }
        hands key ctrl+l type 'nobody.invalid' key enter wait 2500; shot "no-server-$size"; hands key alt+left wait 800; hands right 300 400 wait 600; shot "page-menu-$size"; hands key escape wait 300; hands right 150 18 wait 600; shot "tab-menu-$size"; hands key escape wait 300
    }
    [Hands]::Scale(0); hands wait 1500; $null = [Glass]::Set(1024, 768); hands wait 2000
}
if (part Place) {
    function again { $r = [Hands]::Place(); hands click ($r.Width - 23) 18; $ended = $hemo.WaitForExit(5000); $script:hemo = Start-Process .\hemo.exe 'http://127.0.0.1:8765/' -PassThru -NoNewWindow -RedirectStandardOutput out\hemo.txt -RedirectStandardError out\hemo-errors.txt; $null = $hemo.Handle; hands wait 2500; "ended: $ended, and it is at $(place)" }
    [Hands]::Restore(); hands wait 400 key escape wait 200 key escape wait 200; "it is at $(place)"; hands down 500 18 drag 380 90 up 380 90 wait 500; "moved: $(place)"; again
    hands click 600 18 2 wait 800; "large: $(place)"; again; hands click 600 18 2 wait 800; "no longer large: $(place)"
    hands down 500 18 drag 380 700 up 380 700 wait 500; "half below the screen: $(place)"; again; shot 'place'; hands by 1 1 key ctrl+n wait 2000; "a second window: $(place)"; shot 'place-two'; hands key ctrl+shift+w wait 800
}
if (part Jumps) {
    # A right click on our button in the task bar, and what is in its menu. Places count from our window, so they are taken off again.
    . .github\probe\reader.ps1
    function at_middle($e) { $r = $e.Current.BoundingRectangle; $o = [Hands]::Place(); @([int]($r.X + $r.Width / 2 - $o.X), [int]($r.Y + $r.Height / 2 - $o.Y)) }
    Get-ChildItem "$env:APPDATA\Microsoft\Windows\Recent\CustomDestinations" -ErrorAction SilentlyContinue | ForEach-Object { "list: $($_.Name) $($_.Length) of $($_.LastWriteTime)" }
    foreach ($what in 'New window', 'New private window') {
        $bar = $A::RootElement.FindFirst($Scope::Children, (New-Object System.Windows.Automation.PropertyCondition $A::ClassNameProperty, 'Shell_TrayWnd'))
        # Other names on Windows 2022, where the button lies deeper.
        $own = $bar.FindAll($Scope::Descendants, (New-Object System.Windows.Automation.PropertyCondition $A::ControlTypeProperty, ([System.Windows.Automation.ControlType]::Button))) | Where-Object { $_.Current.Name -like '*Hemoglobin*' } | Select-Object -First 1
        if (-not $own) { $r = [Hands]::Place(); "by its place on Windows 2022"; $m = @((637 - $r.X), (748 - $r.Y)) } else { "our button: '$($own.Current.Name)'"; $m = at_middle $own }
        # Its first entry has the keyboard on Windows 2025, and on 2022 the last one.
        hands right $m[0] $m[1] wait 1800; shot "task-bar-$($what -replace ' ', '-')"
        if ([Environment]::OSVersion.Version.Build -lt 26100) { hands key home wait 200 }; if ($what -like '*private*') { hands key down wait 200 }; hands key enter wait 3000; shot "after-$($what -replace ' ', '-')"
        "windows: $(($A::RootElement.FindAll($Scope::Children, (New-Object System.Windows.Automation.PropertyCondition $A::ClassNameProperty, 'Hemoglobin')) | ForEach-Object { $_.Current.Name }) -join ' | ')"; "in front: $([Hands]::Front())"
        hands key ctrl+shift+w wait 900
    }
}
if (part Alarm) {
    # Whether the firewall of Windows asks people something when a page begins a call, with its settings as on the computers of people: these machines have others.
    Get-NetFirewallProfile | Format-Table Name, Enabled, NotifyOnListen, DefaultInboundAction | Out-String
    Set-NetFirewallProfile -All -Enabled True -NotifyOnListen True -DefaultInboundAction Block -ErrorAction SilentlyContinue; Get-NetFirewallProfile | Format-Table Name, Enabled, NotifyOnListen, DefaultInboundAction | Out-String
    function ours { @(Get-NetFirewallApplicationFilter | Where-Object { $_.Program -match 'hemo|python|asks' } | ForEach-Object { $f = $_; $r = Get-NetFirewallRule -AssociatedNetFirewallApplicationFilter $f; "$($r.DisplayName) $($r.Direction) $($r.Action) $($f.Program)" }) -join '; ' }
    "rules before: $(ours)"
    '<!doctype html><title>A call</title><p>Hello<script>(async () => { const p = window.p = new RTCPeerConnection; p.createDataChannel("x"); await p.setLocalDescription(await p.createOffer()); setTimeout(() => document.title = "gathered " + p.iceGatheringState + " " + (p.localDescription.sdp.match(/a=candidate/g) ?? []).length, 2500) })()</script>' | Set-Content site\call.html -Encoding ascii
    hands key ctrl+l type 'http://127.0.0.1:8765/call.html' key enter wait 6000; title 'a page that begins a call'; shot 'alarm'
    "windows: $(@(Get-Process | Where-Object MainWindowTitle | ForEach-Object { "$($_.Name) '$($_.MainWindowTitle)'" }) -join ', ')"; "rules after: $(ours)"; "who listens: $((netstat -ano -p udp | Select-String "\s$($hemo.Id)$" | ForEach-Object { $_.Line.Trim() }) -join ' | ')"
    # So that it is known what the alarm looks like: a program that listens for TCP as a server does.
    Copy-Item (Get-Command python).Source C:\asks.exe -ErrorAction SilentlyContinue; $p = Start-Process python '-m http.server 8799 --bind 0.0.0.0 --directory site' -PassThru -WindowStyle Hidden; hands wait 5000; shot 'alarm-of-another'; "windows: $(@(Get-Process | Where-Object MainWindowTitle | ForEach-Object { "$($_.Name) '$($_.MainWindowTitle)'" }) -join ', ')"; "rules after that: $(ours)"; Stop-Process $p
}
if (part Names) {
    # Two browsers of this computer talk over a data channel, and find each other only by their names in the local network.
    function js($session, $text) { (& .\hemo.exe --session $session eval $text 2>&1 | Out-String).Trim().Trim('"') }
    foreach ($n in 'one', 'two') { $null = & .\hemo.exe --session $n open 'http://127.0.0.1:8765/second.html' 2>&1 }
    $gather = 'await new Promise(d => { if (p.iceGatheringState === `complete`) d(); p.onicegatheringstatechange = () => p.iceGatheringState === `complete` && d(); setTimeout(d, 4000) }); return btoa(JSON.stringify(p.localDescription))'
    $offer = js one "(async () => { const p = window.p = new RTCPeerConnection; const c = window.c = p.createDataChannel('x'); window.said = 'nothing'; c.onopen = () => c.send('hello'); c.onmessage = e => said = e.data; await p.setLocalDescription(await p.createOffer()); $gather })()"
    $plain = [Text.Encoding]::UTF8.GetString([Convert]::FromBase64String($offer)); "candidates: $(([regex]::Matches($plain, 'candidate:[^\\]*') | ForEach-Object { $_.Value }) -join ' | ')"
    "who listens at 5353: $((netstat -ano -p udp | Select-String ':5353 ' | ForEach-Object { ($_ -split '\s+')[-1] } | Sort-Object -Unique | ForEach-Object { "$_ $((Get-Process -Id $_ -ErrorAction SilentlyContinue).Name)" }) -join ', ')"
    $name = [regex]::Match($plain, '[0-9a-f-]{36}\.local').Value; "Windows says of $name`: $((Resolve-DnsName $name -Type A -ErrorAction SilentlyContinue | ForEach-Object { $_.IPAddress }) -join ' ')"
    $answer = js two "(async () => { const p = window.p = new RTCPeerConnection; p.ondatachannel = e => { window.c = e.channel; c.onmessage = m => c.send('heard ' + m.data) }; await p.setRemoteDescription(JSON.parse(atob('$offer'))); await p.setLocalDescription(await p.createAnswer()); $gather })()"
    "they talk: $(js one "(async () => { await p.setRemoteDescription(JSON.parse(atob('$answer'))); await new Promise(d => setTimeout(d, 6000)); return p.iceConnectionState + ', ' + p.connectionState + ', ' + said })()")"
    foreach ($n in 'one', 'two') { $null = & .\hemo.exe --session $n quit 2>&1 }
}
if (part Snap) {
    # Where a window is after Win and an arrow, and after it was put away and brought back: ours beside that of Notepad.
    Start-Process notepad; Start-Sleep 2
    foreach ($place in @(60, 60, 800, 560), @(43, 75, 989, 661), @(43, 20, 989, 661)) {
        foreach ($kind in 'Notepad', 'Hemoglobin') {
            $w = [Spot]::Get($kind); $null = [Spot]::ShowWindow($w, 9); $null = [Spot]::SetWindowPos($w, [IntPtr]::Zero, $place[0], $place[1], $place[2], $place[3], 4); $null = [Spot]::SetForegroundWindow($w); Start-Sleep -Milliseconds 900
            $said = "$kind`: at first $([Spot]::At($kind))"; keys key win+left wait 1500 key escape wait 700; $said += "; win+left $([Spot]::At($kind))"; shot "snap-$kind"
            $null = [Spot]::PostMessageW($w, 0x112, [IntPtr]0xF020, [IntPtr]::Zero); Start-Sleep -Milliseconds 900; $null = [Spot]::ShowWindow($w, 9); Start-Sleep -Milliseconds 900; "$said; put away and back $([Spot]::At($kind))"
        }
    }
    Get-Process notepad -ErrorAction SilentlyContinue | Stop-Process
}
if (part Pull) {
    # A window that is snapped to the left half and pulled off by its bar gets its old size back, unless one goes along the upper edge: Notepad, and ours.
    Start-Process notepad; Start-Sleep 2
    foreach ($to in @(420, 60), @(500, 36), @(500, 14)) {
        foreach ($kind in 'Notepad', 'Hemoglobin') {
            $w = [Spot]::Get($kind); $null = [Spot]::ShowWindow($w, 9); $null = [Spot]::SetWindowPos($w, [IntPtr]::Zero, 60, 20, 800, 560, 4); $null = [Spot]::SetForegroundWindow($w); Start-Sleep -Milliseconds 900
            keys key win+left wait 1500 key escape wait 700; $said = "pull to $to, $kind`: snapped $([Spot]::At($kind))"
            [Spot]::Go(320, 40, 320, 14); [Spot]::Mouse(2); [Spot]::Go(320, 14, $to[0], $to[1]); $said += "; held $([Spot]::At($kind))"; [Spot]::Mouse(4); Start-Sleep -Milliseconds 700; "$said; let go $([Spot]::At($kind))"; shot "pull-$kind-$($to[1])"
        }
    }
    Get-Process notepad -ErrorAction SilentlyContinue | Stop-Process
}
if (part Devices) {
    # The microphone, which hears what the pretend sound card plays, and a camera that only pretends (github.com/smourier/VCamSample, for Windows 11 and Server 2025): the question, what comes of it, what Windows notes about who uses them, and its own no.
    . .github\probe\reader.ps1
    if ([Environment]::OSVersion.Version.Build -ge 26100) {
        git clone -q --depth 1 https://github.com/smourier/VCamSample C:\vcam 2>&1 | Out-Null
        $ms = & "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe" -latest -requires Microsoft.Component.MSBuild -find 'MSBuild\**\Bin\MSBuild.exe' | Select-Object -First 1
        & $ms C:\vcam\VCamSample.sln -t:restore -p:RestorePackagesConfig=true -v:minimal 2>&1 | Out-File out\vcam-build.txt; & $ms C:\vcam\VCamSample.sln -p:Configuration=Release -p:Platform=x64 -m -v:minimal 2>&1 | Out-File out\vcam-build.txt -Append
        $null = Start-Process regsvr32 '/s C:\vcam\x64\Release\VCamSampleSource.dll' -Wait -PassThru; Start-Process C:\vcam\x64\Release\VCamSample.exe -WindowStyle Minimized; Start-Sleep 6; [Hands]::Restore(); hands wait 600
        "the camera: $((Get-Process VCamSample -ErrorAction SilentlyContinue).MainWindowTitle)"
    }
    @'
<!doctype html><html lang=en><meta charset=utf-8><title>Devices</title><style>body { font: 16px system-ui; margin: 24px } video { width: 480px; height: 270px; background: #ddd }</style>
<p><button id=ear>Hear me</button> <button id=eye>See me</button> <button id=over>End it</button> <button id=both>Both, twice</button> <button id=call>Call</button> <button id=echo>Echo</button></p><video id=v autoplay muted playsinline></video><canvas id=c width=16 height=9 hidden></canvas><pre id=out></pre>
<script>
let s; const say = x => { out.textContent += x + '\n'; document.title = x }, wait = ms => new Promise(d => setTimeout(d, ms))
const get = async what => { const from = performance.now(); s = await navigator.mediaDevices.getUserMedia(what); const t = s.getTracks()[0]; t.onended = () => say(t.kind + ' ended'); out.textContent += `${t.label} ${JSON.stringify(t.getSettings())} after ${Math.round(performance.now() - from)} ms\n` }
const list = async when => { out.textContent += when + ': ' + (await navigator.mediaDevices.enumerateDevices()).map(x => `${x.kind} "${x.label}"`).join(', ') + '\n' }
const tries = f => async () => { try { await f() } catch (e) { say(`${e.name}: ${e.message}`) } }
ear.onclick = tries(async () => {
  await list('before'); await get({ audio: { echoCancellation: false, noiseSuppression: false, autoGainControl: false } }); await list('after')
  const x = new AudioContext, a = x.createAnalyser(); a.fftSize = 8192; x.createMediaStreamSource(s).connect(a); await x.resume()
  const loudest = () => { const f = new Float32Array(a.frequencyBinCount); a.getFloatFrequencyData(f); let m = 0; f.forEach((y, i) => { if (y > f[m]) m = i }); return `${Math.round(m * x.sampleRate / a.fftSize)} Hz at ${Math.round(f[m])} dB` }
  await wait(1500); const quiet = loudest(), o = x.createOscillator(); o.frequency.value = 880; o.connect(x.destination); o.start(); await wait(2500); say(`heard ${loudest()}, before ${quiet}`); o.stop()
})
eye.onclick = tries(async () => {
  await get({ video: { width: 1280, height: 720 } }); v.srcObject = s; await new Promise(d => v.onplaying = d)
  let n = 0; const count = () => { n++; v.requestVideoFrameCallback(count) }; v.requestVideoFrameCallback(count); const from = performance.now(); await wait(4000)
  const g = c.getContext('2d'); g.drawImage(v, 0, 0, 16, 9); const d = g.getImageData(0, 0, 16, 9).data, sum = [0, 0, 0]; for (let i = 0; i < d.length; i++) if (i % 4 < 3) sum[i % 4] += d[i] / 144
  say(`saw ${v.videoWidth}x${v.videoHeight}, ${(n * 1000 / (performance.now() - from)).toFixed(1)} a second, mean ${sum.map(Math.round)}`)
})
both.onclick = tries(async () => {
  const what = { audio: true, video: { width: 640, height: 480 } }, came = []
  for (const x of [1, 2, 3]) { const from = performance.now(); s = await navigator.mediaDevices.getUserMedia(what); came.push(`${s.getTracks().map(t => t.kind)} after ${Math.round(performance.now() - from)} ms`); if (x < 3) s.getTracks().forEach(t => t.stop()) }
  v.srcObject = s; await new Promise(d => v.onplaying = d); say(`both: ${came.join(', ')}; plays ${v.videoWidth}x${v.videoHeight}`)
})
call.onclick = tries(async () => {
  let eye = true; const plain = { echoCancellation: false, noiseSuppression: false, autoGainControl: false }
  try { s = await navigator.mediaDevices.getUserMedia({ audio: plain, video: { width: 640, height: 480 } }) } catch { eye = false; s = await navigator.mediaDevices.getUserMedia({ audio: plain }) }
  const from = performance.now(), a = window.a = new RTCPeerConnection, b = window.b = new RTCPeerConnection, got = new MediaStream; let n = 0
  a.onicecandidate = e => b.addIceCandidate(e.candidate); b.onicecandidate = e => a.addIceCandidate(e.candidate); b.ontrack = e => got.addTrack(e.track)
  s.getTracks().forEach(t => a.addTrack(t, s))
  await a.setLocalDescription(); await b.setRemoteDescription(a.localDescription); await b.setLocalDescription(); await a.setRemoteDescription(b.localDescription)
  if (eye) { v.srcObject = new MediaStream(got.getVideoTracks()); await new Promise(d => v.onplaying = d); const count = () => { n++; v.requestVideoFrameCallback(count) }; v.requestVideoFrameCallback(count) } else await new Promise(d => { b.onconnectionstatechange = () => b.connectionState === 'connected' && d(); setTimeout(d, 5000) })
  const there = Math.round(performance.now() - from), x = new AudioContext, f = x.createAnalyser(), o = x.createOscillator(); f.fftSize = 8192; x.createMediaStreamSource(new MediaStream(got.getAudioTracks())).connect(f); await x.resume(); await wait(1000)
  o.frequency.value = 880; o.connect(x.destination); o.start(); const m = n, begin = performance.now(); await wait(4000)
  const all = new Float32Array(f.frequencyBinCount); f.getFloatFrequencyData(all); let best = 0; all.forEach((y, i) => { if (y > all[best]) best = i }); o.stop()
  const stats = [...(await b.getStats()).values()].filter(x => x.type === 'inbound-rtp').map(x => `${x.kind} ${x.packetsReceived} packets, ${x.packetsLost} lost`)
  say(`call: ${a.connectionState} after ${there} ms, ${eye ? `sees ${v.videoWidth}x${v.videoHeight}, ${((n - m) * 1000 / (performance.now() - begin)).toFixed(1)} a second, ` : ''}hears ${Math.round(best * x.sampleRate / f.fftSize)} Hz at ${Math.round(all[best])} dB; ${stats.join('; ')}`)
})
echo.onclick = tries(async () => {
  // Noise that swells as speech does comes out of the loudspeakers. How much of it is in what the page hears of the microphone, in the last of ten seconds?
  const level = async what => {
    s = await navigator.mediaDevices.getUserMedia({ audio: what })
    const x = new AudioContext, f = x.createAnalyser(), from = x.createBufferSource(), sound = x.createBuffer(1, 48000 * 11, 48000), all = sound.getChannelData(0); let low = 0
    for (let i = 0; i < all.length; i++) { low += 0.2 * (Math.random() * 2 - 1 - low); all[i] = 0.5 * low * Math.max(0, Math.sin(i / 48000 * Math.PI * 3.1)) }
    f.fftSize = 32768; x.createMediaStreamSource(s).connect(f); from.buffer = sound; from.connect(x.destination); await x.resume(); from.start(); await wait(10000)
    const heard = new Float32Array(f.fftSize); f.getFloatTimeDomainData(heard); let sum = 0; for (const y of heard) sum += y * y
    s.getTracks().forEach(t => t.stop()); x.close(); return `${(10 * Math.log10(sum / heard.length + 1e-12)).toFixed(1)} dB`
  }
  say(`echo: ${await level({ echoCancellation: false, noiseSuppression: false, autoGainControl: false })} as it is, ${await level({ echoCancellation: true, noiseSuppression: false, autoGainControl: false })} without echo, ${await level(true)} without echo and noise`)
})
over.onclick = () => { s.getTracks().forEach(t => t.stop()); v.srcObject = null; say('ended') }
</script>
'@ | Set-Content site\devices.html -Encoding utf8
    function press($name) { $e = one $name; if ($e) { $e.GetCurrentPattern([System.Windows.Automation.InvokePattern]::Pattern).Invoke() } else { "there is no $name" } }
    function users($what) { "Windows on who uses the $what`: $((Get-ChildItem "HKCU:\Software\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\$what\NonPackaged" -ErrorAction SilentlyContinue | ForEach-Object { $p = Get-ItemProperty $_.PSPath; "$(($_.PSChildName -split '#')[-1]) since $($p.LastUsedTimeStart -gt 0), $(if ($p.LastUsedTimeStop -eq 0) { 'now' } else { 'no longer' })" }) -join '; ')" }
    function said { ((one 'Devices' (window_of)) | Out-Null); hands key ctrl+a wait 200 key ctrl+c wait 400; (Get-Clipboard -Raw) -replace "`r?`n", ' | ' }
    # The switches on the page of the settings that is open now, as somebody finds them who came there by our button.
    function switches($what, $to) {
        $w = $A::RootElement.FindFirst($Scope::Children, (New-Object System.Windows.Automation.PropertyCondition $A::NameProperty, 'Settings')); if (-not $w) { return 'there are no settings' }
        foreach ($round in 1, 2) {
            foreach ($e in $w.FindAll($Scope::Descendants, (New-Object System.Windows.Automation.PropertyCondition $A::IsTogglePatternAvailableProperty, $true))) {
                if ($e.Current.Name -notmatch 'apps (to )?access' -or -not $e.Current.IsEnabled) { continue }
                $t = $e.GetCurrentPattern([System.Windows.Automation.TogglePattern]::Pattern); if ("$($t.Current.ToggleState)" -ne $to -and ($to -eq 'On' -or $e.Current.Name -match 'desktop')) { $t.Toggle(); Start-Sleep -Milliseconds 900; "  $($e.Current.Name): $($t.Current.ToggleState)" }
            }
        }
    }
    function away { Get-Process SystemSettings -ErrorAction SilentlyContinue | Stop-Process -Force; [Hands]::Restore(); hands wait 700 }
    hands key ctrl+l type 'http://127.0.0.1:8765/devices.html' key enter wait 1500
    foreach ($x in @('Hear me', 'microphone', 'microphone', 6500), @('See me', 'camera', 'webcam', 8000)) {
        press $x[0]; hands wait 2500; press 'Allow'; hands wait 2500; title "$($x[1]), as Windows has it"; shot "$($x[1])-first"
        press 'Open its settings'; hands wait 4000; switches $x[2] 'On'; shot "$($x[1])-settings"; away
        press $x[0]; hands wait $x[3]; title "$($x[1]), once Windows lets us"; shot "$($x[1])-runs"; users $x[2]
        Start-Process "ms-settings:privacy-$($x[2])"; hands wait 4000; switches $x[2] 'Off'; hands wait 3000; shot "$($x[1])-taken"; title "$($x[1]), taken away while it runs"; users $x[2]; switches $x[2] 'On'; away
        press 'End it'; hands wait 700; press $x[0]; hands wait $x[3]; title "$($x[1]), given again"; press 'End it'; hands wait 1500; users $x[2]; shot "$($x[1])-over"
    }
    press 'Both, twice'; hands wait 9000; title 'both'; shot 'both'; press 'End it'; hands wait 1500; foreach ($x in 'microphone', 'webcam') { users $x }
    # The pretend camera draws its pictures in our process, on the thread that has it. What we do ourselves is on the others.
    function threads { $all = @{}; (Get-Process -Id $hemo.Id).Threads | ForEach-Object { $all[$_.Id] = $_.TotalProcessorTime.TotalMilliseconds }; $all }
    $first = ((Get-Process -Id $hemo.Id).Threads | Sort-Object StartTime | Select-Object -First 1).Id; $before = threads; press 'Call'; hands wait 14000; title 'a call'; shot 'call'; $after = threads
    "ms of the processor in 14 s: $(($after.Keys | ForEach-Object { [pscustomobject]@{ Id = $_; Ms = $after[$_] - [double]$before[$_] } } | Where-Object Ms -gt 50 | Sort-Object Ms -Descending | ForEach-Object { "$([int]$_.Ms)$(if ($_.Id -eq $first) { ' (the browser itself)' })" }) -join ', ')"; press 'End it'; hands wait 1000
    press 'Echo'; hands wait 33000; title 'the echo'
    "the page: $(said)"; "it has $([Hands]::Things())"; Get-Content out\hemo-errors.txt
}
if (part Kept) {
    # win-next.sh: what a released version leaves of tabs, pins, bookmarks, history and of what websites keep, opened by builds that aren't out yet, each with a copy of its own, as after an update.
    . .github\probe\reader.ps1
    @'
<!doctype html><title>kept</title><h1>Kept</h1><script>
(async () => {
  const was = [localStorage.was, document.cookie, (await caches.has('c')) && 'cache', await new Promise(d => { const r = indexedDB.open('d', 1); r.onupgradeneeded = () => r.result.createObjectStore('s'); r.onsuccess = () => { const g = r.result.transaction('s').objectStore('s').get('k'); g.onsuccess = () => { d(g.result); r.result.transaction('s', 'readwrite').objectStore('s').put('database', 'k') } }; r.onerror = () => d('no database') }), (await navigator.serviceWorker.getRegistration()) && 'worker'].filter(x => x)
  localStorage.was = 'before'; document.cookie = 'a=1; max-age=99999'; await (await caches.open('c')).put('/x', new Response('y')); await navigator.serviceWorker.register('/keeps.js'); document.title = `kept ${was.join(' ') || 'nothing'}.`
})()
</script>
'@ | Set-Content site\kept.html -Encoding ascii; '// nothing' | Set-Content site\keeps.js -Encoding ascii
    '<!doctype html><title>login</title><form action="/welcome.html"><input id=n name=name autocomplete=username aria-label="Who"><input id=p name=password type=password autocomplete=current-password><button>Sign in</button></form><script>setInterval(() => document.title = `login ${n.value}/${p.value}`, 300)</script>' | Set-Content site\login.html -Encoding ascii
    '<!doctype html><title>welcome</title><h1>Welcome</h1>' | Set-Content site\welcome.html -Encoding ascii
    '<!doctype html><title>long</title><h1>Long</h1><div style="height: 5000px"></div><p>The end</p><script>const say = () => document.title = "long " + Math.round(scrollY); addEventListener("scroll", say); setTimeout(say, 1500)</script>' | Set-Content site\long.html -Encoding ascii
    foreach ($x in 'pinme', 'faveme') { "<!doctype html><title>$x</title><h1>$x</h1>" | Set-Content "site\$x.html" -Encoding ascii }
    function kinds($kind) { @((window_of).FindAll($Scope::Descendants, (New-Object System.Windows.Automation.PropertyCondition $A::ControlTypeProperty, ([System.Windows.Automation.ControlType]::$kind)))) }
    function tabs_of { (kinds 'TabItem' | ForEach-Object { $_.Current.Name }) -join ' | ' }
    function row($name) { kinds 'TabItem' | Where-Object { $_.Current.Name -like "*$name*" } | Select-Object -First 1 }
    function of_row($name, $item) {
        $e = row $name; if (-not $e) { return "no row $name" }
        $r = $e.Current.BoundingRectangle; $p = [Hands]::Place(); hands right ([int]($r.X + 40 - $p.X)) ([int]($r.Y + $r.Height / 2 - $p.Y)) wait 700
        $i = kinds 'MenuItem' | Where-Object { $_.Current.Name -eq $item } | Select-Object -First 1
        if ($i) { $i.GetCurrentPattern([System.Windows.Automation.InvokePattern]::Pattern).Invoke(); hands wait 700; "$name`: $item" } else { "$name has no $item but $((kinds 'MenuItem' | ForEach-Object { $_.Current.Name }) -join ', ')"; hands key escape }
    }
    function click_on($kind, $name) { $e = kinds $kind | Where-Object { $_.Current.Name -eq $name } | Select-Object -First 1; if ($e) { $r = $e.Current.BoundingRectangle; $p = [Hands]::Place(); hands click ([int]($r.X + $r.Width / 2 - $p.X)) ([int]($r.Y + $r.Height / 2 - $p.Y)) wait 1200 } else { "no $kind $name" } }
    function go_to($name) { $e = row $name; if ($e) { $r = $e.Current.BoundingRectangle; $p = [Hands]::Place(); hands click ([int]($r.X + 40 - $p.X)) ([int]($r.Y + $r.Height / 2 - $p.Y)) wait 2200 } else { "no row $name" } }
    function ends { $r = [Hands]::Place(); hands click ($r.Width - 23) 18; "it ended: $($script:hemo.WaitForExit(20000)), status $($script:hemo.ExitCode)" }
    "it is $(.\hemo.exe --version)"
    foreach ($x in 'kept', 'long', 'second', 'pinme', 'faveme') { hands key ctrl+t wait 500 type "http://127.0.0.1:8765/$x.html" key enter wait 1300; if ($x -eq 'long') { hands key end wait 900 }; if ($x -eq 'second') { hands key ctrl+d wait 900 key escape wait 300 } }
    hands key ctrl+t wait 500 type 'http://127.0.0.1:8765/login.html' key enter wait 1500 key tab type 'ada' key tab type 'secret7' key enter wait 2500; shot 'kept-offer'
    $e = kinds 'Button' | Where-Object { $_.Current.Name -eq 'Save' } | Select-Object -First 1; if ($e) { $e.GetCurrentPattern([System.Windows.Automation.InvokePattern]::Pattern).Invoke(); hands wait 900; 'the password is saved' } else { 'nobody offers to save the password' }; hands key ctrl+w wait 700
    hands key ctrl+shift+s wait 1200; of_row 'pinme' 'Pin'; of_row 'faveme' 'Make it a favourite'; go_to 'Second'; shot 'kept-old'; "old, tabs: $(tabs_of)"; title 'old, in front'; ends
    $own = "$env:LOCALAPPDATA\Hemoglobin"; Copy-Item $own kept -Recurse; "it left: $((Get-ChildItem kept -Recurse -File | Where-Object FullName -notmatch '\\Cache\\' | ForEach-Object { "$($_.Name) $($_.Length)" }) -join ', ')"
    foreach ($next in Get-ChildItem next -Directory) {
        Remove-Item $own -Recurse -Force; Copy-Item kept $own -Recurse; Move-Item hemo.exe "was-$($next.Name).exe" -Force; & "$env:SystemRoot\System32\tar.exe" -xf (Get-ChildItem $next.FullName -Recurse -Filter hemoglobin-windows-x86_64.zip | Select-Object -First 1).FullName hemo.exe
        "--- $(.\hemo.exe --version), of run $($next.Name)"
        function begins { $env:HEMO_AGAIN = '1'; $script:hemo = Start-Process .\hemo.exe -PassThru -NoNewWindow -RedirectStandardOutput "out\$($next.Name).txt" -RedirectStandardError "out\$($next.Name)-errors.txt"; $null = $script:hemo.Handle; $env:HEMO_AGAIN = ''; foreach ($i in 1..1000) { if ([Hands]::Find('Hemoglobin')) { break }; Start-Sleep -Milliseconds 10 }; Start-Sleep 3; [Hands]::Restore(); hands wait 500 }
        begins
        "tabs: $(tabs_of)"; title 'in front'; shot "kept-$($next.Name)"
        go_to 'kept'; title 'what a website keeps'; go_to 'long'; title 'where it was scrolled to'
        hands key ctrl+t wait 500 type 'http://127.0.0.1:8765/login.html' key enter wait 2000; click_on 'Edit' 'Who'; shot "offered-$($next.Name)"; click_on 'ListItem' 'ada'; title 'the password'; shot "password-$($next.Name)"; hands key ctrl+w wait 700
        "messages: $(((window_of).FindAll($Scope::Descendants, [System.Windows.Automation.Condition]::TrueCondition) | Where-Object { $_.Current.Name -match 'Uncaught|crashed|The interface' } | ForEach-Object { $_.Current.Name } | Select-Object -Unique) -join ' | ')"
        hands key ctrl+shift+o wait 1200; shot "bookmarks-$($next.Name)"; hands key ctrl+h wait 1200; shot "history-$($next.Name)"; ends; Get-Content "out\$($next.Name)-errors.txt"
        # "Clear history and data": the time, and what of the two.
        foreach ($x in @('Everything', 'On', 'Off'), @('Everything', 'Off', 'On'), @('Last hour', 'On', 'On'), @('Everything', 'On', 'On')) {
            Remove-Item $own -Recurse -Force; Copy-Item kept $own -Recurse; begins; go_to 'kept'; hands key ctrl+shift+delete wait 1200
            $e = kinds 'RadioButton' | Where-Object { $_.Current.Name -eq $x[0] } | Select-Object -First 1; if ($e) { $e.GetCurrentPattern([System.Windows.Automation.SelectionItemPattern]::Pattern).Select() } else { "no $($x[0])" }
            foreach ($y in @('History', $x[1]), @('What sites keep', $x[2])) { $e = kinds 'CheckBox' | Where-Object { $_.Current.Name -like "$($y[0])*" } | Select-Object -First 1; if ($e) { $t = $e.GetCurrentPattern([System.Windows.Automation.TogglePattern]::Pattern); if ("$($t.Current.ToggleState)" -ne $y[1]) { $t.Toggle() } } else { "no $($y[0])" } }
            hands wait 300; shot "clear-$($x -join '-')"; $e = kinds 'Button' | Where-Object { $_.Current.Name -eq 'Clear' } | Select-Object -Last 1; $e.GetCurrentPattern([System.Windows.Automation.InvokePattern]::Pattern).Invoke(); hands wait 1500; shot "cleared-$($x -join '-')"
            hands key ctrl+h wait 1200; $rows = @((window_of).FindAll($Scope::Descendants, [System.Windows.Automation.Condition]::TrueCondition) | Where-Object { $_.Current.Name -like '*127.0.0.1:8765/*.html*' }).Count; hands key escape wait 400 key ctrl+r wait 2500
            title "cleared $($x[0]), history $($x[1]), sites $($x[2])`: $rows rows of history left; after loading again"; ends
            "  on the disk: $((Get-ChildItem $own -Recurse -File | Where-Object FullName -notmatch '\\Cache\\' | ForEach-Object { "$($_.FullName.Substring($own.Length + 1)) $($_.Length)" }) -join ', ')"; Get-Content "out\$($next.Name)-errors.txt"
        }
    }
}
if (part Bar) {
    # The bookmark bar (new in 0.5.0): shown by its key, filled by dragging the button in front of the address and a link, which on Windows are drags of the system; a click, the right button, 125 and 150 %, a new start.
    . .github\probe\reader.ps1
    function kind_of($kind) { @((window_of).FindAll($Scope::Descendants, (New-Object System.Windows.Automation.PropertyCondition $A::ControlTypeProperty, ([System.Windows.Automation.ControlType]::$kind)))) }
    function middle($e) { $q = $e.Current.BoundingRectangle; $r = [Hands]::Place(); [int]($q.X + $q.Width / 2 - $r.X); [int]($q.Y + $q.Height / 2 - $r.Y) }
    function in_bar { $t = kind_of 'ToolBar' | Where-Object { $_.Current.Name -eq 'Bookmark bar' } | Select-Object -First 1; if ($t) { ($t.FindAll($Scope::Children, [System.Windows.Automation.Condition]::TrueCondition) | ForEach-Object { "$($_.Current.Name)" }) -join ' | ' } else { 'no bar' } }
    hands key ctrl+l wait 200 type 'http://127.0.0.1:8765/' key enter wait 1200 key ctrl+shift+b wait 1000; shot 'bar-empty'; "the bar, empty: $(in_bar)"
    $bar = kind_of 'ToolBar' | Where-Object { $_.Current.Name -eq 'Bookmark bar' } | Select-Object -First 1; $to = middle $bar
    $from = middle (one 'About this site'); hands down $from[0] $from[1] drag 300 $to[1] drag 200 $to[1] wait 300; shot 'bar-drag'; hands up 200 $to[1] wait 900; "the button of the address: $(in_bar)"
    $link = kind_of 'Hyperlink' | Select-Object -First 1; $from = middle $link; hands down $from[0] $from[1] drag 500 $to[1] drag 600 $to[1] wait 300; shot 'bar-drag-link'; hands up 600 $to[1] wait 900; "a link of the page: $(in_bar)"; shot 'bar-two'
    $e = $bar.FindAll($Scope::Children, [System.Windows.Automation.Condition]::TrueCondition); if ($e.Count) { $p = middle $e[$e.Count - 1]; if ($p[0] -le 0) { $p = middle $e[0] }; hands right $p[0] $p[1] wait 800; shot 'bar-menu'; "its menu: $((kind_of 'MenuItem' | ForEach-Object { $_.Current.Name }) -join ', ')"; hands key escape wait 400; $p = middle $e[0]; hands click $p[0] $p[1] wait 1500; title 'a click on the first' }
    foreach ($k in 1, 2) { [Hands]::Scale($k); hands wait 2500; shot "bar-$(@('100', '125', '150')[$k])" }; [Hands]::Scale(0); hands wait 2000
    $r = [Hands]::Place(); hands click ($r.Width - 23) 18; "it ended: $($script:hemo.WaitForExit(20000)), status $($script:hemo.ExitCode)"
    $env:HEMO_AGAIN = '1'; $script:hemo = Start-Process .\hemo.exe -PassThru -NoNewWindow -RedirectStandardOutput out\hemo.txt -RedirectStandardError out\hemo-errors.txt; $null = $script:hemo.Handle; $env:HEMO_AGAIN = ''; foreach ($i in 1..1000) { if ([Hands]::Find('Hemoglobin')) { break }; Start-Sleep -Milliseconds 10 }; Start-Sleep 2; [Hands]::Restore(); hands wait 500
    "after a new start: $(in_bar)"; shot 'bar-again'; hands key ctrl+shift+b wait 700; "hidden by its key: $(in_bar)"
}
if (part Pip) {
    # Picture-in-picture (exp/fresh/PIP-TRY.md): a film in a small window above all others, without the keyboard. film.mp4 and pip.html lie beside this script.
    . .github\probe\reader.ps1
    Add-Type @"
using System; using System.Text; using System.Collections.Generic; using System.Runtime.InteropServices;
public static class Wins {
  delegate bool Each(IntPtr w, IntPtr p);
  [StructLayout(LayoutKind.Sequential)] public struct R { public int a, b, c, d; }
  [StructLayout(LayoutKind.Sequential)] public struct P { public int x, y; }
  [DllImport("user32")] static extern bool EnumWindows(Each f, IntPtr p);
  [DllImport("user32")] static extern bool IsWindowVisible(IntPtr w);
  [DllImport("user32")] static extern bool IsIconic(IntPtr w);
  [DllImport("user32")] static extern IntPtr GetForegroundWindow();
  [DllImport("user32")] static extern IntPtr GetWindowLongPtrW(IntPtr w, int which);
  [DllImport("user32")] static extern IntPtr WindowFromPoint(P p);
  [DllImport("user32")] static extern IntPtr GetAncestor(IntPtr w, uint how);
  [DllImport("user32", CharSet = CharSet.Unicode)] static extern int GetClassNameW(IntPtr w, StringBuilder t, int room);
  [DllImport("user32", CharSet = CharSet.Unicode)] static extern int GetWindowTextW(IntPtr w, StringBuilder t, int room);
  [DllImport("dwmapi")] static extern int DwmGetWindowAttribute(IntPtr w, int what, out R r, int size);
  static string Kind(IntPtr w) { var t = new StringBuilder(200); GetClassNameW(w, t, 200); return t.ToString(); }
  static string Name(IntPtr w) { var t = new StringBuilder(200); GetWindowTextW(w, t, 200); return t.Length > 40 ? t.ToString().Substring(0, 40) : t.ToString(); }
  public static R Place(string name) { R r = new R(); EnumWindows((w, p) => { if (Kind(w) == "Hemoglobin" && IsWindowVisible(w) && Name(w).StartsWith(name)) { DwmGetWindowAttribute(w, 9, out r, 16); return false; } return true; }, IntPtr.Zero); return r; }
  public static string All() { var all = new List<string>(); EnumWindows((w, p) => { if (Kind(w) == "Hemoglobin" && IsWindowVisible(w)) { R r; DwmGetWindowAttribute(w, 9, out r, 16); long ex = GetWindowLongPtrW(w, -20).ToInt64(), style = GetWindowLongPtrW(w, -16).ToInt64();
    all.Add("'" + Name(w) + "' " + r.a + "," + r.b + " " + (r.c - r.a) + "x" + (r.d - r.b) + ((ex & 8) != 0 ? " above all" : "") + ((ex & 0x80) != 0 ? " no button in the task bar" : "") + (IsIconic(w) ? " put away" : "") + (w == GetForegroundWindow() ? " IN FRONT" : "")); } return true; }, IntPtr.Zero); return string.Join(" | ", all); }
  public static string At(int x, int y) { var w = GetAncestor(WindowFromPoint(new P { x = x, y = y }), 2); return Kind(w) + " '" + Name(w) + "'"; }
}
"@
    Copy-Item .github\probe\film.mp4 site\; (Get-Content .github\probe\pip.html -Raw) + '<script>setInterval(() => document.title = "Films " + Math.round(v.currentTime * 10) / 10 + (v.paused ? " paused " : " plays ") + log.textContent.split("\n").slice(0, 3).join(" / "), 100)</script>' | Set-Content site\pip.html -Encoding utf8
    function win_named($like) { $A::RootElement.FindAll($Scope::Children, (New-Object System.Windows.Automation.PropertyCondition $A::ClassNameProperty, 'Hemoglobin')) | Where-Object { $_.Current.Name -like $like } | Select-Object -First 1 }
    function click_in($window, $name) { $w = win_named $window; if (-not $w) { return "no window $window" }; $e = $w.FindFirst($Scope::Descendants, (New-Object System.Windows.Automation.PropertyCondition $A::NameProperty, $name)); if (-not $e) { return "no $name in $window" }; $q = $e.Current.BoundingRectangle; $x = [int]($q.X + $q.Width / 2); $y = [int]($q.Y + $q.Height / 2); [Spot]::Go($x - 5, $y - 5, $x, $y); [Spot]::Mouse(2); [Spot]::Mouse(4); Start-Sleep -Milliseconds 900 }
    function little { [Wins]::Place('Picture-in-Picture') }
    function page_says { $w = win_named '*Films*'; if ($w) { ($w.Current.Name -replace ' \S+ Hemoglobin$') } else { 'no page' } }
    function now_is($what) { "  $what`: $([Wins]::All())"; "    the page: $(page_says)" }
    hands key ctrl+l wait 200 type 'http://127.0.0.1:8765/pip.html' key enter wait 2500; now_is 'before'
    click_in '*Films*' 'Small window'; Start-Sleep 1; now_is '1 the small window is there'; shot 'pip'
    $p = little; $x = [int](($p.a + $p.c) / 2); $y = [int](($p.b + $p.d) / 2); "  in its middle: $([Wins]::At($x, $y))"
    Start-Process notepad -WindowStyle Maximized; Start-Sleep 2; "  2 over Notepad, which fills the screen: $([Wins]::At($x, $y)), in front: $([Hands]::Front())"; shot 'pip-over-notepad'; Get-Process notepad | Stop-Process; Start-Sleep 1
    [Spot]::Go($p.a - 40, $y, $x, $y); Start-Sleep -Milliseconds 700; shot 'pip-mouse-over'; $w = win_named 'Picture-in-Picture'; "  3 its buttons: $(($w.FindAll($Scope::Descendants, [System.Windows.Automation.Condition]::TrueCondition) | Where-Object { $_.Current.Name -and $_.Current.ControlType -ne [System.Windows.Automation.ControlType]::Text } | ForEach-Object { "$($_.Current.LocalizedControlType) '$($_.Current.Name)'" }) -join ', ')"
    [Spot]::Mouse(2); [Spot]::Go($x, $y, $x - 220, $y - 150); [Spot]::Mouse(4); Start-Sleep -Milliseconds 700; now_is '4 moved by its picture, -220 -150'
    $p = little; $x = [int](($p.a + $p.c) / 2); $y = [int](($p.b + $p.d) / 2); [Spot]::Go($x + 3, $y + 3, $x, $y); [Spot]::Mouse(2); [Spot]::Mouse(4); Start-Sleep -Milliseconds 700; now_is '  a click pauses it'; [Spot]::Mouse(2); [Spot]::Mouse(4); Start-Sleep -Milliseconds 700; now_is '  another one goes on'
    foreach ($edge in @('its right edge', 1, 0.5, 60, 0), @('its lower right corner', 1, 1, 50, 50), @('its upper left corner', 0, 0, -40, -40)) { $p = little; $x = $p.a + [int](($p.c - $p.a - 1) * $edge[1]) + $(if ($edge[1] -eq 1) { 2 } else { -2 }); $y = $p.b + [int](($p.d - $p.b - 1) * $edge[2]) + $(if ($edge[2] -eq 1) { 2 } elseif ($edge[2] -eq 0) { 2 } else { 0 }); [Spot]::Go($x - 4, $y, $x, $y); [Spot]::Mouse(2); [Spot]::Go($x, $y, $x + $edge[3], $y + $edge[4]); [Spot]::Mouse(4); Start-Sleep -Milliseconds 700; $q = little; "  5 $($edge[0]) by $($edge[3]) $($edge[4]): $($p.c - $p.a)x$($p.d - $p.b) -> $($q.c - $q.a)x$($q.d - $q.b) at $($q.a),$($q.b)" }; shot 'pip-larger'
    $p = little; [Spot]::Go(500, 300, 500, 300); hands key ctrl+t wait 1500; now_is '6 another tab in front'; hands key ctrl+w wait 700; $r = [Hands]::Place(); hands click ($r.Width - 115) 18 wait 1500; now_is '  our window put away'; shot 'pip-alone'
    [Spot]::Go($p.a + 60, $p.b + 60, $p.a + 90, $p.b + 90); Start-Sleep -Milliseconds 500; click_in 'Picture-in-Picture' 'Back to the tab'; Start-Sleep 1; now_is '7 back to the tab'; shot 'pip-back'
    click_in '*Films*' 'Small window'; Start-Sleep 1; now_is '9 small again, as large and there as before'; $p = little; [Spot]::Go($p.a + 60, $p.b + 60, $p.a + 90, $p.b + 90); Start-Sleep -Milliseconds 500; click_in 'Picture-in-Picture' 'Close'; Start-Sleep 1; now_is '8 closed by its cross'
    click_in '*Films*' 'Own small window'; Start-Sleep 1; now_is '10 a window of the page itself'; shot 'pip-own'
    hands wait 200; click_in '*Films*' 'Small window'; Start-Sleep 1; $r = [Wins]::Place('Films'); [Spot]::Go($r.c - 60, $r.b + 25, $r.c - 23, $r.b + 18); [Spot]::Mouse(2); [Spot]::Mouse(4); "  13 the last ordinary window closed with a small one open: it ended: $($script:hemo.WaitForExit(20000)), status $($script:hemo.ExitCode); $([Wins]::All())"; Get-Content out\hemo-errors.txt
}
if ($Only -match 'Switch') {
    # Issue 13: Ctrl+Tab and Ctrl+Shift+Tab from wherever the keyboard is, on around both ends. It says the number of the page that is in front, by the window's title, by the tab that is lit and by the colour of the page itself, all three if they don't agree.
    . .github\probe\reader.ps1
    $colours = @{ 'fff8d0d0' = 1; 'ffd0f8d0' = 2; 'ffd0d0f8' = 3 }
    foreach ($c in $colours.Keys) { $i = $colours[$c]; "<!doctype html><title>Page $i</title><body style='margin: 0; background: #$($c.Substring(2))'><h1>Page $i</h1><input id=i style='width: 300px; height: 60px'><p id=heard></p><script>addEventListener('keydown', e => heard.textContent += ' ' + e.key)</script>" | Set-Content "site\p$i.html" -Encoding ascii }
    hands key ctrl+l wait 200 type 'http://127.0.0.1:8765/p1.html' key enter wait 1200; foreach ($i in 2, 3) { hands key ctrl+t wait 500 type "http://127.0.0.1:8765/p$i.html" key enter wait 1200 }
    function now {
        hands wait 450; $r = [Hands]::Place(); $b = New-Object System.Drawing.Bitmap 1, 1; $g = [System.Drawing.Graphics]::FromImage($b); $g.CopyFromScreen($r.X + $r.Width - 80, $r.Y + $r.Height - 80, 0, 0, $b.Size); $seen = $colours[$b.GetPixel(0, 0).Name]; $g.Dispose(); $b.Dispose()
        $said = [Hands]::Title() -replace '^Page (\d).*', '$1'
        $lit = @((window_of).FindAll($Scope::Descendants, (New-Object System.Windows.Automation.PropertyCondition $A::ControlTypeProperty, ([System.Windows.Automation.ControlType]::TabItem))) | Where-Object { $_.GetCurrentPattern([System.Windows.Automation.SelectionItemPattern]::Pattern).Current.IsSelected } | ForEach-Object { $_.Current.Name -replace '^Page (\d).*', '$1' }) -join '+'
        if ("$said" -eq "$lit" -and "$said" -eq "$seen") { "$said" } else { "[title $said, lit $lit, seen $seen]" }
    }
    # From the first tab on, each time with the keyboard where `$before` puts it.
    function walk($what, $before, $key = 'ctrl+tab', $times = 4) { hands key ctrl+1 wait 400; $all = @(now); foreach ($i in 1..$times) { & $before; hands key $key; $all += now }; "  $what, $key`: $($all -join ' > ')" }
    function click_tab { $e = (window_of).FindAll($Scope::Descendants, (New-Object System.Windows.Automation.PropertyCondition $A::ControlTypeProperty, ([System.Windows.Automation.ControlType]::TabItem))) | Where-Object { $_.GetCurrentPattern([System.Windows.Automation.SelectionItemPattern]::Pattern).Current.IsSelected } | Select-Object -First 1; $q = $e.Current.BoundingRectangle; $r = [Hands]::Place(); hands click ([int]($q.X + 40 - $r.X)) ([int]($q.Y + $q.Height / 2 - $r.Y)) wait 200 }
}
if (part 'Switch$') {
    foreach ($where in 'on top', 'at the side') {
        "tabs $where"; $x = if ($where -eq 'on top') { 100 } else { 400 }
        walk 'nothing before' { }; walk 'nothing before' { } 'ctrl+shift+tab'
        walk 'a click into the page' { hands click 700 500 wait 150 }; walk 'a click into the page' { hands click 700 500 wait 150 } 'ctrl+shift+tab'
        walk 'in a field of the page' { hands click $x $(if ($x -eq 100) { 170 } else { 110 }) wait 150 type 'a' }; shot "switch-field-$x"
        walk 'in the address bar' { hands key ctrl+l wait 200 }; walk 'in the address bar' { hands key ctrl+l wait 200 } 'ctrl+shift+tab'; walk 'words in the address bar' { hands key ctrl+l wait 200 type 'pag' wait 400 }
        walk 'a click on the tab' { click_tab }; walk 'the search in the page' { hands key ctrl+f wait 300 type 'x' }; hands key escape wait 200
        walk 'the right Control' { } '#A3+tab'; walk 'by the places of the keys' { } '@1D+@0F'
        hands key ctrl+1 wait 400 keydown ctrl; $all = @(); foreach ($i in 1..4) { hands key tab; $all += now }; hands keyup ctrl; "  Control stays down: 1 > $($all -join ' > ')"
        hands key ctrl+1 wait 400 keydown ctrl key tab key tab key tab key tab keyup ctrl; "  four times quickly: 1 > $(now)"
        hands key f11 wait 1000; walk 'full screen' { }; hands key f11 wait 1000
        [Hands]::Keyboard('0000041D'); walk 'a Swedish keyboard' { }; walk 'a Swedish keyboard, the address bar' { hands key ctrl+l wait 200 } 'ctrl+tab'; [Hands]::Keyboard('00000409')
        hands key ctrl+t wait 800; $all = @([Hands]::Title() -replace ' \S+ Hemoglobin$'); foreach ($i in 1..4) { hands key ctrl+tab; $all += "$([Hands]::Title() -replace ' \S+ Hemoglobin$')"; hands wait 450 }; "  from an empty tab: $($all -join ' > ')"; hands key ctrl+9 wait 400 key ctrl+w wait 600
        shot "switch-$x"; hands key ctrl+shift+s wait 1500
    }
}
if (part SwitchLater) {
    # The same with tabs that sleep since the last time, a pinned one and a favourite, and while something is open over the page.
    function row_of($name) { (window_of).FindAll($Scope::Descendants, (New-Object System.Windows.Automation.PropertyCondition $A::ControlTypeProperty, ([System.Windows.Automation.ControlType]::TabItem))) | Where-Object { $_.Current.Name -like "$name*" } | Select-Object -First 1 }
    function of_row($name, $item) {
        $q = (row_of $name).Current.BoundingRectangle; $r = [Hands]::Place(); hands right ([int]($q.X + 40 - $r.X)) ([int]($q.Y + $q.Height / 2 - $r.Y)) wait 700
        $i = (window_of).FindAll($Scope::Descendants, (New-Object System.Windows.Automation.PropertyCondition $A::ControlTypeProperty, ([System.Windows.Automation.ControlType]::MenuItem))) | Where-Object { $_.Current.Name -eq $item } | Select-Object -First 1
        if ($i) { $i.GetCurrentPattern([System.Windows.Automation.InvokePattern]::Pattern).Invoke(); hands wait 700 } else { "$name has no $item"; hands key escape }
    }
    function restarts { $r = [Hands]::Place(); hands click ($r.Width - 23) 18; "  it ended: $($script:hemo.WaitForExit(20000))"; $env:HEMO_AGAIN = '1'; $script:hemo = Start-Process .\hemo.exe -PassThru -NoNewWindow -RedirectStandardOutput out\hemo.txt -RedirectStandardError out\hemo-errors.txt; $null = $script:hemo.Handle; $env:HEMO_AGAIN = ''; foreach ($i in 1..1000) { if ([Hands]::Find('Hemoglobin')) { break }; Start-Sleep -Milliseconds 10 }; Start-Sleep 2; [Hands]::Restore(); hands wait 400 }
    function steps($what, $key, $times) { $all = @(now); foreach ($i in 1..$times) { hands key $key; $all += now }; "  $what, $key`: $($all -join ' > ')" }
    foreach ($where in 'on top', 'at the side') {
        "after a new start, tabs $where"; hands key ctrl+1 wait 300; restarts; steps 'tabs that sleep' 'ctrl+tab' 5; shot 'switch-slept'
        hands key ctrl+1 wait 300; restarts; steps 'tabs that sleep' 'ctrl+shift+tab' 4
        hands key ctrl+1 wait 300 key alt+f wait 700; steps 'the menu is open' 'ctrl+tab' 3; hands key ctrl+1 wait 300 right 700 500 wait 600; steps 'the menu of the page is open' 'ctrl+tab' 3; hands key ctrl+1 wait 300 key ctrl+h wait 1000; steps 'the history is open' 'ctrl+tab' 3; hands key escape wait 300
        hands key ctrl+shift+s wait 1500
    }
    hands key ctrl+shift+s wait 1500; of_row 'Page 2' 'Pin'; of_row 'Page 3' 'Make it a favourite'; hands key ctrl+1 wait 400; shot 'switch-pinned'; steps 'one pinned, one a favourite, at the side' 'ctrl+tab' 4; steps 'and back' 'ctrl+shift+tab' 4
    foreach ($page in 'Page 1', 'Page 2', 'Page 3') { $q = (row_of $page).Current.BoundingRectangle; $r = [Hands]::Place(); hands click ([int]($q.X + $q.Width / 2 - $r.X)) ([int]($q.Y + $q.Height / 2 - $r.Y)) wait 500; steps "a click on $page" 'ctrl+tab' 3 }
    restarts; steps 'the same after a new start' 'ctrl+tab' 4; steps 'and back' 'ctrl+shift+tab' 4; shot 'switch-later'
}
if ($Only -match 'Signed|Shuts') {
    function pick($like, $rest = 800) {
        (one 'Menu').GetCurrentPattern([System.Windows.Automation.InvokePattern]::Pattern).Invoke(); hands wait 700
        $all = (window_of).FindAll($Scope::Descendants, (New-Object System.Windows.Automation.PropertyCondition $A::ControlTypeProperty, ([System.Windows.Automation.ControlType]::MenuItem))); $it = $all | Where-Object { $_.Current.Name -like $like } | Select-Object -First 1
        "$like`: $(if ($it) { $it.Current.Name } else { "none of $(($all | ForEach-Object { $_.Current.Name }) -join ', ')" })"; if ($it) { $it.GetCurrentPattern([System.Windows.Automation.InvokePattern]::Pattern).Invoke() } else { hands key escape }; if ($rest) { hands wait $rest }
    }
}
if (part Shuts) {
    # The newer version takes its place beside the window (chores.blood). Whoever closes that meanwhile has a program afterwards, the old one or the new one, and nothing is left over: each time in a folder of its own, closed as soon as this file of the update is there.
    . .github\probe\reader.ps1
    function shut { [void][Spot]::PostMessageW([Spot]::Get('Hemoglobin'), 0x10, [IntPtr]::Zero, [IntPtr]::Zero) }
    shut; "the first one ended: $($hemo.WaitForExit(20000))"; $k = 0
    foreach ($until in 'nothing', 'new', 'new\file.zip', 'new\hemo.exe', 'new\Hemoglobin.exe', 'new\Hemoglobin.exe', 'new\Hemoglobin.exe', 'all') {
        $k++; $there = "$PWD\shut$k"; New-Item -ItemType Directory $there | Out-Null; Copy-Item hemo.exe, packaging\remove.ps1 $there; Copy-Item hemo.exe "$there\Hemoglobin.exe"
        $p = Start-Process "$there\Hemoglobin.exe" 'http://127.0.0.1:8765/second.html' -PassThru -RedirectStandardError "out\shut$k.txt"; $null = $p.Handle
        foreach ($i in 1..1000) { if ([Hands]::Find('Hemoglobin')) { break }; Start-Sleep -Milliseconds 10 }; Start-Sleep 3; [Hands]::Restore(); hands wait 300
        $said = pick 'Update to*' 0; $from = Get-Date
        if ($until -eq 'all') { while (-not (Get-ChildItem $there -Filter *.old) -and ((Get-Date) - $from).TotalSeconds -lt 60) { Start-Sleep -Milliseconds 100 }; Start-Sleep 2 } elseif ($until -ne 'nothing') { while (-not (Test-Path "$there\$until") -and ((Get-Date) - $from).TotalSeconds -lt 60) { } }
        $ms = [int]((Get-Date) - $from).TotalMilliseconds; shut; $from = Get-Date; $ended = $p.WaitForExit(30000)
        "$said; closed at '$until' after $ms ms: ended $ended after $([int]((Get-Date) - $from).TotalMilliseconds) ms, status $($p.ExitCode); there: $((Get-ChildItem $there -Recurse | ForEach-Object { "$($_.Name) $($_.Length)" }) -join ', '); they say $((& "$there\hemo.exe" --version) -join ' ') and $((& "$there\Hemoglobin.exe" --version | Out-String).Trim())"
        Get-Content "out\shut$k.txt"; "  processes left: $((Get-Process hemo, Hemoglobin -ErrorAction SilentlyContinue | Measure-Object).Count)"
    }
    $script:hemo = Start-Process .\hemo.exe 'http://127.0.0.1:8765/' -PassThru -NoNewWindow -RedirectStandardOutput out\hemo.txt -RedirectStandardError out\hemo-errors.txt; $null = $script:hemo.Handle; Start-Sleep 4; [Hands]::Restore(); hands wait 500
}
if (part Signed) {
    # For a build that calls itself older than the newest release (AS=0.3.2 win-push.sh window): it gets that from GitHub, checks its signature and goes on with it. Last of all, since hemo.exe is another one then.
    . .github\probe\reader.ps1
    # It only touches a folder that install.ps1 has made.
    Copy-Item packaging\remove.ps1 .; "it is $(.\hemo.exe --version)"; hands key ctrl+t wait 500 type 'http://127.0.0.1:8765/second.html' key enter wait 1200
    pick 'About Hemoglobin*'; hands wait 2500; shot 'about'; hands key escape wait 400; pick 'Update to*'; shot 'update-comes'
    $took = Measure-Command { foreach ($i in 1..120) { if (Get-ChildItem . -Filter *.old) { break }; Start-Sleep -Milliseconds 500 } }; hands wait 1500; "there after $([int]$took.TotalSeconds) s: $((Get-ChildItem . -Filter hemo* | ForEach-Object { "$($_.Name) $($_.Length)" }) -join ', '); it says $(.\hemo.exe --version)"; shot 'update-there'
    pick 'Restart with*'; hands wait 4000; [Hands]::Restore(); hands wait 1000; shot 'update-after'; title 'after the restart'; Get-CimInstance Win32_Process -Filter "Name='hemo.exe'" | Format-Table ProcessId, ParentProcessId, CommandLine | Out-String -Width 200
    Get-Content out\hemo-errors.txt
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

# again: m4
