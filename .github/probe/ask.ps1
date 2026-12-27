$ErrorActionPreference = 'Continue'; $ProgressPreference = 'SilentlyContinue'
mkdir out -Force | Out-Null
Add-Type -AssemblyName System.Drawing, System.Windows.Forms
Add-Type -Path .github\probe\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms
[Hands]::Sharp()
$n = 0
function shot($name) { $script:n++; [Hands]::Shot("$PWD\out\$('{0:00}' -f $script:n)-$name.png") }
function part($name, $do) { "=== $name"; try { & $do 2>&1 | Out-String -Width 220 } catch { "FAILED: $_" } }
part 'who comes to the front' {
    $p = Start-Process notepad -PassThru; Start-Sleep 3
    Start-Process powershell "-NoProfile -ExecutionPolicy Bypass -File $PWD\.github\probe\front.ps1 $PWD\out\front.txt" -Wait
    Get-Content out\front.txt
    Get-Process notepad -ErrorAction SilentlyContinue | Stop-Process
}
part 'spelling' {
    Add-Type -TypeDefinition @'
using System; using System.Runtime.InteropServices; using System.Collections.Generic; using System.Runtime.InteropServices.ComTypes;
public static class Spell {
    [ComImport, Guid("7AB36653-1796-484B-BDFA-E74F1DB7C1DC")] class Factory { }
    [ComImport, Guid("8E018A9D-2415-4677-BF08-794EA61F94BB"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)] interface IFactory { IEnumString Languages(); [return: MarshalAs(UnmanagedType.Bool)] bool Has([MarshalAs(UnmanagedType.LPWStr)] string l); IChecker Make([MarshalAs(UnmanagedType.LPWStr)] string l); }
    [ComImport, Guid("B6FD0B71-E2BC-4653-8D05-F197E412770B"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)] interface IChecker { [return: MarshalAs(UnmanagedType.LPWStr)] string Language(); IErrors Check([MarshalAs(UnmanagedType.LPWStr)] string t); IEnumString Suggest([MarshalAs(UnmanagedType.LPWStr)] string w); }
    [ComImport, Guid("803E3BD4-2828-4410-8290-418D1D73C762"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)] interface IErrors { [PreserveSig] int Next([MarshalAs(UnmanagedType.IUnknown)] out object e); }
    static List<string> All(IEnumString e) { var o = new List<string>(); var one = new string[1]; while (e.Next(1, one, IntPtr.Zero) == 0) o.Add(one[0]); return o; }
    public static string Try() {
        var f = (IFactory)new Factory(); var said = string.Join(" ", All(f.Languages()));
        foreach (var l in new[] { "en-US", "sv-SE", "de-DE" }) if (f.Has(l)) { var from = DateTime.Now; var c = f.Make(l); object e; said += "\n" + l + ": hosue " + (c.Check("hosue").Next(out e) == 0 ? "wrong, " + string.Join(" ", All(c.Suggest("hosue"))) : "right") + ", " + (DateTime.Now - from).TotalMilliseconds + " ms"; }
        return said;
    }
}
'@
    [Spell]::Try()
}
part 'ClearType' {
    Add-Type -TypeDefinition 'using System.Runtime.InteropServices; public static class Smooth { [DllImport("user32")] static extern bool SystemParametersInfoW(uint what, int a, out uint b, uint how); public static string Try() { string s = ""; foreach (uint w in new uint[] { 0x4A, 0x200A, 0x200C, 0x2012, 0x1048 }) { uint v; SystemParametersInfoW(w, 0, out v, 0); s += w.ToString("x") + "=" + v + " "; } return s; } }'
    [Smooth]::Try()
    Get-ItemProperty 'HKCU:\Control Panel\Desktop' | Format-List FontSmoothing*
    Get-ChildItem HKCU:\Software\Microsoft\Avalon.Graphics -ErrorAction SilentlyContinue | Get-ItemProperty
}
part 'media display' {
    [Windows.Media.Control.GlobalSystemMediaTransportControlsSessionManager, Windows.Media.Control, ContentType = WindowsRuntime] | Out-String
}
part 'notifications' {
    [void][Windows.UI.Notifications.ToastNotificationManager, Windows.UI.Notifications, ContentType = WindowsRuntime]; [void][Windows.Data.Xml.Dom.XmlDocument, Windows.Data.Xml.Dom, ContentType = WindowsRuntime]
    $key = 'HKCU:\Software\Classes\AppUserModelId\Hemoglobin'; New-Item $key -Force | Out-Null; Set-ItemProperty $key DisplayName Hemoglobin
    foreach ($i in 1, 2) {
        $x = [Windows.Data.Xml.Dom.XmlDocument]::new(); $x.LoadXml("<toast launch='t$i'><visual><binding template='ToastGeneric'><text>Bread $i</text><text>It is ready</text></binding></visual><actions><action content='Eat it' arguments='a$i'/><action content='Later' arguments='b$i'/></actions></toast>")
        $t = [Windows.UI.Notifications.ToastNotification]::new($x); $t.Tag = "$i"
        $notifier = [Windows.UI.Notifications.ToastNotificationManager]::CreateToastNotifier('Hemoglobin'); "setting: $($notifier.Setting)"; $notifier.Show($t); Start-Sleep -Milliseconds 700
    }
    shot toasts; Start-Sleep 2; shot toasts-later
    "in the center: $([Windows.UI.Notifications.ToastNotificationManager]::History.GetHistory('Hemoglobin').Count)"
}
part 'voices and Narrator' {
    Get-ChildItem C:\Windows\System32\Narrator.exe, C:\Windows\System32\Speech_OneCore -ErrorAction SilentlyContinue | Format-Table Name, Length
    Get-ChildItem HKLM:\SOFTWARE\Microsoft\Speech_OneCore\Voices\Tokens, HKLM:\SOFTWARE\Microsoft\Speech\Voices\Tokens | Select-Object -ExpandProperty PSChildName
    Start-Process narrator; Start-Sleep 8; shot narrator; Get-Process *narr* | Format-Table Name, Id, StartTime
    Get-Process *narr* | Stop-Process -Force
}
part 'NVDA' {
    $r = Invoke-RestMethod https://api.github.com/repos/nvaccess/nvda/releases/latest; $a = $r.assets | Where-Object name -like 'nvda_*.exe' | Select-Object -First 1; "$($r.tag_name) $($a.name) $($a.size)"
    Invoke-WebRequest $a.browser_download_url -OutFile C:\nvda.exe -UseBasicParsing
    $from = Get-Date; Start-Process C:\nvda.exe '--create-portable-silent --portable-path=C:\nvda --minimal' -Wait; "$([int]((Get-Date) - $from).TotalSeconds) s"; (Get-ChildItem C:\nvda | Select-Object -First 8 -ExpandProperty Name) -join ' '
    Start-Process notepad; Start-Sleep 2; Start-Process C:\nvda\nvda.exe '--log-level=12 --log-file=C:\nvda.log --minimal --disable-addons'; Start-Sleep 12; [Hands]::Do(@('type', 'hello', 'key', 'home', 'key', 'right', 'wait', 1500)); shot nvda
    Get-Process nvda | Format-Table Name, Id; Get-Content C:\nvda.log | Select-Object -Last 60
    Start-Process C:\nvda\nvda.exe '--quit' -Wait; Get-Process notepad | Stop-Process
}
exit 0
