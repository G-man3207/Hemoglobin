# A website of a company, on http.sys as IIS is: site.ps1 LOG PREFIX [bound] [each]. /open is for everybody, /ntlm asks for NTLM alone, /both for Basic, too, and all else for Negotiate and NTLM. bound: only answers that are tied to the certificate count. each: every request has to say it anew.
param($log, $prefix, $bound, $each)
Add-Type -TypeDefinition @'
using System; using System.IO; using System.Net; using System.Text; using System.Threading; using System.Security.Authentication.ExtendedProtection;
public static class Site {
  static object gate = new object(); static string log;
  static void Say(string s) { lock (gate) for (int i = 0; i < 50; i++) try { File.AppendAllText(log, s + "\r\n"); return; } catch (IOException) { Thread.Sleep(7); } }
  public static void Run(string file, string prefix, bool bound, bool each) {
    log = file; var l = new HttpListener(); l.Prefixes.Add(prefix); l.UnsafeConnectionNtlmAuthentication = !each; l.Realm = "the cellar";
    l.AuthenticationSchemeSelectorDelegate = r => { var p = r.Url.AbsolutePath; return p.StartsWith("/open") || r.HttpMethod == "OPTIONS" ? AuthenticationSchemes.Anonymous : p.StartsWith("/ntlm") ? AuthenticationSchemes.Ntlm : p.StartsWith("/both") ? AuthenticationSchemes.IntegratedWindowsAuthentication | AuthenticationSchemes.Basic : AuthenticationSchemes.IntegratedWindowsAuthentication; };
    if (bound) l.ExtendedProtectionPolicy = new ExtendedProtectionPolicy(PolicyEnforcement.Always, ProtectionScenario.TransportSelected, null);
    l.Start(); Say("listens at " + prefix);
    while (true) { var c = l.GetContext(); ThreadPool.QueueUserWorkItem(_ => { try { Answer(c); } catch (Exception e) { Say("broken: " + e.Message); } }); }
  }
  static void Answer(HttpListenerContext c) {
    long n = 0; var b = new byte[65536]; int k; while ((k = c.Request.InputStream.Read(b, 0, b.Length)) > 0) n += k;
    var who = c.User == null ? "nobody" : c.User.Identity.Name.Substring(c.User.Identity.Name.IndexOf('\\') + 1) + " by " + c.User.Identity.AuthenticationType;
    Say(string.Format("{0:HH:mm:ss.fff} {1} {2} on {3}: {4}{5}", DateTime.Now, c.Request.HttpMethod, c.Request.Url, c.Request.RemoteEndPoint.Port, who, n > 0 ? ", " + n + " bytes" : ""));
    var html = "<!doctype html><meta charset=utf-8><title>" + who + "</title><h1>" + who + "</h1><p>" + c.Request.HttpMethod + " " + c.Request.Url.AbsolutePath + ", " + n + " bytes</p>";
    if (c.Request.Url.AbsolutePath.StartsWith("/page")) html += "<pre id=o></pre><script>(async () => { const t = performance.now(); const a = await Promise.all(Array(24).fill().map((_, i) => fetch('/x' + i).then(r => r.status))); const s = performance.now(); const b = []; for (let i = 0; i < 10; i++) b.push((await fetch('/y' + i)).status); const m = performance.now(); const u = await fetch('/up', { method: 'POST', body: new Uint8Array(3e6) }).then(r => r.status, e => String(e)); const z = performance.now(); const w = await fetch('/z', { credentials: 'omit' }).then(r => r.status, e => String(e)); document.title = [a.filter(x => x == 200).length + ' of 24 in ' + Math.round(s - t), b.filter(x => x == 200).length + ' of 10 in ' + Math.round(m - s), 'post ' + u + ' in ' + Math.round(z - m), 'without me ' + w].join(', ') })()</script>";
    var o = Encoding.UTF8.GetBytes(html); c.Response.ContentType = "text/html"; c.Response.Headers["Cache-Control"] = "no-store"; c.Response.ContentLength64 = o.Length; if (c.Request.HttpMethod != "HEAD") c.Response.OutputStream.Write(o, 0, o.Length); c.Response.Close();
  }
}
'@
[Site]::Run($log, $prefix, [bool]$bound, [bool]$each)
