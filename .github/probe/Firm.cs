// A company with Kerberos, by the package Kerberos.NET: the realm CORP.TEST with anna in it, whose password is the second argument, and a website that takes tickets, on port 8090. The first argument is the file for the log.
using System; using System.Collections.Generic; using System.IO; using System.Linq; using System.Net; using System.Net.Sockets; using System.Security.Claims; using System.Security.Cryptography.X509Certificates; using System.Text; using System.Threading.Tasks;
using Microsoft.Extensions.Logging; using Kerberos.NET; using Kerberos.NET.Configuration; using Kerberos.NET.Crypto; using Kerberos.NET.Entities; using Kerberos.NET.Entities.Pac; using Kerberos.NET.Server;
public class Notes : ILoggerFactory, ILogger {
  public static Action<string> To; public void AddProvider(ILoggerProvider p) { } public ILogger CreateLogger(string n) => this; public void Dispose() { } public IDisposable BeginScope<T>(T s) => this; public bool IsEnabled(LogLevel l) => l >= LogLevel.Information;
  public void Log<T>(LogLevel l, EventId i, T s, Exception e, Func<T, Exception, string> f) { if (IsEnabled(l)) { var t = l + ": " + f(s, e) + (e == null ? "" : " " + e); To(t.Length > 900 ? t.Substring(0, 900) : t); } }
}
public class Firm : IRealmService, IRealmSettings, IPrincipalService, ITrustedRealmService {
  const string REALM = "CORP.TEST", SITE = "HTTP/krb.corp.test"; static string log; static readonly object gate = new object();
  public static readonly Dictionary<string, string> People = new Dictionary<string, string>(StringComparer.OrdinalIgnoreCase);
  static void Say(string s) { lock (gate) File.AppendAllText(log, DateTime.Now.ToString("HH:mm:ss.fff ") + s + "\r\n"); }
  public string Name => REALM; public IRealmSettings Settings => this; public IPrincipalService Principals => this; public ITrustedRealmService TrustedRealms => this; public Krb5Config Configuration { get; set; } public DateTimeOffset Now() => DateTimeOffset.UtcNow;
  public TimeSpan MaximumSkew => TimeSpan.FromMinutes(5); public TimeSpan SessionLifetime => TimeSpan.FromHours(10); public TimeSpan MaximumRenewalWindow => TimeSpan.FromDays(7); public KerberosCompatibilityFlags Compatibility => KerberosCompatibilityFlags.None;
  public IRealmReferral ProposeTransit(KrbTgsReq q, PreAuthenticationContext c) => null;
  public Task<IKerberosPrincipal> FindAsync(KrbPrincipalName n, string realm = null) => Task.FromResult(Find(n, realm));
  public IKerberosPrincipal Find(KrbPrincipalName n, string realm = null) { var name = n.FullyQualifiedName; Say("KDC: " + name + " of " + realm); name = name.Split('@')[0]; if (name.StartsWith("krbtgt", StringComparison.OrdinalIgnoreCase)) name = "krbtgt"; return People.ContainsKey(name) ? new One { Who = name } : null; }
  public X509Certificate2 RetrieveKdcCertificate() => null; public IExchangeKey RetrieveKeyCache(KeyAgreementAlgorithm a) => null; public IExchangeKey CacheKey(IExchangeKey k) => k;
  public static KerberosKey Key(string who, EncryptionType kind) => new KerberosKey(People[who], new PrincipalName(PrincipalNameType.NT_PRINCIPAL, REALM, new[] { who }), etype: kind, saltType: SaltType.ActiveDirectoryUser);
  class One : IKerberosPrincipal {
    static readonly SecurityIdentifier Home = new SecurityIdentifier(IdentifierAuthority.NTAuthority, new uint[] { 21, 2117794349, 2155833029, 3637845091 }, 0);
    public string Who; public string PrincipalName => Who; public DateTimeOffset? Expires => DateTimeOffset.UtcNow.AddYears(1); public PrincipalType Type => Who == "anna" ? PrincipalType.User : PrincipalType.Service;
    public IEnumerable<PaDataType> SupportedPreAuthenticationTypes => new[] { PaDataType.PA_ENC_TIMESTAMP };
    public SupportedEncryptionTypes SupportedEncryptionTypes => SupportedEncryptionTypes.Aes128CtsHmacSha196 | SupportedEncryptionTypes.Aes256CtsHmacSha196;
    public void Validate(X509Certificate2Collection c) { } public KerberosKey RetrieveLongTermCredential() => Key(Who, EncryptionType.AES256_CTS_HMAC_SHA1_96); public KerberosKey RetrieveLongTermCredential(EncryptionType e) => Key(Who, e);
    public PrivilegedAttributeCertificate GeneratePac() => new PrivilegedAttributeCertificate { LogonInfo = new PacLogonInfo { DomainName = "CORP", UserName = Who, UserDisplayName = Who, DomainSid = Home, UserSid = new SecurityIdentifier(Home, 1138), GroupSid = new SecurityIdentifier(Home, 513), LogonTime = DateTimeOffset.UtcNow, ServerName = "kdc", UserAccountControl = UserAccountControlFlags.ADS_UF_NORMAL_ACCOUNT, UserFlags = UserFlags.LOGON_WINLOGON } };
  }
  public static async Task Main(string[] a) {
    log = a[0]; People["anna"] = a[1]; People[SITE] = "A long word for the site 1"; People["krbtgt"] = "A long word for the tickets 1";
    var options = new KdcServerOptions { DefaultRealm = REALM, IsDebug = true, Log = new Notes() }; Notes.To = Say; options.RealmLocator = r => new Firm { Configuration = options.Configuration };
    var server = new KdcServer(options); var kdc = new TcpListener(IPAddress.Loopback, 88); kdc.Start(); _ = Task.Run(async () => { while (true) { var c = await kdc.AcceptTcpClientAsync(); _ = Task.Run(() => Ticket(c, server)); } });
    var site = new TcpListener(IPAddress.Any, 8090); site.Start(); Say("listens"); while (true) { var c = await site.AcceptTcpClientAsync(); _ = Task.Run(() => Guest(c)); }
  }
  static bool All(Stream s, byte[] b) { for (int at = 0, k; at < b.Length; at += k) if ((k = s.Read(b, at, b.Length - at)) <= 0) return false; return true; }
  // The listener of the package never answered Windows.
  static async Task Ticket(TcpClient c, KdcServer kdc) {
    try { using (c) { var s = c.GetStream(); while (true) { var n = new byte[4]; if (!All(s, n)) return; var m = new byte[n[0] << 24 | n[1] << 16 | n[2] << 8 | n[3]]; if (!All(s, m)) return; 
      // Windows asks without any more first, and the package trips over that.
      if (m.Length > 0 && m[0] == 0x6A) { var q = KrbAsReq.DecodeApplication(m); if (q.PaData == null) { q.PaData = new KrbPaData[0]; m = q.EncodeApplication().ToArray(); } }
      var r = (await kdc.ProcessMessage(m)).ToArray(); var why = ""; try { var e = KrbError.DecodeApplication(r); why = ", " + e.ErrorCode + ": " + e.EText; } catch { } Say("KDC: " + m.Length + " bytes, answers " + r.Length + (why.Length > 1200 ? why.Substring(0, 1200) : why)); if (why != "") Say("asked: " + Convert.ToBase64String(m)); var o = new byte[r.Length + 4]; o[0] = (byte)(r.Length >> 24); o[1] = (byte)(r.Length >> 16); o[2] = (byte)(r.Length >> 8); o[3] = (byte)r.Length; r.CopyTo(o, 4); s.Write(o, 0, o.Length); } } }
    catch (Exception e) { Say("KDC broken: " + e); }
  }
  static string Field(string head, string name) { foreach (var l in head.Split("\r\n")) if (l.StartsWith(name + ": ", StringComparison.OrdinalIgnoreCase)) return l.Substring(name.Length + 2); return ""; }
  static async Task Guest(TcpClient c) {
    var from = ((IPEndPoint)c.Client.RemoteEndPoint).Port;
    try { using (c) { var s = c.GetStream(); while (true) {
      var b = new StringBuilder(); int x; while ((x = s.ReadByte()) >= 0) { b.Append((char)x); if (b.Length > 3 && b[b.Length - 1] == '\n' && b[b.Length - 2] == '\r' && b[b.Length - 3] == '\n') break; } var head = b.ToString(); if (x < 0) return;
      var size = Field(head, "Content-Length") == "" ? 0 : int.Parse(Field(head, "Content-Length")); var d = new byte[65536]; for (var left = size; left > 0;) { var k = s.Read(d, 0, Math.Min(left, d.Length)); if (k <= 0) return; left -= k; }
      string who = null, word = "", said = Field(head, "Authorization"), why = said == "" ? "nothing said" : "said " + said.Substring(0, Math.Min(24, said.Length));
      if (said.StartsWith("Negotiate ")) try {
        var t = Convert.FromBase64String(said.Substring(10)); if (Encoding.Latin1.GetString(t).Contains("NTLMSSP")) why = "said NTLM";
        else { var i = (KerberosIdentity)await new KerberosAuthenticator(new KeyTable(Key(SITE, EncryptionType.AES256_CTS_HMAC_SHA1_96), Key(SITE, EncryptionType.AES128_CTS_HMAC_SHA1_96))).Authenticate(t); who = i.Name + " by a ticket"; if (!string.IsNullOrEmpty(i.ApRep)) word = " " + i.ApRep; }
      } catch (Exception e) { why = e.GetType().Name + ": " + e.Message; }
      var first = head.Split("\r\n")[0]; Say("site: " + first.Substring(0, first.LastIndexOf(' ')) + " on " + from + ": " + (who == null ? "401, " + why : who) + (size > 0 ? ", " + size + " bytes" : ""));
      var o = Encoding.UTF8.GetBytes("<!doctype html><title>" + (who ?? "Who are you?") + "</title><h1>" + (who ?? "Who are you?") + "</h1><form method=post action=/up><input name=a value=b><button autofocus>Send</button></form>");
      var h = Encoding.ASCII.GetBytes("HTTP/1.1 " + (who == null ? "401 Who" : "200 OK") + "\r\nWWW-Authenticate: Negotiate" + word + "\r\nContent-Type: text/html\r\nCache-Control: no-store\r\nContent-Length: " + o.Length + "\r\n\r\n"); s.Write(h, 0, h.Length); s.Write(o, 0, o.Length);
    } } } catch (Exception e) { Say(from + " broken: " + e.Message); }
  }
}
