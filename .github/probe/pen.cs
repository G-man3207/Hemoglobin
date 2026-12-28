// A pen that pretends: [Pen]::Do(STEP...), places from the upper left of the window in front, in pixels.
//   near X Y   down X Y PRESSURE   go X Y PRESSURE (from where it is, in 20 steps)   up   away   wait MS   barrel 0|1   rubber 0|1   tilt X Y
using System; using System.Collections.Generic; using System.Drawing; using System.Runtime.InteropServices; using System.Threading;
public static class Pen {
    [DllImport("user32", SetLastError = true)] static extern IntPtr CreateSyntheticPointerDevice(int kind, uint most, int shows);
    [DllImport("user32", SetLastError = true)] static extern bool InjectSyntheticPointerInput(IntPtr device, byte[] all, uint count);
    [DllImport("user32")] static extern IntPtr SetThreadDpiAwarenessContext(IntPtr c);
    static IntPtr device; static int x, y, pressure, tx, ty; static bool touches, barrel, rubber;
    static void Tell(int does) {
        if (device == IntPtr.Zero) { device = CreateSyntheticPointerDevice(3, 1, 1); if (device == IntPtr.Zero) Console.WriteLine("no pen: " + Marshal.GetLastWin32Error()); }
        // POINTER_TYPE_INFO: what it is, and from byte 8 on POINTER_PEN_INFO.
        var all = new byte[152]; Action<int, int> put = (at, v) => BitConverter.GetBytes(v).CopyTo(all, at);
        put(0, 3); put(8, 3); put(12, 1); put(20, does); put(40, x); put(44, y);
        put(104, (barrel ? 1 : 0) | (rubber ? touches ? 4 : 2 : 0)); put(108, 13); put(112, touches ? pressure : 0); put(120, tx); put(124, ty);
        if (!InjectSyntheticPointerInput(device, all, 1)) Console.WriteLine("the pen can't " + does.ToString("x") + ": " + Marshal.GetLastWin32Error());
        Thread.Sleep(8);
    }
    public static void Do(int left, int top, object[] words) {
        SetThreadDpiAwarenessContext((IntPtr)(-4));
        var all = new Queue<string>(); foreach (var w in words) all.Enqueue(Convert.ToString(w)); Func<int> n = () => int.Parse(all.Dequeue());
        while (all.Count > 0) switch (all.Dequeue()) {
            case "near": x = left + n(); y = top + n(); Tell(0x20002); break;
            case "down": x = left + n(); y = top + n(); pressure = n(); Tell(0x20002); touches = true; Tell(0x10006); break;
            case "go": { int fx = x, fy = y, fp = pressure, gx = left + n(), gy = top + n(), gp = n(); for (int i = 1; i <= 20; i++) { x = fx + (gx - fx) * i / 20; y = fy + (gy - fy) * i / 20; pressure = fp + (gp - fp) * i / 20; Tell(touches ? 0x20006 : 0x20002); } break; }
            case "up": touches = false; Tell(0x40002); break;
            case "away": Tell(0x20000); break;
            // A real pen says so all the time where it is.
            case "wait": { int ms = n(); for (var until = DateTime.Now.AddMilliseconds(ms); DateTime.Now < until; ) Tell(touches ? 0x20006 : 0x20002); break; }
            case "rest": Thread.Sleep(n()); break;
            case "barrel": barrel = n() == 1; break;
            case "rubber": rubber = n() == 1; break;
            case "tilt": tx = n(); ty = n(); break;
        }
    }
}
