# What people hear on Windows: the pages of tools/access-day with real screen readers. NVDA with ours (next/) and Chrome, each word that it says, and Narrator with ours.
# Readers has more: 'Events' writes down what programs hear by UI Automation, and 'Debug' has NVDA write down what it hears and what it makes of that.
param([string]$Who = 'ours Chrome', [string]$Readers = 'NVDA Narrator', [string]$Pages = 'book live values')
mkdir out, site -Force | Out-Null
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
    $url = "http://127.0.0.1:8765/$page.html"
    if ($who -eq 'ours') { $script:p = Start-Process .\hemo.exe $url -PassThru -NoNewWindow; $class = 'Hemoglobin' } else { $script:p = Start-Process $chrome "--user-data-dir=$env:TEMP\access-$(Get-Random) --no-first-run --no-default-browser-check --window-position=40,20 --window-size=940,700 $url" -PassThru; $class = 'Chrome_WidgetWin_1' }
    foreach ($i in 1..100) { $script:w = [W]::Find($class); if ($script:w -ne [IntPtr]::Zero) { break }; Start-Sleep -Milliseconds 100 }; Start-Sleep 4; [W]::SetForegroundWindow($script:w) | Out-Null; Start-Sleep 1
}
function ends { Get-Process hemo, chrome -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 2 }
# The steps that access wrote down, for each page: keys, and what they are about.
$steps = @{
    book = @(@('it came'), @('Tab to the reference', 'key', 'tab'), @('Enter, nothing in it', 'key', 'enter'), @('ab and Enter', 'type', 'ab', 'key', 'enter'), @('123', 'key', 'ctrl+a', 'type', '123'), @('Tab to the date', 'key', 'tab'), @('up', 'key', 'up'), @('right', 'key', 'right'), @('up', 'key', 'up'), @('right', 'key', 'right'), @('up', 'key', 'up'), @('Tab on', 'key', 'tab'), @('Space', 'key', 'space'), @('Escape', 'key', 'escape'), @('Tab to the seat', 'key', 'tab'), @('down', 'key', 'down'), @('Tab to the tick', 'key', 'tab'), @('Space', 'key', 'space'), @('Tab to the button', 'key', 'tab'), @('Enter', 'key', 'enter'))
    live = @(@('it came'), @('Tab to the button', 'key', 'tab')) + @(1..9 | ForEach-Object { , @("Space $_", 'key', 'space', 'wait', '900') })
    values = @(@('it came'), @('Tab 1', 'key', 'tab'), @('Tab 2', 'key', 'tab'), @('Tab 3', 'key', 'tab'))
}
if ($Readers -match 'Events') {
    Add-Type -ReferencedAssemblies UIAutomationClient, UIAutomationTypes, WindowsBase @"
using System; using System.Collections.Generic; using System.Diagnostics; using System.Windows.Automation;
public static class Ear {
  static List<string> all = new List<string>(); static Stopwatch t = Stopwatch.StartNew();
  static string Who(object s) { try { var e = (AutomationElement)s; return e.Current.ControlType.ProgrammaticName.Replace("ControlType.", "") + " '" + e.Current.Name + "'"; } catch (Exception x) { return x.GetType().Name; } }
  static void Put(string s) { lock (all) all.Add(t.ElapsedMilliseconds + " ms " + s); }
  public static void On(IntPtr w) {
    var on = new System.Threading.Thread(() => {
      var e = AutomationElement.FromHandle(w);
      Automation.AddAutomationPropertyChangedEventHandler(e, TreeScope.Subtree, (s, a) => Put(a.Property.ProgrammaticName + " = " + a.NewValue + " of " + Who(s)), TogglePattern.ToggleStateProperty, ValuePattern.ValueProperty, RangeValuePattern.ValueProperty, AutomationElement.NameProperty, ExpandCollapsePattern.ExpandCollapseStateProperty, SelectionItemPattern.IsSelectedProperty);
      foreach (var x in new[] { SelectionItemPattern.ElementSelectedEvent, TextPattern.TextSelectionChangedEvent, TextPattern.TextChangedEvent }) Automation.AddAutomationEventHandler(x, e, TreeScope.Subtree, (s, a) => Put(a.EventId.ProgrammaticName + " of " + Who(s)));
      Automation.AddAutomationFocusChangedEventHandler((s, a) => Put("focus " + Who(s)));
    }); on.SetApartmentState(System.Threading.ApartmentState.MTA); on.Start(); on.Join(20000);
  }
  public static string[] Said() { lock (all) { var x = all.ToArray(); all.Clear(); return x; } }
}
"@
    foreach ($who in $Who -split ' ') { foreach ($page in $Pages -split ' ') {
        "=== events, $who, $page"; opens $who $page; [Ear]::On($script:w); hands wait 1500; $null = [Ear]::Said()
        foreach ($s in $steps[$page]) { if ($s.Count -gt 1) { hands $s[1..($s.Count - 1)] }; hands wait 900; "    $($s[0]): $([Ear]::Said() -join ' | ')" }
        ends
    } }
}
if ($Readers -match 'NVDA') {
    $by = if ($env:GH_TOKEN) { @{ Authorization = "Bearer $env:GH_TOKEN" } } else { @{} }
    Invoke-WebRequest (((Invoke-RestMethod https://api.github.com/repos/nvaccess/nvda/releases/latest -Headers $by).assets | Where-Object name -like 'nvda_*.exe' | Select-Object -First 1).browser_download_url) -OutFile C:\nvda.exe -UseBasicParsing
    Start-Process C:\nvda.exe '--create-portable-silent --portable-path=C:\nvda --minimal' -Wait
    mkdir C:\nvda\userConfig -Force | Out-Null; "[general]`n`tshowWelcomeDialogAtStartup = False`n[update]`n`tautoCheck = False`n`taskedAllowUsageStats = True$(if ($Readers -match 'Debug') { "`n[debugLog]`n`tUIA = True`n`tevents = True" })" | Set-Content C:\nvda\userConfig\nvda.ini -Encoding ascii
    $quoted = '''((?:[^''\\]|\\.)*)''|"((?:[^"\\]|\\.)*)"'
    function says($what) {
        hands wait 1100; $all = @(Get-Content C:\nvda.log -Encoding utf8); $new = @($all | Select-Object -Skip $script:read); $script:read = $all.Count
        $words = @($new | Where-Object { $_ -like 'Speaking *' } | ForEach-Object { @([regex]::Matches($_, $script:quoted) | ForEach-Object { $_.Groups[1].Value + $_.Groups[2].Value } | Where-Object { $_ -notmatch '^en(_US)?$' }) -join ', ' })
        "    $what`: " + ($words -join ' | '); $new | Where-Object { $_ -match '^(ERROR|CRITICAL)' } | Select-Object -First 2 | ForEach-Object { "      $_" }
    }
    foreach ($who in $Who -split ' ') { foreach ($page in $Pages -split ' ') {
        "=== NVDA $([Diagnostics.FileVersionInfo]::GetVersionInfo('C:\nvda\nvda.exe').ProductVersion), $who, $page"
        opens $who $page; Remove-Item C:\nvda.log -ErrorAction SilentlyContinue; Start-Process C:\nvda\nvda.exe "--log-level=$(if ($Readers -match 'Debug') { 10 } else { 12 }) --log-file=C:\nvda.log --minimal --disable-addons"; hands wait 9000; $script:read = 0; [W]::SetForegroundWindow($script:w) | Out-Null; hands wait 1500
        foreach ($s in $steps[$page]) { if ($s.Count -gt 1) { hands $s[1..($s.Count - 1)] }; says $s[0] }
        shot "nvda-$who-$page"; Copy-Item C:\nvda.log "out\nvda-$who-$page.log"; Start-Process C:\nvda\nvda.exe '--quit' -Wait; ends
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
    foreach ($page in $Pages -split ' ') {
        "=== Narrator, ours, $page"; opens 'ours' $page; Start-Process narrator; hands wait 9000; Get-Process *narratorhome* -ErrorAction SilentlyContinue | Stop-Process; [W]::ShowWindow($script:w, 9) | Out-Null; [W]::SetForegroundWindow($script:w) | Out-Null; hands wait 2500
        foreach ($s in $steps[$page]) { if ($s.Count -gt 1) { hands $s[1..($s.Count - 1)] }; hands wait 1700; Set-Clipboard '-'; hands key caps+ctrl+x wait 400; "    $($s[0]): $(Get-Clipboard)" }
        shot "narrator-$page"; $all = recap; if ($all) { "    ALL THAT IT SAID:"; $all | ForEach-Object { $_ -split "`n" } | Where-Object { $_.Trim() } | Select-Object -Last 160 | ForEach-Object { "      $($_.Trim())" } } else { '    (it has no list of what it said here)' }
        Get-Process Narrator, *narrator* -ErrorAction SilentlyContinue | Stop-Process -Force; ends
    }
}
Stop-Process $server -Force
exit 0
