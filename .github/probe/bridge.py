# For a throwaway machine only. Loopback only. No system changes. Never forward beyond this fixture.
import asyncio as a, base64, os, socket, ssl, sys, tempfile, subprocess
from pathlib import Path
assert __debug__ and sys.version_info>=(3,10) and len(sys.argv)==3
exe=Path(sys.argv[1]).resolve();mode=sys.argv[2];assert exe.is_file()
assert mode in ('basic','portable','make','before','after')
if sys.platform=='linux':assert os.getuid()==60932 and Path.cwd()==Path('/tmp/home') and {n for i,n in socket.if_nameindex()}=={'lo'}
def certs():
    def generate(*args):subprocess.run(['openssl',*args],check=True,capture_output=True,timeout=12)
    for who,san in [('proxy','DNS:proxy.test,IP:127.0.0.1'),('site','DNS:site.test,DNS:next.test')]:
        ca=who+'.pem';key=who+'.key';crt=who+'.crt'
        Path('req.cnf').write_text('[req]\nprompt=no\ndistinguished_name=name\n[name]\nCN='+who+'.test\n[ca]\nbasicConstraints=critical,CA:TRUE\nkeyUsage=critical,keyCertSign\n[leaf]\nsubjectAltName='+san+'\nbasicConstraints=critical,CA:FALSE\nextendedKeyUsage=serverAuth\nkeyUsage=digitalSignature\n',encoding='ascii')
        create=['req','-config','req.cnf','-new','-newkey','ec','-pkeyopt','ec_paramgen_curve:prime256v1','-nodes']
        generate(*create,'-x509','-days','1','-keyout','ca.key','-out',ca,'-subj','/CN='+who+' lab','-extensions','ca')
        generate(*create,'-keyout',key,'-out','leaf.req')
        generate('x509','-req','-in','leaf.req','-extfile','req.cnf','-extensions','leaf','-CA',ca,'-CAkey','ca.key','-set_serial','4','-days','1','-out',crt)
        for f in ('ca.key','leaf.req','req.cnf'):Path(f).unlink()
    Path('ca.pem').write_bytes(Path('proxy.pem').read_bytes()+Path('site.pem').read_bytes())
if mode=='make':
    assert not list(Path.cwd().iterdir());certs();print('Made one-day test leaves and two roots (proxy.pem and site.pem).');sys.exit(0)
if mode=='portable':
    tmp=tempfile.TemporaryDirectory();old=os.getcwd();os.chdir(tmp.name);certs()
assert all(Path(f).is_file() for f in ('proxy.pem','site.pem','proxy.key','proxy.crt','site.key','site.crt','ca.pem'))
name='proxy.test' if mode=='basic' else '127.0.0.1'
secret=b'ElmWren:Pale42@ink'; token=base64.b64encode(secret)
markers=[token,*secret.split(b':'),b'Pale42%40ink']
assert all(k not in os.environ for k in ('HTTPS_PROXY','https_proxy','http_proxy','HTTP_PROXY','ALL_PROXY','all_proxy'))
def clean(data):return not any(m.lower() in data.lower() for m in markers)
def context(who,version,heard):
    cfg=ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
    cfg.minimum_version=cfg.maximum_version=ssl.TLSVersion.TLSv1_3 if version==13 else ssl.TLSVersion.TLSv1_2
    cfg.load_cert_chain(who+'.crt',who+'.key');cfg.set_alpn_protocols(['http/1.1'])
    cfg.set_servername_callback(lambda sock,host,sslctx:heard.append(host))
    return cfg
async def copy(r,w):
    while part:=await r.read(139):w.write(part);await w.drain()
async def respond(w,body):
    w.write(b'HTTP/1.1 200 OK\r\nCache-Control: no-store\r\nContent-Type: text/html\r\nContent-Length: '+str(len(body)).encode()+b'\r\n\r\n'+body);await w.drain()
