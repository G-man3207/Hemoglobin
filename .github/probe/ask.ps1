# What people hear on Windows: the pages of tools/access-day with real screen readers. NVDA with ours (next/) and Chrome, each word that it says, and Narrator with both.
# With 'Debug' among the Readers NVDA writes down each event of UI Automation and what it makes of that: out/nvda-*.log.
param([string]$Who = 'ours Chrome', [string]$Readers = 'NVDA Narrator', [string]$Pages = 'book live values', [string]$Words = '')
$both = $Who -split ' '; mkdir out, site -Force | Out-Null
Add-Type -AssemblyName System.Drawing, System.Windows.Forms, UIAutomationClient, UIAutomationTypes, WindowsBase
Add-Type -Path .github\probe\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms
Add-Type @"
using System; using System.Runtime.InteropServices; using System.Text;
public static class W {
  delegate bool Each(IntPtr w, IntPtr m); [DllImport("user32")] static extern bool EnumWindows(Each f, IntPtr m); [DllImport("user32")] static extern bool IsWindowVisible(IntPtr w); [DllImport("user32", CharSet = CharSet.Unicode)] static extern int GetClassNameW(IntPtr w, StringBuilder t, int n); [DllImport("user32", CharSet = CharSet.Unicode)] static extern int GetWindowTextW(IntPtr w, StringBuilder t, int n);
  [DllImport("user32")] public static extern bool SetForegroundWindow(IntPtr w); [DllImport("user32")] public static extern bool ShowWindow(IntPtr w, int how); [DllImport("user32")] public static extern void keybd_event(byte k, byte s, uint f, IntPtr m);
  public static IntPtr Find(string kind) { IntPtr found = IntPtr.Zero; EnumWindows((w, m) => { var t = new StringBuilder(100); GetClassNameW(w, t, 100); if (IsWindowVisible(w) && t.ToString() == kind) { var n = new StringBuilder(300); GetWindowTextW(w, n, 300); if (n.Length > 0) { found = w; return false; } } return true; }, IntPtr.Zero); return found; }
}
"@
[Hands]::Sharp(); Copy-Item .github\probe\*.html site; $n = 0
function hands { [Hands]::Do(@($args | ForEach-Object { $_ })) }
function shot($name) { $script:n++; [Hands]::Shot("$PWD\out\$('{0:00}' -f $script:n)-$name.png") }
$server = Start-Process python '-m http.server 8765 --bind 127.0.0.1 --directory site' -PassThru -WindowStyle Hidden; Start-Sleep 2
$zip = Get-ChildItem next -Recurse -Filter hemoglobin-windows-x86_64.zip -ErrorAction SilentlyContinue | Select-Object -First 1
if ($zip) { & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName hemo.exe }
$chrome = 'C:\Program Files\Google\Chrome\Application\chrome.exe'
"--- ours $(.\hemo.exe --version), Chrome $((Get-Item $chrome).VersionInfo.ProductVersion), Windows $((Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion').CurrentBuild).$((Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion').UBR)"
function opens($who, $page) {
    $name, $place = $page -split '#'; $url = "http://127.0.0.1:8765/$name.html$(if ($place) { "#$place" })"
    if ($who -eq 'ours') { $script:p = Start-Process .\hemo.exe $url -PassThru -NoNewWindow; $class = 'Hemoglobin' } else { $script:p = Start-Process $chrome "--user-data-dir=$env:TEMP\access-$(Get-Random) --no-first-run --no-default-browser-check --window-position=40,20 --window-size=940,700 $url" -PassThru; $class = 'Chrome_WidgetWin_1' }
    foreach ($i in 1..100) { $script:w = [W]::Find($class); if ($script:w -ne [IntPtr]::Zero) { break }; Start-Sleep -Milliseconds 100 }; Start-Sleep 4; [W]::SetForegroundWindow($script:w) | Out-Null; Start-Sleep 1
}
function ends { Get-Process hemo, chrome -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 2 }
# The steps that access wrote down, for each page: keys, and what they are about.
$steps = @{
    book = @(@('it came'), @('Tab to the reference', 'key', 'tab'), @('Enter, nothing in it', 'key', 'enter'), @('ab and Enter', 'type', 'ab', 'key', 'enter'), @('123', 'key', 'ctrl+a', 'type', '123'), @('Tab to the date', 'key', 'tab'), @('up', 'key', 'up'), @('right', 'key', 'right'), @('up', 'key', 'up'), @('right', 'key', 'right'), @('up', 'key', 'up'), @('Tab on', 'key', 'tab'), @('Space', 'key', 'space'), @('Escape', 'key', 'escape'), @('Tab to the seat', 'key', 'tab'), @('down', 'key', 'down'), @('Tab to the tick', 'key', 'tab'), @('Space', 'key', 'space'), @('Tab to the button', 'key', 'tab'), @('Enter', 'key', 'enter'))
    live = @(@('it came'), @('Tab to the button', 'key', 'tab')) + @(1..9 | ForEach-Object { , @("Space $_", 'key', 'space', 'wait', '900') })
    # Links to places in the same page: does one hear where one gets to? 'arrival#garden' opens at such a place.
    arrival = @(@('it came'), @('Tab to the first link', 'key', 'tab'), @('Enter: Botanical garden', 'key', 'enter', 'wait', '900'), @('Tab to the second', 'key', 'tab'), @('Enter: Beech woods', 'key', 'enter', 'wait', '900'), @('Tab to the third', 'key', 'tab'), @('Enter: in the northern hills', 'key', 'enter', 'wait', '900'), @('Tab to the fourth', 'key', 'tab'), @('Enter: the field', 'key', 'enter', 'wait', '900'))
    'arrival#garden' = @(@('it came: Botanical garden'), @('Tab to the second link', 'key', 'tab'), @('Enter: Beech woods', 'key', 'enter', 'wait', '900'))
    values = @(@('it came'), @('Tab 1', 'key', 'tab'), @('Tab 2', 'key', 'tab'), @('Tab 3', 'key', 'tab'))
    # What is ours and no page: searches that find nothing, all settings again, the list of downloads before and after one, F7 once and twice in a row. WHO=ours, and 0.7.3 beside it by its run.
    own = @(@('it came'), @('Ctrl+H', 'key', 'ctrl+h', 'wait', '900'), @('zzz', 'type', 'zzz', 'wait', '1200'), @('Escape', 'key', 'escape', 'wait', '700'), @('Escape again', 'key', 'escape', 'wait', '500'), @('Ctrl+Shift+O', 'key', 'ctrl+shift+o', 'wait', '900'), @('zzz there', 'type', 'zzz', 'wait', '1200'), @('Escape', 'key', 'escape', 'wait', '700'), @('Escape again', 'key', 'escape', 'wait', '500'),
        @('Ctrl+J, no downloads yet', 'key', 'ctrl+j', 'wait', '900'), @('Escape', 'key', 'escape', 'wait', '500'), @('Tab to the link', 'key', 'tab'), @('Enter: it saves a file', 'key', 'enter', 'wait', '1500'), @('Ctrl+J, one download', 'key', 'ctrl+j', 'wait', '900'), @('Escape', 'key', 'escape', 'wait', '500'),
        @('F7, it asks', 'key', 'f7', 'wait', '1500'), @('Enter: on', 'key', 'enter', 'wait', '1500'), @('F7: off', 'key', 'f7', 'wait', '1500'), @('F7: on', 'key', 'f7', 'wait', '1500'), @('F7: off again', 'key', 'f7', 'wait', '1500'), @('F7 twice in a row', 'key', 'f7', 'wait', '150', 'key', 'f7', 'wait', '1500'),
        @('the settings', 'key', 'ctrl+#BC', 'wait', '1500'), @('Ctrl+F, downl', 'key', 'ctrl+f', 'wait', '400', 'type', 'downl', 'wait', '1200'), @('Escape, all of them again', 'key', 'escape', 'wait', '1200'))
    # A dialog closes: is the button that opened it said once? One made by a script, closed by Escape and by its button, then a <dialog>.
    echo = @(@('it came'), @('Tab to the button', 'key', 'tab'), @('Enter: the dialog', 'key', 'enter', 'wait', '900'), @('ab', 'type', 'ab'), @('Tab to the city', 'key', 'tab'), @('back to the street', 'key', 'shift+tab'), @('Escape', 'key', 'escape', 'wait', '900'), @('Enter again', 'key', 'enter', 'wait', '900'), @('Tab, Tab to Cancel', 'key', 'tab', 'wait', '600', 'key', 'tab'), @('Enter: Cancel', 'key', 'enter', 'wait', '900'),
        @('Tab to the other button', 'key', 'tab'), @('Enter: a real dialog', 'key', 'enter', 'wait', '900'), @('a word', 'type', 'a word'), @('Escape', 'key', 'escape', 'wait', '900'), @('Enter once more', 'key', 'enter', 'wait', '900'), @('Tab to Done', 'key', 'tab'), @('Enter: Done', 'key', 'enter', 'wait', '900'))
    # Does one hear each word when it is done, for whoever has NVDA say words and not letters (WORDS=1)? By Space, a full stop, Enter and Tab.
    # In which kinds of fields does one hear each letter?
    letters = @(@('it came'), @('Tab to Plain', 'key', 'tab'), @('ab there', 'type', 'ab'), @('Tab to Search', 'key', 'tab'), @('ab there', 'type', 'ab'), @('Tab to Combo', 'key', 'tab'), @('ab there', 'type', 'ab'), @('Tab to As Google', 'key', 'tab'), @('ab there', 'type', 'ab'), @('Tab to With a list', 'key', 'tab'), @('ab there', 'type', 'ab'), @('Tab to Number', 'key', 'tab'), @('12 there', 'type', '12'), @('Tab to Spin', 'key', 'tab'), @('12 there', 'type', '12'), @('Tab to Phone', 'key', 'tab'), @('12 there', 'type', '12'), @('Tab to Mail', 'key', 'tab'), @('ab there', 'type', 'ab'), @('Tab to Date', 'key', 'tab'), @('12 there', 'type', '12'), @('Tab, Tab, Tab out of the date', 'key', 'tab', 'wait', '300', 'key', 'tab', 'wait', '300', 'key', 'tab'), @('ab there', 'type', 'ab'), @('Tab to the next', 'key', 'tab'), @('cd there', 'type', 'cd'), @('Tab once more', 'key', 'tab'), @('the address', 'key', 'ctrl+l'), @('ef there', 'type', 'ef'), @('Escape, find', 'key', 'escape', 'wait', '300', 'key', 'ctrl+f'), @('gh there', 'type', 'gh'))
    # Lists that open while one types, the arrows of a number, and what the address bar suggests.
    picks = @(@('it came'), @('Tab to Fruit', 'key', 'tab'), @('ap', 'type', 'ap'), @('Down', 'key', 'down'), @('Down again', 'key', 'down'), @('Enter: picked', 'key', 'enter'), @('Backspace', 'key', 'backspace'), @('Tab to the list', 'key', 'tab'), @('ab', 'type', 'ab'), @('Down there', 'key', 'down'), @('Down again there', 'key', 'down'), @('Enter there', 'key', 'enter'), @('Tab to How many', 'key', 'tab'), @('Up', 'key', 'up'), @('Up again', 'key', 'up'), @('Down once', 'key', 'down'), @('12 over it', 'key', 'ctrl+a', 'type', '12'), @('Tab to Colour', 'key', 'tab'), @('Down: green', 'key', 'down'), @('Tab to the button', 'key', 'tab'), @('back to How many', 'key', 'shift+tab', 'wait', '500', 'key', 'shift+tab'), @('back to Fruit', 'key', 'shift+tab', 'wait', '500', 'key', 'shift+tab'), @('the address', 'key', 'ctrl+l'), @('127', 'type', '127'), @('Down in the suggestions', 'key', 'down'), @('Down there once more', 'key', 'down'), @('Escape', 'key', 'escape'))
    # The reader's own keys: C to the next combo box, E to the next field to write in, F to the next of any kind (Narrator needs its scan mode for that: Caps Lock and Space).
    finds = @(@('it came'), @('C, 1', 'type', 'c'), @('C, 2', 'type', 'c'), @('C, 3', 'type', 'c'), @('C, 4', 'type', 'c'), @('C, 5', 'type', 'c'), @('to the top', 'key', 'ctrl+home'), @('E, 1', 'type', 'e'), @('E, 2', 'type', 'e'), @('E, 3', 'type', 'e'), @('E, 4', 'type', 'e'), @('E, 5', 'type', 'e'), @('E, 6', 'type', 'e'), @('E, 7', 'type', 'e'), @('E, 8', 'type', 'e'), @('to the top again', 'key', 'ctrl+home'), @('F, 1', 'type', 'f'), @('F, 2', 'type', 'f'), @('F, 3', 'type', 'f'), @('F, 4', 'type', 'f'), @('F, 5', 'type', 'f'), @('F, 6', 'type', 'f'), @('F, 7', 'type', 'f'), @('Enter there', 'key', 'enter'), @('ab', 'type', 'ab'))
    typed = @(@('it came'), @('Tab to the name', 'key', 'tab'), @('hello', 'type', 'hello'), @('Space', 'key', 'space'), @('world', 'type', 'world'), @('Tab to the number', 'key', 'tab'), @('42', 'type', '42'), @('Tab to the text', 'key', 'tab'), @('one two', 'type', 'one two'), @('Enter', 'key', 'enter'), @('three.', 'type', 'three.'), @('Backspace, Backspace', 'key', 'backspace', 'wait', '300', 'key', 'backspace'), @('Space there', 'key', 'space'), @('Tab to the editor', 'key', 'tab'), @('alpha beta', 'type', 'alpha beta'), @('Enter there', 'key', 'enter'), @('gamma', 'type', 'gamma'), @('Tab to the button', 'key', 'tab'))
    # One of each kind that one goes through with the arrows: a menu, tabs, a tree, a grid, a choice, a list, and a switch and what opens.
    kinds = @(@('it came'), @('Tab to More', 'key', 'tab'), @('Enter, the menu', 'key', 'enter'), @('Down', 'key', 'down'), @('Down again', 'key', 'down'), @('Escape', 'key', 'escape'), @('Tab to the tabs', 'key', 'tab'), @('Right', 'key', 'right'), @('Tab to the tree', 'key', 'tab'), @('Down in it', 'key', 'down'), @('Tab to the grid', 'key', 'tab'), @('Right in it', 'key', 'right'), @('Tab to Size', 'key', 'tab'), @('Down to Large', 'key', 'down'), @('Tab to Colours', 'key', 'tab'), @('Down to green', 'key', 'down'), @('Down to blue', 'key', 'down'), @('Tab to Wi-Fi', 'key', 'tab'), @('Space', 'key', 'space'), @('Tab to Shipping', 'key', 'tab'), @('Enter there', 'key', 'enter'))
    # Two alerts and a prompt right behind each other (mac6, for 0.7.6): is each of them said once?
    twice = @(@('it came'), @('Tab to the button', 'key', 'tab'), @('Space, the first', 'key', 'space', 'wait', '1200'), @('Enter, the second', 'key', 'enter', 'wait', '1200'), @('Enter, it asks for a name', 'key', 'enter', 'wait', '1200'), @('Enter, that was all', 'key', 'enter', 'wait', '1200'), @('Space once more', 'key', 'space', 'wait', '1200'), @('Enter', 'key', 'enter', 'wait', '1200'), @('Enter', 'key', 'enter', 'wait', '1200'), @('Escape', 'key', 'escape', 'wait', '1200'))
    # A website asks for something, in ours beside the page and not over it.
    asks = @(@('it came'), @('Tab to the button', 'key', 'tab'), @('Space, it asks for the place', 'key', 'space', 'wait', '900'), @('F6', 'key', 'f6'), @('Tab', 'key', 'tab'), @('Tab again', 'key', 'tab'), @('Escape', 'key', 'escape', 'wait', '600'), @('F6 once more', 'key', 'f6'), @('Escape there', 'key', 'escape', 'wait', '600'), @('Tab to the other button', 'key', 'tab'), @('Space, it asks to notify', 'key', 'space', 'wait', '900'), @('F6 to that', 'key', 'f6'), @('Tab to the next', 'key', 'tab'), @('Space on it', 'key', 'space', 'wait', '900'))
}
if ($Readers -match 'NVDA') {
    $by = if ($env:GH_TOKEN) { @{ Authorization = "Bearer $env:GH_TOKEN" } } else { @{} }
    Invoke-WebRequest (((Invoke-RestMethod https://api.github.com/repos/nvaccess/nvda/releases/latest -Headers $by).assets | Where-Object name -like 'nvda_*.exe' | Select-Object -First 1).browser_download_url) -OutFile C:\nvda.exe -UseBasicParsing
    Start-Process C:\nvda.exe '--create-portable-silent --portable-path=C:\nvda --minimal' -Wait
    mkdir C:\nvda\userConfig -Force | Out-Null; "[general]`n`tshowWelcomeDialogAtStartup = False$(if ($Words) { "`n[keyboard]`n`tspeakTypedCharacters = False`n`tspeakTypedWords = True" })`n[update]`n`tautoCheck = False`n`taskedAllowUsageStats = True$(if ($Readers -match 'Uia') { "`n[UIA]`n`tallowInChromium = 2" })$(if ($Readers -match 'Debug') { "`n[debugLog]`n`tUIA = True`n`tevents = True" })" | Set-Content C:\nvda\userConfig\nvda.ini -Encoding ascii
    $quoted = '''((?:[^''\\]|\\.)*)''|"((?:[^"\\]|\\.)*)"'
    function says($what) {
        hands wait 1100; $all = @(Get-Content C:\nvda.log -Encoding utf8); $new = @($all | Select-Object -Skip $script:read); $script:read = $all.Count
        $words = @($new | Where-Object { $_ -like 'Speaking *' } | ForEach-Object { @([regex]::Matches($_, $script:quoted) | ForEach-Object { $_.Groups[1].Value + $_.Groups[2].Value } | Where-Object { $_ -notmatch '^en(_US)?$' }) -join ', ' })
        "    $what`: " + ($words -join ' | '); $new | Where-Object { $_ -match '^(ERROR|CRITICAL)' } | Select-Object -First 2 | ForEach-Object { "      $_" }
    }
    foreach ($who in $both) { foreach ($page in $Pages -split ' ') {
        "=== NVDA $([Diagnostics.FileVersionInfo]::GetVersionInfo('C:\nvda\nvda.exe').ProductVersion), $who, $page"
        opens $who $page; Remove-Item C:\nvda.log -ErrorAction SilentlyContinue; Start-Process C:\nvda\nvda.exe "--log-level=$(if ($Readers -match 'Debug') { 10 } else { 12 }) --log-file=C:\nvda.log --minimal --disable-addons"; hands wait 9000; $script:read = 0; [W]::SetForegroundWindow($script:w) | Out-Null; hands wait 1500
        foreach ($s in $steps[$page]) { if ($s.Count -gt 1) { hands $s[1..($s.Count - 1)] }; says $s[0] }
        shot "nvda-$who-$($page -replace '#', '-')"; Copy-Item C:\nvda.log "out\nvda-$who-$($page -replace '#', '-').log"; Start-Process C:\nvda\nvda.exe '--quit' -Wait; ends
    } }
}
if ($Readers -match 'Narrator') {
    New-Item HKCU:\Software\Microsoft\Narrator\NarratorHome -Force | Out-Null; Set-ItemProperty HKCU:\Software\Microsoft\Narrator\NarratorHome AutoStart 0; Set-ItemProperty HKCU:\Software\Microsoft\Narrator\NarratorHome MinimizeType 0
    # All that it said since it began, from its own list (Narrator+Alt+X, Windows 2025), and otherwise what it said last (Narrator+Ctrl+X).
    $A = [System.Windows.Automation.AutomationElement]
    function recap { hands key caps+alt+x wait 1500; $found = foreach ($x in $A::RootElement.FindAll([System.Windows.Automation.TreeScope]::Children, [System.Windows.Automation.Condition]::TrueCondition)) { if ($x.Current.Name -match 'recap|Recap') { $x } }; if (-not $found) { return $null }
        $texts = @(foreach ($e in $found.FindAll([System.Windows.Automation.TreeScope]::Descendants, [System.Windows.Automation.Condition]::TrueCondition)) { $v = $null; if ($e.TryGetCurrentPattern([System.Windows.Automation.TextPattern]::Pattern, [ref]$v)) { $v.DocumentRange.GetText(-1) } elseif ($e.TryGetCurrentPattern([System.Windows.Automation.ValuePattern]::Pattern, [ref]$v)) { $v.Current.Value } elseif ($e.Current.ControlType -eq [System.Windows.Automation.ControlType]::Text) { $e.Current.Name } }); shot 'recap'; hands key alt+f4 wait 500; $texts }
    # The first time it has a window of its own to show, somewhere in between.
    Start-Process narrator; hands wait 25000 key enter wait 1000; Get-Process Narrator, *narrator* -ErrorAction SilentlyContinue | Stop-Process -Force; hands wait 1000
    foreach ($who in $both) { foreach ($page in $Pages -split ' ') {
        "=== Narrator, $who, $page"; opens $who $page; Start-Process narrator; hands wait 9000; Get-Process *narratorhome* -ErrorAction SilentlyContinue | Stop-Process; [W]::ShowWindow($script:w, 9) | Out-Null; [W]::SetForegroundWindow($script:w) | Out-Null; hands wait 2500; if ($page -eq 'finds') { hands key caps+space wait 1500 }
        foreach ($s in $steps[$page]) { if ($s.Count -gt 1) { hands $s[1..($s.Count - 1)] }; hands wait 1700; Set-Clipboard '-'; hands key caps+ctrl+x wait 400; "    $($s[0]): $(Get-Clipboard)" }
        shot "narrator-$who-$($page -replace '#', '-')"; $all = recap; if ($all) { "    ALL THAT IT SAID:"; $all | ForEach-Object { $_ -split "`n" } | Where-Object { $_.Trim() } | Select-Object -Last 160 | ForEach-Object { "      $($_.Trim())" } } else { '    (it has no list of what it said here)' }
        Get-Process Narrator, *narrator* -ErrorAction SilentlyContinue | Stop-Process -Force; ends
    } }
}
Stop-Process $server -Force
exit 0
