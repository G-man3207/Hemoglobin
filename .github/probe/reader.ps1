# What UI Automation sees of our window, as Narrator and test tools do: dot-source it. `tree` prints what is in the window, `one NAME` finds a thing.
Add-Type -AssemblyName UIAutomationClient, UIAutomationTypes, WindowsBase
$A = [System.Windows.Automation.AutomationElement]; $Tree = [System.Windows.Automation.TreeWalker]; $Scope = [System.Windows.Automation.TreeScope]
function patterns_of($e) { ($e.GetSupportedPatterns() | ForEach-Object { $_.ProgrammaticName -replace 'PatternIdentifiers.Pattern', '' }) -join ',' }
function line_of($e) { $c = $e.Current; $r = $c.BoundingRectangle; "$($c.ControlType.ProgrammaticName -replace 'ControlType.','') '$($c.Name)'$(if ($c.LocalizedControlType) { " ($($c.LocalizedControlType))" })$(if ($c.HasKeyboardFocus) { ' FOCUS' })$(if (-not $c.IsEnabled) { ' off' }) [$(if ($r.IsEmpty) { 'nowhere' } else { "$([int]$r.X),$([int]$r.Y) $([int]$r.Width)x$([int]$r.Height)" })] $(patterns_of $e)" }
function tree($e, $walker = $Tree::RawViewWalker, $deep = 0, $most = 12) {
    (' ' * 2 * $deep) + (line_of $e)
    if ($deep -ge $most) { return }
    for ($c = $walker.GetFirstChild($e); $c; $c = $walker.GetNextSibling($c)) { tree $c $walker ($deep + 1) $most }
}
function window_of { $A::RootElement.FindFirst($Scope::Children, (New-Object System.Windows.Automation.PropertyCondition $A::ClassNameProperty, 'Hemoglobin')) }
function one($name, $in = (window_of)) { $in.FindFirst($Scope::Descendants, (New-Object System.Windows.Automation.PropertyCondition $A::NameProperty, $name)) }
