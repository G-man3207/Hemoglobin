# marked.ps1 TIMES HOW: fetches the marked text of whatever has the keyboard by the managed library of Windows (UIAutomationClient), so many times. HOW: selection, whole, minus (GetText(-1)), or visible.
param([int]$times = 30, [string]$how = 'selection')
Add-Type -AssemblyName UIAutomationClient, UIAutomationTypes; $e = [System.Windows.Automation.AutomationElement]::FocusedElement; $c = $e.Current; $p = $null
if (-not $e.TryGetCurrentPattern([System.Windows.Automation.TextPattern]::Pattern, [ref]$p)) { "'$($c.Name)' $($c.LocalizedControlType) of $($c.FrameworkId): no text"; exit 5 }
$said = @{}; foreach ($i in 1..$times) { $r = switch ($how) { 'whole' { $p.DocumentRange } 'visible' { $p.GetVisibleRanges()[0] } default { $p.GetSelection()[0] } }; $t = if ($how -eq 'minus') { $r.GetText(-1) } else { $r.GetText(200) }; $said["$t"]++ }
"'$($c.Name)' $($c.LocalizedControlType) of $($c.FrameworkId): $(($said.Keys | ForEach-Object { "'$_' x $($said[$_])" }) -join ', ')"; exit 0
