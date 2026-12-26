# Opens the window of the hemo in this folder, uses it as a person does, and leaves pictures of the screen in out/.
param([string]$Only = '')
$ErrorActionPreference = 'Continue'
mkdir out, site -Force | Out-Null
Add-Type -AssemblyName System.Drawing, System.Windows.Forms
Add-Type -Path .github\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms
[Hands]::Sharp()
@'
<!doctype html><html lang=en><title>Tasks</title><style>body { font: 16px system-ui; margin: 24px } p { margin: 6px 0 } .long { height: 3000px; background: linear-gradient(#fff, #9cf) }</style>
<h1 onclick="this.requestPointerLock()">Tasks</h1><form onsubmit="event.preventDefault(); done.textContent = n.value; n.value = ''"><input id=n aria-label=New> <button>Add</button> <b id=done></b></form>
<textarea id=t cols=40 rows=3></textarea> <button onclick="document.documentElement.requestFullscreen()">Fill the screen</button> <a href="/second.html">A link</a> <a href="/second.html" download=second.txt>Keep it</a> <a href="mailto:me@example.com">Write</a> <input type=file id=pick multiple>
<p style="font-size: 32px">&#x1F600; Gr&uuml;&szlig;e, &#x65E5;&#x672C;&#x8A9E;</p><div class=long></div>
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
for (const type of ['dragenter', 'drop']) addEventListener(type, async e => { e.preventDefault(); say(`${type} ${[...e.dataTransfer.types]} ${e.dataTransfer.getData('text')}${(await Promise.all([...e.dataTransfer.files].map(async f => f.name + ':' + await f.text()))).join()}`) })
addEventListener('dragover', e => e.preventDefault())
pick.onchange = async () => say('picked ' + (await Promise.all([...pick.files].map(async f => f.name + ':' + (await f.text()).trim()))).join())
for (const type of ['scroll', 'resize', 'fullscreenchange', 'focus', 'blur']) addEventListener(type, () => say(type))
document.addEventListener('visibilitychange', () => say(document.visibilityState))
document.addEventListener('pointerlockchange', () => say(document.pointerLockElement ? 'held' : 'free'))
addEventListener('mousemove', e => { if (document.pointerLockElement) say(`${e.movementX},${e.movementY}`) })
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
function hands { [Hands]::Do($args) }
function part($name) { $script:is_on = -not $Only -or $Only -match $name; if ($script:is_on) { "--- $name" }; $script:is_on }
# The first start has to look at all fonts, and the second one knows them.
foreach ($start in 'first', 'second') {
    $from = Get-Date
    $hemo = Start-Process .\hemo.exe 'http://127.0.0.1:8765/' -PassThru -NoNewWindow -RedirectStandardOutput out\hemo.txt -RedirectStandardError out\hemo-errors.txt
    $null = $hemo.Handle
    foreach ($i in 1..1000) { if ([Hands]::Find('Hemoglobin')) { break }; Start-Sleep -Milliseconds 10 }
    "The $start window came after $([int]((Get-Date) - $from).TotalMilliseconds) ms"
    foreach ($ms in 300, 700, 1500, 4000) { Start-Sleep -Milliseconds ([Math]::Max(1, $ms - ((Get-Date) - $from).TotalMilliseconds)); shot "$start-$ms" }
    "The $start start took $([int]((Get-Process -Id $hemo.Id).CPU * 1000)) ms of the processor"
    if ($start -eq 'first') { $first = $from; $r = [Hands]::Place(); [Hands]::Do(@('click', ($r.Width - 23), 18)); "it ended: $($hemo.WaitForExit(5000)), status $($hemo.ExitCode)" }
}
"The list of fonts was there after $([int]((Get-Item $env:LOCALAPPDATA\Hemoglobin\Cache\fonts*).LastWriteTime - $first).TotalMilliseconds) ms"
"There are $((Get-ChildItem C:\Windows\Fonts -Include *.ttf, *.ttc, *.otf -Recurse).Count) fonts"
"It is at $(place)"; title 'at the start'
Get-CimInstance Win32_Process -Filter "Name='hemo.exe'" | Format-Table ProcessId, ParentProcessId, @{n='private MB';e={[int]($_.PrivatePageCount/1MB)}}, @{n='working MB';e={[int]($_.WorkingSetSize/1MB)}}, CommandLine | Out-String -Width 200
Get-Content out\hemo.txt, out\hemo-errors.txt

if (part Typing) {
    hands click 100 174 type 'Buy bread'; title typed
    hands key ctrl+a key ctrl+x wait 200 click 100 230 key ctrl+v wait 200 type ' and more'; title 'cut and pasted'; "clipboard: $(Get-Clipboard)"
    Set-Clipboard 'from elsewhere'; hands key ctrl+v; title pasted
    hands key enter type 'one two' key home type '<' key end type '>' key ctrl+left type '_'; title 'ends of lines'
    hands key num7 key shift+a key f13 key pause; title 'keys of all sorts'
}
if (part Clipboard) {
    $clip = [System.Windows.Forms.Clipboard]
    hands key escape click 500 600 key ctrl+a key ctrl+c; "clipboard: $([Hands]::ClipboardUsers(1500))"; "text: $($clip::GetText() -replace "`r`n", '\r\n')"; "html: $($clip::GetText('Html') -replace "`r?`n", ' ')"
    $data = New-Object System.Windows.Forms.DataObject; $data.SetText('bold'); $data.SetText("Version:0.9`r`nStartHTML:0000000105`r`nEndHTML:0000000160`r`nStartFragment:0000000105`r`nEndFragment:0000000116`r`n<b>bold</b>", 'Html'); $clip::SetDataObject($data, $true)
    hands click 100 230 key ctrl+v; title 'text with HTML'
    $clip::SetImage((New-Object System.Drawing.Bitmap 30, 20)); hands key ctrl+v wait 400; title 'a picture'
    hands move 500 640 right 500 640 wait 500 key escape
}
if (part Files) {
    'one' | Set-Content out\one.txt -Encoding ascii; 'two' | Set-Content 'out\two words.txt' -Encoding ascii
    hands click 633 238 wait 2000; shot 'file-dialog'; hands type "$PWD\out\one.txt" key enter wait 1000; title 'a file'
    hands click 633 238 wait 2000 type "`"$PWD\out\one.txt`" `"$PWD\out\two words.txt`"" key enter wait 1000; title 'two files'
    [Hands]::Drop(@("$PWD\out\one.txt", "$PWD\out\two words.txt"), $null, 400, 500); Start-Sleep 1; title 'dropped files'; shot 'after-drop'
    [Hands]::Drop($null, 'some text', 400, 500); Start-Sleep 1; title 'a dropped text'
}
if (part Mouse) {
    hands move 500 500 wheel 0 -120 wait 600; title 'a notch'; hands wheel 0 360 wait 600; title 'and back'
    hands wheel 0 -30 wheel 0 -30 wheel 0 -30 wait 600; title 'a touchpad'; hands wheel 0 360 wait 400
    hands move 100 230 wait 300; shot 'pointer-text'; hands move 466 237 wait 300; shot 'pointer-link'
    hands right 500 560 wait 500; shot menu; hands key escape
    hands click 466 237 wait 800; title 'a link'; hands xbutton 1 wait 800; title 'back by the mouse'; hands xbutton 2 wait 800; title 'and forward'; hands key alt+left wait 800; title 'back by the key'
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
        hands click 100 210 key ctrl+a key delete; [Hands]::Keyboard($k[0]); foreach ($x in $k[2]) { hands key $x }; title $k[1]
    }
}
if (part Locks) {
    hands click 64 128 wait 500; title 'pointer lock'; hands by 30 10 by -5 7; title 'the mouse goes'; shot 'pointer-lock'; hands key escape wait 500; title 'no longer'
}
if (part Others) {
    hands click 515 237 wait 1500; shot download; "downloads: $(Get-ChildItem ~\Downloads | ForEach-Object { "$($_.Name) $($_.Length)" })"; Get-Content ~\Downloads\second.txt -Stream Zone.Identifier
    hands click 563 237 wait 1000; shot mailto; hands key escape
    $was = [Hands]::Title(); Start-Process .\hemo.exe 'http://127.0.0.1:8765/second.html' -NoNewWindow; hands wait 1500; "a link from another program: $([Hands]::Title())"; hands key ctrl+w wait 500
    Start-Process notepad; hands wait 2000; shot notepad; Start-Process .\hemo.exe 'http://127.0.0.1:8765/second.html' -NoNewWindow; hands wait 1500; shot 'before-notepad'; Get-Process notepad | Stop-Process; hands key ctrl+w wait 500
}
if (part Window) {
    $was = place
    hands down 500 18 drag 530 48 up 530 48 wait 500; "moved by 30, 30 from $was`: $(place)"
    hands click 600 18 2 wait 800; "double click on the bar: $(place)"; shot large; title large; hands click 600 18 2 wait 800; "and once more: $(place)"
    # What one pulls at lies around what one sees.
    $r = [Hands]::Place(); hands down ($r.Width + 2) ($r.Height + 2) drag ($r.Width - 98) ($r.Height - 78) wait 100; shot pulls; hands up ($r.Width - 98) ($r.Height - 78) wait 600; "smaller: $(place)"; title resized; shot smaller
    hands key f11 wait 1200; shot full; title 'full screen'; place; hands key f11 wait 1200; title 'no longer'; place
    $r = [Hands]::Place(); hands move ($r.Width - 69) 18 wait 1500; shot 'over-large-button'; hands click ($r.Width - 69) 18 wait 800; "by the button: $(place)"; $r = [Hands]::Place(); hands click ($r.Width - 69) 18 wait 800; "and back: $(place)"
    hands key alt+space wait 600; shot 'system-menu'; hands key escape right 500 18 wait 600; shot 'menu-of-bar'; hands key escape
    hands key win+left wait 1200; "Win+Left: $(place)"; shot left-half; hands key win+up wait 800 key win+down wait 800; "and Win+Up, Win+Down: $(place)"
    $r = [Hands]::Place(); hands click ($r.Width - 115) 18 wait 1000; "put away: $([Hands]::IsIconic()) $([Hands]::State())"; [Hands]::Restore(); foreach ($ms in 50, 200, 1000) { Start-Sleep -Milliseconds $ms; "back after $ms ms: $([Hands]::State())" }; title 'back again'
}
if (part Tabs) {
    hands key ctrl+t wait 800 type 'example.com' wait 600; shot address; hands key escape wait 100 key ctrl+w wait 500; title 'after a tab came and went'
    hands key ctrl+n wait 2000; shot 'two-windows'; hands key ctrl+shift+w wait 1000; title 'after a window came and went'
}
if (part Looks) {
    $themes = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize'
    Set-ItemProperty $themes AppsUseLightTheme 0; [Hands]::Changed(); Start-Sleep 2; shot dark
    Set-ItemProperty $themes AppsUseLightTheme 1; [Hands]::Changed(); Start-Sleep 1
    foreach ($k in 1, 2) { [Hands]::Scale($k); Start-Sleep 3; title "scale $k"; place; shot "scale-$k" }
    [Hands]::Scale(0); Start-Sleep 2; title 'as before'
}
if (part End) {
    Get-CimInstance Win32_Process -Filter "Name='hemo.exe'" | Format-Table ProcessId, ParentProcessId, @{n='private MB';e={[int]($_.PrivatePageCount/1MB)}}, @{n='working MB';e={[int]($_.WorkingSetSize/1MB)}}, @{n='ms';e={($_.KernelModeTime + $_.UserModeTime)/1e4}}, CommandLine | Out-String -Width 200
    $r = [Hands]::Place(); hands click ($r.Width - 23) 18
    if ($hemo.WaitForExit(5000)) { "ended by its button with status $($hemo.ExitCode)" } else { 'still there after its button' }
    Start-Sleep 1; "so many are left: $((Get-Process hemo -ErrorAction SilentlyContinue | Measure-Object).Count)"
}
Get-Content out\hemo.txt, out\hemo-errors.txt
Get-Process hemo -ErrorAction SilentlyContinue | Stop-Process -Force
Stop-Process $server
exit 0
