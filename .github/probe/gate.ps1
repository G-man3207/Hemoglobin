# A proxy of a company that wants to know who is there: gate.ps1 LOG PORT WAYS [close] (PowerShell 7, whose .NET can hear Windows' answers). close: it hangs up after its first question, as many do.
param($log, $port, $ways, $close)
Add-Type -TypeDefinition @'
using System; using System.IO; using System.Net; using System.Net.Security; using System.Net.Sockets; using System.Text; using System.Threading.Tasks;
public static class Gate {
  static string log; static object gate = new object(); static void Say(string s) { lock (gate) for (int i = 0; i < 50; i++) try { File.AppendAllText(log, DateTime.Now.ToString("HH:mm:ss.fff ") + s + "\r\n"); return; } catch (IOException) { System.Threading.Thread.Sleep(7); } }
  public static void Run(string file, int port, string ways, bool close) { log = file; var l = new TcpListener(IPAddress.Loopback, port); l.Start(); Say("listens at " + port + " for " + ways); while (true) { var c = l.AcceptTcpClient(); Task.Run(() => Guest(c, ways.Split(','), close)); } }
  static string Head(Stream s) { var b = new StringBuilder(); int x; while ((x = s.ReadByte()) >= 0) { b.Append((char)x); if (b.Length > 3 && b[^1] == '\n' && b[^2] == '\r' && b[^3] == '\n') return b.ToString(); } return ""; }
  static string Field(string head, string name) { foreach (var l in head.Split("\r\n")) if (l.StartsWith(name + ": ", StringComparison.OrdinalIgnoreCase)) return l.Substring(name.Length + 2); return ""; }
  static void Guest(TcpClient c, string[] ways, bool close) {
    var from = ((IPEndPoint)c.Client.RemoteEndPoint).Port; NegotiateAuthentication talk = null; string who = null;
    try { using (c) { var s = c.GetStream(); while (true) {
      var head = Head(s); if (head == "") return; var first = head.Split("\r\n")[0]; var said = Field(head, "Proxy-Authorization"); var next = "";
      if (who == null) {
        var words = said.Split(' ', 2);
        if (words.Length == 2 && Array.IndexOf(ways, words[0]) >= 0) {
          if (words[0] == "Basic") who = "Basic " + Encoding.UTF8.GetString(Convert.FromBase64String(words[1]));
          else { talk ??= new NegotiateAuthentication(new NegotiateAuthenticationServerOptions { Package = words[0] }); var o = talk.GetOutgoingBlob(Convert.FromBase64String(words[1]), out var status); if (status == NegotiateAuthenticationStatusCode.Completed) who = talk.RemoteIdentity.Name + " by " + talk.Package; else if (status == NegotiateAuthenticationStatusCode.ContinueNeeded) next = " " + Convert.ToBase64String(o); else { Say(from + " " + first + ": refused, " + status); talk = null; } }
        }
        if (who == null) {
          var ends = close && next == ""; var all = ""; foreach (var w in ways) all += "Proxy-Authenticate: " + w + (w == words[0] ? next : w == "Basic" ? " realm=\"gate\"" : "") + "\r\n";
          var body = "Who are you?"; var length = Field(head, "Content-Length"); if (length != "") { var left = int.Parse(length); var b = new byte[65536]; while (left > 0) left -= s.Read(b, 0, Math.Min(left, b.Length)); }
          if (next == "") Say(from + " " + first + ": asked, " + (said == "" ? "nothing said" : "said " + words[0]) + (ends ? ", hangs up" : ""));
          var a = Encoding.ASCII.GetBytes("HTTP/1.1 407 Proxy Authentication Required\r\n" + all + "Content-Length: " + body.Length + "\r\n" + (ends ? "Connection: close\r\n" : "") + "\r\n" + body); s.Write(a, 0, a.Length); if (ends) return; continue;
        }
      }
      Say(from + " " + first + ": " + who);
      var goal = first.Split(' ')[1];
      if (first.StartsWith("CONNECT ")) { var p = goal.LastIndexOf(':'); using var t = new TcpClient(goal.Substring(0, p).Trim('[', ']'), int.Parse(goal.Substring(p + 1))); var ok = Encoding.ASCII.GetBytes("HTTP/1.1 200 Go on\r\n\r\n"); s.Write(ok, 0, ok.Length); var f = t.GetStream(); Task.WaitAny(s.CopyToAsync(f), f.CopyToAsync(s)); return; }
      var u = new Uri(goal); using (var t = new TcpClient(u.Host, u.Port)) { var f = t.GetStream(); var h = first.Split(' ')[0] + " " + u.PathAndQuery + " HTTP/1.1\r\nHost: " + u.Authority + "\r\nConnection: close\r\n"; foreach (var l in head.Split("\r\n")[1..]) if (l != "" && !l.StartsWith("Host:") && !l.StartsWith("Proxy-") && !l.StartsWith("Connection:")) h += l + "\r\n"; var b = Encoding.Latin1.GetBytes(h + "\r\n"); f.Write(b, 0, b.Length); var length = Field(head, "Content-Length"); if (length != "") { var left = int.Parse(length); var d = new byte[65536]; while (left > 0) { var k = s.Read(d, 0, Math.Min(left, d.Length)); f.Write(d, 0, k); left -= k; } } f.CopyTo(s); return; }
    } } } catch (Exception e) { Say(from + " broken: " + e.Message); }
  }
}
'@
[Gate]::Run($log, [int]$port, $ways, [bool]$close)
