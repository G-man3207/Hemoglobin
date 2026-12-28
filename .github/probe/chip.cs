// What the graphics card of this computer can unpack by itself, as Direct3D 11 says it.
using System; using System.Runtime.InteropServices; using System.Text; using System.Collections.Generic;
public static class Chip {
  [DllImport("d3d11")] static extern int D3D11CreateDevice(IntPtr adapter, int kind, IntPtr software, uint flags, IntPtr levels, uint count, uint version, out IntPtr device, out int level, out IntPtr context);
  [DllImport("dxgi")] static extern int CreateDXGIFactory1(ref Guid iid, out IntPtr factory);
  [UnmanagedFunctionPointer(CallingConvention.StdCall)] delegate int Each(IntPtr me, uint i, out IntPtr x);
  [UnmanagedFunctionPointer(CallingConvention.StdCall)] delegate int Ask(IntPtr me, ref Guid iid, out IntPtr x);
  [UnmanagedFunctionPointer(CallingConvention.StdCall)] delegate int Desc(IntPtr me, IntPtr into);
  [UnmanagedFunctionPointer(CallingConvention.StdCall)] delegate uint Count(IntPtr me);
  [UnmanagedFunctionPointer(CallingConvention.StdCall)] delegate int Profile(IntPtr me, uint i, out Guid g);
  [UnmanagedFunctionPointer(CallingConvention.StdCall)] delegate int Can(IntPtr me, ref Guid g, int format, out int yes);
  static Delegate At(IntPtr o, int i, Type t) { return Marshal.GetDelegateForFunctionPointer(Marshal.ReadIntPtr(Marshal.ReadIntPtr(o), i * IntPtr.Size), t); }
  static readonly Dictionary<string, string> Names = new Dictionary<string, string> {
    { "1b81be68-a0c7-11d3-b984-00c04f2e73c5", "H.264" }, { "5b11d51b-2f4c-4452-bcc3-09f2a1160cc0", "HEVC" }, { "107af0e0-ef1a-4d19-aba8-67a163073d13", "HEVC 10 bits" },
    { "463707f8-a1d0-4585-876d-83aa6d60b89e", "VP9" }, { "a4c749ef-6ecf-48aa-8448-50a7a1165ff7", "VP9 10 bits" }, { "b8be4ccb-cf53-46ba-8d59-d6b8a6da5d2a", "AV1" }, { "ee27417f-5e28-4e65-beea-1d26b508adc9", "MPEG-2" }, { "1b81bea3-a0c7-11d3-b984-00c04f2e73c5", "VC-1" } };
  public static string Say() {
    var s = new StringBuilder(); var one = new Guid("770aae78-f26f-4dba-a829-253c83d1b387"); IntPtr factory; if (CreateDXGIFactory1(ref one, out factory) < 0) return "no DXGI";
    for (uint i = 0; ; i++) {
      IntPtr a; if (((Each)At(factory, 12, typeof(Each)))(factory, i, out a) < 0) break;
      // DXGI_ADAPTER_DESC1: 128 letters, then vendor and device, and the memory.
      var d = Marshal.AllocHGlobal(400); ((Desc)At(a, 10, typeof(Desc)))(a, d);
      s.AppendLine(string.Format("card {0}: {1}, vendor {2:x4} device {3:x4}, {4} MB of its own, flags {5}", i, Marshal.PtrToStringUni(d), Marshal.ReadInt32(d, 256), Marshal.ReadInt32(d, 260), Marshal.ReadInt64(d, 272) >> 20, Marshal.ReadInt32(d, 304)));
      IntPtr device, context; int level; int hr = D3D11CreateDevice(a, 0, IntPtr.Zero, 0x820, IntPtr.Zero, 0, 7, out device, out level, out context); s.Append(string.Format("  with films: {0:x8} level {1:x}; ", hr, level));
      if (hr < 0) { hr = D3D11CreateDevice(a, 0, IntPtr.Zero, 0x20, IntPtr.Zero, 0, 7, out device, out level, out context); s.Append(string.Format("without: {0:x8} level {1:x}; ", hr, level)); }
      if (hr >= 0) { var v = new Guid("10ec4d5b-975a-4689-b9e4-d0aac30fe333"); IntPtr films; if (((Ask)At(device, 0, typeof(Ask)))(device, ref v, out films) < 0) s.Append("it knows no films"); else {
        uint n = ((Count)At(films, 11, typeof(Count)))(films); s.Append(n + " ways: ");
        for (uint k = 0; k < n; k++) { Guid g; ((Profile)At(films, 12, typeof(Profile)))(films, k, out g); int nv12, p010; ((Can)At(films, 13, typeof(Can)))(films, ref g, 103, out nv12); ((Can)At(films, 13, typeof(Can)))(films, ref g, 104, out p010); string name; s.Append((Names.TryGetValue(g.ToString(), out name) ? name : g.ToString()) + (nv12 != 0 ? " NV12" : "") + (p010 != 0 ? " P010" : "") + ", "); } } }
      s.AppendLine();
    }
    return s.ToString();
  }
}
