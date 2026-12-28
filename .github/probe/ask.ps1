# Which addresses programs from the Store (packages) say they open, whether the registry has them where we look (HKEY_CLASSES_ROOT\SCHEME, 'URL Protocol'), and what Windows itself answers (AssocQueryStringW).
mkdir out -Force | Out-Null
Add-Type @"
using System; using System.Runtime.InteropServices; using System.Text;
public static class S { [DllImport("shlwapi", CharSet = CharSet.Unicode)] static extern int AssocQueryStringW(uint how, int what, string of, string verb, StringBuilder into, ref uint n);
  /// 4: the name of the program, 2: its file, 20: the number of the program among packages. 0x1000: `of` is a scheme.
  public static string Ask(string scheme, int what) { uint n = 1000; var b = new StringBuilder(1000); int got = AssocQueryStringW(0x1000, what, scheme, null, b, ref n); return got == 0 ? b.ToString() : got.ToString("X"); } }
"@
$seen = @{}
foreach ($p in Get-AppxPackage) { $m = Join-Path $p.InstallLocation 'AppxManifest.xml'; if (-not (Test-Path $m)) { continue }; foreach ($x in [regex]::Matches((Get-Content $m -Raw), '<\w+:Protocol\b[^>]*\bName="([^"]+)"')) { $seen[$x.Groups[1].Value] = $p.Name } }
foreach ($s in @($seen.Keys | Sort-Object) + 'mailto', 'tel', 'ms-word', 'zoommtg', 'http', 'nothing-has-this') { $k = "Registry::HKEY_CLASSES_ROOT\$s"; $has = if (Test-Path $k) { if ((Get-Item $k).GetValueNames() -contains 'URL Protocol') { 'yes' } else { 'a key without' } } else { 'no key' }
  "$s ($($seen[$s])): registry $has; Windows: program '$([S]::Ask($s, 4))', file '$([S]::Ask($s, 2))'" }
exit 0
