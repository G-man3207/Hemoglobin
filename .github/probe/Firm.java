// A company with Kerberos: the realm CORP.TEST with anna in it, whose password is in the arguments, and a website that takes tickets, on port 8090.
import com.sun.net.httpserver.*; import java.io.*; import java.net.*; import java.nio.file.*; import java.util.*; import java.util.concurrent.*; import javax.security.auth.*; import javax.security.auth.login.*;
import org.apache.kerby.kerberos.kerb.server.*; import org.ietf.jgss.*;
public class Firm {
  static synchronized void say(String s) { try { Files.writeString(Path.of("out", "firm.txt"), s + "\n", StandardOpenOption.CREATE, StandardOpenOption.APPEND); } catch (IOException e) { } }
  public static void main(String[] a) throws Exception {
    File home = new File("kdc"); home.mkdirs(); SimpleKdcServer kdc = new SimpleKdcServer(); kdc.setWorkDir(home); kdc.setKdcRealm("CORP.TEST"); kdc.setKdcHost("127.0.0.1"); kdc.setKdcTcpPort(88); kdc.setAllowUdp(false);
    // Windows doesn't get along with the way in which this one asks for more before it gives a ticket.
    kdc.getKdcConfig().setBoolean(KdcConfigKey.PREAUTH_REQUIRED, false); kdc.init(); kdc.start();
    kdc.createPrincipal("anna", a[0]); File keys = new File(home, "http.keytab"); kdc.createPrincipal("HTTP/krb.corp.test"); kdc.exportPrincipal("HTTP/krb.corp.test", keys);
    System.setProperty("java.security.krb5.conf", new File(home, "krb5.conf").getAbsolutePath()); System.setProperty("javax.security.auth.useSubjectCredsOnly", "true");
    Map<String, String> how = Map.of("useKeyTab", "true", "keyTab", keys.getAbsolutePath(), "principal", "HTTP/krb.corp.test@CORP.TEST", "storeKey", "true", "isInitiator", "false", "doNotPrompt", "true");
    LoginContext login = new LoginContext("site", new Subject(), null, new Configuration() { public AppConfigurationEntry[] getAppConfigurationEntry(String n) { return new AppConfigurationEntry[] { new AppConfigurationEntry("com.sun.security.auth.module.Krb5LoginModule", AppConfigurationEntry.LoginModuleControlFlag.REQUIRED, how) }; } });
    login.login(); Subject me = login.getSubject();
    HttpServer s = HttpServer.create(new InetSocketAddress(8090), 0); s.setExecutor(Executors.newCachedThreadPool());
    s.createContext("/", x -> {
      String said = x.getRequestHeaders().getFirst("Authorization"), who = null, word = "", why = said == null ? "nothing said" : "said " + said.substring(0, Math.min(24, said.length())); int size = x.getRequestBody().readAllBytes().length;
      if (said != null && said.startsWith("Negotiate ")) try {
        byte[] in = Base64.getDecoder().decode(said.substring(10)); if (new String(in, "ISO-8859-1").contains("NTLMSSP")) why = "said NTLM";
        else { GSSContext c = Subject.callAs(me, () -> GSSManager.getInstance().createContext((GSSCredential) null)); byte[] out = Subject.callAs(me, () -> c.acceptSecContext(in, 0, in.length)); if (out != null) word = " " + Base64.getEncoder().encodeToString(out); if (c.isEstablished()) who = c.getSrcName() + " by a ticket"; }
      } catch (Exception e) { why = "" + (e.getCause() == null ? e : e.getCause()); }
      say(x.getRequestMethod() + " " + x.getRequestURI() + " on " + x.getRemoteAddress().getPort() + ": " + (who == null ? "401, " + why : who) + (size > 0 ? ", " + size + " bytes" : ""));
      x.getResponseHeaders().add("WWW-Authenticate", "Negotiate" + word); x.getResponseHeaders().add("Content-Type", "text/html"); x.getResponseHeaders().add("Cache-Control", "no-store");
      byte[] o = ("<!doctype html><title>" + (who == null ? "Who are you?" : who) + "</title><h1>" + (who == null ? "Who are you?" : who) + "</h1><form method=post action=/up><input name=a value=b><button autofocus>Send</button></form>").getBytes(); x.sendResponseHeaders(who == null ? 401 : 200, o.length); x.getResponseBody().write(o); x.close();
    });
    s.start(); say("listens");
  }
}
