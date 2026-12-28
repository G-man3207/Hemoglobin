# Which tables the fonts of Windows have, tag and length: of the emoji font, and of all that have colours.
mkdir out -Force | Out-Null
function u16($d, $i) { $d[$i] * 256 + $d[$i + 1] }
function u32($d, $i) { [long]$d[$i] * 16777216 + $d[$i + 1] * 65536 + $d[$i + 2] * 256 + $d[$i + 3] }
foreach ($f in Get-ChildItem C:\Windows\Fonts -Include *.ttf, *.ttc, *.otf -Recurse) {
  $d = [IO.File]::ReadAllBytes($f.FullName); $at = 0; if ([Text.Encoding]::ASCII.GetString($d, 0, 4) -eq 'ttcf') { $at = u32 $d 12 }
  $t = [ordered]@{}; $n = u16 $d ($at + 4); for ($i = 0; $i -lt $n; $i++) { $e = $at + 12 + 16 * $i; $t[[Text.Encoding]::ASCII.GetString($d, $e, 4)] = @((u32 $d ($e + 8)), (u32 $d ($e + 12))) }
  if ($f.Name -ne 'seguiemj.ttf' -and -not ($t.Keys | Where-Object { $_ -match 'COLR|CBDT|sbix|SVG ' })) { continue }
  "$($f.Name) $($d.Length) bytes, version $($f.VersionInfo.FileVersion): $(($t.Keys | Sort-Object { -$t[$_][1] } | ForEach-Object { "$_ $($t[$_][1])" }) -join ', ')"
  if ($t.Contains('COLR')) { $c = $t['COLR'][0]; "  COLR version $(u16 $d $c), $(u16 $d ($c + 2)) glyphs of version 0 with $(u16 $d ($c + 12)) layers$(if ((u16 $d $c) -ge 1) { $o = 14..33 | Where-Object { ($_ - 14) % 4 -eq 0 } | ForEach-Object { u32 $d ($c + $_) }; ", offsets of BaseGlyphList, LayerList, ClipList, VarIndexMap, VarStore: $($o -join ' '), BaseGlyphList has $(if ($o[0]) { u32 $d ($c + $o[0]) }), LayerList $(if ($o[1]) { u32 $d ($c + $o[1]) })" })" }
  if ($t.Contains('maxp')) { "  glyphs $(u16 $d ($t['maxp'][0] + 4)), CPAL: $(if ($t.Contains('CPAL')) { $p = $t['CPAL'][0]; "$(u16 $d ($p + 2)) colours, $(u16 $d ($p + 4)) palettes" })" }
}
exit 0
