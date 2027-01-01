# WHICH FONT CHROME TAKES ON WINDOWS for each of 28,005 characters that a page's own font may lack (fonts.mjs), in several fonts, weights and languages, and which characters each installed font has (have.txt: family|file|index|weight|italic|mono|ranges). Without our program. Then signs-sim.py
$ErrorActionPreference = 'Continue'; $ProgressPreference = 'SilentlyContinue'; mkdir out -Force | Out-Null; Add-Type -AssemblyName PresentationCore, WindowsBase
$chrome = @("$env:ProgramFiles\Google\Chrome\Application\chrome.exe", "${env:ProgramFiles(x86)}\Google\Chrome\Application\chrome.exe", "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe" | Where-Object { Test-Path $_ })[0]
"$((Get-CimInstance Win32_OperatingSystem).Caption), $(Split-Path $chrome -Leaf) $((Get-Item $chrome).VersionInfo.ProductVersion), node $(node --version)"
Add-Type -ReferencedAssemblies PresentationCore, WindowsBase, System.Xaml @'
using System; using System.Collections.Generic; using System.IO; using System.Linq; using System.Text; using System.Windows.Media;
public static class Have { public static int All(string to) { var o = new StringBuilder(); int n = 0;
  foreach (var f in Directory.GetFiles(Environment.GetFolderPath(Environment.SpecialFolder.Fonts)).OrderBy(x => x)) { var e = Path.GetExtension(f).ToLower(); if (e != ".ttf" && e != ".ttc" && e != ".otf" && e != ".otc") continue;
    for (int i = 0; i < 20; i++) { GlyphTypeface g; try { g = new GlyphTypeface(new Uri("file:///" + f.Replace('\\', '/') + (e == ".ttc" || e == ".otc" ? "#" + i : ""))); } catch (Exception) { break; }
      var c = g.CharacterToGlyphMap.Where(p => p.Value != 0).Select(p => p.Key).OrderBy(x => x).ToList(); var r = new StringBuilder(); for (int k = 0; k < c.Count; ) { int m = k; while (m + 1 < c.Count && c[m + 1] == c[m] + 1) m++; r.Append(r.Length > 0 ? " " : "").Append(c[k].ToString("x")); if (m > k) r.Append('-').Append(c[m].ToString("x")); k = m + 1; }
      ushort a, b; double wa = 0, wb = 0; if (g.CharacterToGlyphMap.TryGetValue('i', out a) && g.CharacterToGlyphMap.TryGetValue('M', out b)) { wa = g.AdvanceWidths[a]; wb = g.AdvanceWidths[b]; }
      o.Append(string.Join("|", new[] { g.Win32FamilyNames.Values.First() + "/" + g.FamilyNames.Values.First(), Path.GetFileName(f), i.ToString(), g.Weight.ToOpenTypeWeight().ToString(), g.Style.ToString(), wa > 0 && wa == wb ? "mono" : "", r.ToString() })).Append('\n'); n++; if (e == ".ttf" || e == ".otf") break; } }
  File.WriteAllText(to, o.ToString(), new UTF8Encoding(false)); return n; } }
'@
"$([Have]::All("$PWD\out\have.txt")) fonts read"
foreach ($x in @('arial', 'Arial', 400, 'en'), @('arial-700', 'Arial', 700, 'en'), @('segoe', '"Segoe UI"', 400, 'en'), @('times', '"Times New Roman"', 400, 'en'), @('consolas', 'Consolas', 400, 'en'), @('arial-ja', 'Arial', 400, 'ja'), @('arial-ko', 'Arial', 400, 'ko'), @('arial-zh-tw', 'Arial', 400, 'zh-TW')) { & node .github\probe\fonts.mjs $chrome .github\probe\points.txt "$PWD\out\$($x[0]).txt" $x[1].Replace('"', "'") $x[2] $x[3] 2>&1 | Select-Object -Last 2 }
exit 0