async def case(tag,outer=13,inner=13,login=True,roots='ca',proxy=name,site='site.test',scheme='https',challenge='',broken=False,redirect=False):
    errors=[];sni=[];names=[];connections=[];gets=[];forward=[];reject=[]
    tasks=set()
    async def origin(r,w):
        tasks.add(a.current_task())
        try:
            assert w.get_extra_info('ssl_object').selected_alpn_protocol()=='http/1.1'
            while True:
                request=await r.readuntil(b'\r\n\r\n')
                assert clean(request) and b'proxy-authorization' not in request.lower() and b'\r\nauthorization:' not in request.lower()
                path=request.split()[1]
                if path in [b'/start',b'/end']:
                    assert request.startswith(b'GET /');gets.append(path)
                if path==b'/start' and redirect:
                    w.write(b'HTTP/1.1 302 Found\r\nLocation: https://next.test/end\r\nContent-Length: 0\r\n\r\n');await w.drain()
                else:await respond(w,b'<title>Open</title><h1>Orchard</h1>')
        except (a.IncompleteReadError,ConnectionError):pass
        except Exception as e:errors.append(('origin',type(e).__name__))
        finally:w.transport.abort();tasks.discard(a.current_task())
    async def tunnel(r,w):
        tasks.add(a.current_task());peer=None
        try:
            assert w.get_extra_info('ssl_object').selected_alpn_protocol()=='http/1.1'
            request=await r.readuntil(b'\r\n\r\n');first=request.split(b'\r\n',1)[0]
            auth=[h for h in request.split(b'\r\n') if h.lower().startswith(b'proxy-authorization:')]
            assert auth==([b'Proxy-Authorization: Basic '+token] if login else [])
            assert clean(request.replace(token,b''))
            if first.startswith(b'GET http://site.test/'):
                forward.append(True)
            elif first not in [b'CONNECT '+host+b':443 HTTP/1.1' for host in (b'site.test',b'wrong.test',b'next.test')]:
                reject.append(True);return
            else:connections.append(first.split()[1])
            if challenge:
                w.write(b'HTTP/1.1 407 '+secret+b'\r\nProxy-Authenticate: '+challenge.encode()+b' realm="'+secret+b'"\r\nContent-Length: 0\r\n\r\n');await w.drain();await a.sleep(.08);return
            if first.startswith(b'GET '):
                await respond(w,b'<title>Open</title><h1>Orchard</h1>');await a.sleep(.08);return
            for chunk in (b'HTTP/',b'1.1 200 OK\r\n\r\n'):
                w.write(chunk);await w.drain();await a.sleep(.003)
            if broken:return
            inp,peer=await a.open_connection('127.0.0.1',sport)
            pair=[a.create_task(copy(r,peer)),a.create_task(copy(inp,w))]
            _,pending=await a.wait(pair,return_when=a.FIRST_COMPLETED)
            for p in pending:p.cancel()
            await a.gather(*pair,return_exceptions=True)
        except (a.IncompleteReadError,ConnectionError):pass
        except Exception as e:errors.append(('proxy',type(e).__name__))
        finally:
            if peer:peer.transport.abort()
            w.transport.abort();tasks.discard(a.current_task())
    origin_srv=await a.start_server(origin,'127.0.0.1',0,ssl=context('site',inner,names));sport=origin_srv.sockets[0].getsockname()[1]
    proxy_srv=await a.start_server(tunnel,'127.0.0.1',0,ssl=context('proxy',outer,sni));port=proxy_srv.sockets[0].getsockname()[1]
    async with proxy_srv,origin_srv:
        gate='https://'+('ElmWren:Pale42%40ink@' if login else '')+proxy+':'+str(port)
        env=dict(os.environ,SSL_CERT_FILE=str(Path(roots+'.pem').resolve()),https_proxy=gate,http_proxy=gate,no_proxy='')
        if mode in ('before','after'):env.pop('SSL_CERT_FILE',None)
        p=await a.create_subprocess_exec(str(exe),'--once','open',scheme+'://'+site+'/start','then','network',env=env,stdout=a.subprocess.PIPE,stderr=a.subprocess.STDOUT)
        try:out=await a.wait_for(p.communicate(),13)
        except a.TimeoutError:
            p.kill();await p.wait();raise
        await a.sleep(.13)
    for t in list(tasks):t.cancel()
    if tasks:await a.gather(*tasks,return_exceptions=True)
    data=out[0];assert clean(data) and b'proxy-authorization:' not in data.lower(), 'credential in output'
    print(tag,p.returncode,'proxySNI',sni,'CONNECTs',len(connections),'siteSNI',names,'GETs',len(gets),'HTTP',len(forward),'rejected',len(reject),'errors',errors)
    assert sni and not errors
    if proxy!=name or roots=='site':
        assert not connections and not forward and not names and not gets
        assert ('https://'+proxy+':'+str(port)).encode() in data and b'proxy certificate' in data and b'Orchard' not in data, data[:350]
    elif roots=='proxy' or site!='site.test':
        assert connections and names and not gets and b'proxy certificate' not in data and b'certificate' in data, data[:350]
    elif challenge:
        assert (connections if scheme=='https' else forward) and not names and not gets
        assert (b'name and a password' if challenge=='Basic' else b'way of signing in') in data, data[:350]
    elif broken:
        assert 1<=len(connections)<=2 and not names and not gets and b'proxy certificate' not in data and b'Orchard' not in data,data[:350]
    else:
        if scheme=='http':assert forward and not connections and not names and not gets
        else:assert connections and names and gets==([b'/start',b'/end'] if redirect else [b'/start']),data[:350]
        assert p.returncode==0 and (b'200' in data or b'Orchard' in data),data[:350]
async def go():
    if mode=='before':
        await case('no-trust',roots='site');print('PASS: proxy not trusted');return
    await case('anonymous',login=False)
    await case('both',redirect=True)
    await case('plain',scheme='http')
    await case('old-proxy',outer=12)
    await case('old-site',inner=12)
    await case('both-old',outer=12,inner=12)
    await case('wrong-proxy',proxy='wrong-proxy.test' if mode=='basic' else 'localhost')
    await case('wrong-site',site='wrong.test')
    if mode!='after':
        await case('untrusted-proxy',roots='site')
        await case('untrusted-site',roots='proxy')
    await case('407',login=False,challenge='Basic')
    await case('407-plain',login=False,challenge='Basic',scheme='http')
    await case('other',login=False,challenge='Negotiate')
    await case('other-plain',login=False,challenge='Negotiate',scheme='http')
    await case('broken-tunnel',broken=True)
    print('PASS 13 cases' if mode=='after' else 'PASS 15 cases')
try:a.run(go())
finally:
    if mode=='portable':os.chdir(old);tmp.cleanup()
