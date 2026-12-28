# Which synthetic pointer devices this Windows makes, by every kind of wish.
mkdir out -Force | Out-Null
Add-Type @'
using System; using System.Runtime.InteropServices;
public static class P {
  [DllImport("user32", SetLastError = true)] static extern IntPtr CreateSyntheticPointerDevice2(byte[] p); [DllImport("user32", SetLastError = true)] static extern IntPtr CreateSyntheticPointerDevice(int kind, uint most, int shows); [DllImport("user32")] static extern void DestroySyntheticPointerDevice(IntPtr d); [DllImport("user32")] static extern int GetSystemMetrics(int i); [DllImport("user32")] static extern bool GetPointerDevices(ref uint n, IntPtr all);
  public static string Try(int kind, int most, int shows, int w, int h, int options, bool packed) { var b = new byte[64]; int o = 0; Action<int> put = v => { BitConverter.GetBytes(v).CopyTo(b, o); o += 4; }; put(kind); put(most); put(shows); if (!packed) o = 16; o += 8; put(w); put(h); put(options); var d = CreateSyntheticPointerDevice2(b); int e = Marshal.GetLastWin32Error(); if (d != IntPtr.Zero) DestroySyntheticPointerDevice(d); return d == IntPtr.Zero ? "error " + e : "MADE"; }
  public static string Old(int kind) { var d = CreateSyntheticPointerDevice(kind, 1, 3); int e = Marshal.GetLastWin32Error(); if (d != IntPtr.Zero) DestroySyntheticPointerDevice(d); return d == IntPtr.Zero ? "error " + e : "MADE"; }
  public static string About() { uint n = 0; GetPointerDevices(ref n, IntPtr.Zero); return "digitizers " + GetSystemMetrics(94) + ", touches " + GetSystemMetrics(95) + ", pointer devices " + n; }
}
'@
[P]::About(); foreach ($k in 2, 3, 5) { "the older call, kind $k`: $([P]::Old($k))" }
foreach ($packed in $false, $true) { foreach ($k in 2, 3, 5) { foreach ($o in 0, 1, 3) { foreach ($s in 1, 3) { $w, $h = $(if ($o) { 12000, 8000 } else { 0, 0 }); "kind $k, options $o, shows $s, packed $packed`: $([P]::Try($k, $(if ($k -eq 3) { 1 } else { 2 }), $s, $w, $h, $o, $packed))" } } } }
"keys: $((Get-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\PrecisionTouchPad' -ErrorAction SilentlyContinue | Out-String).Trim())"
"services: $((Get-Service | Where-Object { $_.Name -match 'TabletInput|TextInput|hidserv|vhf' } | ForEach-Object { "$($_.Name) $($_.Status)" }) -join ', ')"
exit 0
