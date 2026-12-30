// The server of probe-hiccup: HTTP/2 or HTTP/1.1 with TLS on this computer, with an issuer of its own that it writes to ca.crt. It never gives a connection up by itself,
// as Linux doesn't for a quarter of an hour. server.exe PORT h2|h1
package main

import (
	"context"
	"crypto/ecdsa"
	"crypto/elliptic"
	"crypto/rand"
	"crypto/tls"
	"crypto/x509"
	"crypto/x509/pkix"
	"encoding/pem"
	"fmt"
	"io"
	"math/big"
	"net"
	"net/http"
	"os"
	"strconv"
	"syscall"
	"time"
)

const mib = 1 << 20

// Five MiB a second, both ways.
const beat = 200 * time.Millisecond

func must[T any](x T, err error) T {
	if err != nil {
		panic(err)
	}
	return x
}

func certificate() tls.Certificate {
	now := time.Now()
	key := must(ecdsa.GenerateKey(elliptic.P256(), rand.Reader))
	ca := &x509.Certificate{SerialNumber: big.NewInt(1), Subject: pkix.Name{CommonName: "Hiccup"}, NotBefore: now.Add(-time.Hour), NotAfter: now.Add(720 * time.Hour), IsCA: true, BasicConstraintsValid: true, KeyUsage: x509.KeyUsageCertSign | x509.KeyUsageCRLSign}
	root := must(x509.CreateCertificate(rand.Reader, ca, ca, &key.PublicKey, key))
	own := must(ecdsa.GenerateKey(elliptic.P256(), rand.Reader))
	leaf := &x509.Certificate{SerialNumber: big.NewInt(2), Subject: pkix.Name{CommonName: "localhost"}, NotBefore: now.Add(-time.Hour), NotAfter: now.Add(720 * time.Hour), KeyUsage: x509.KeyUsageDigitalSignature, ExtKeyUsage: []x509.ExtKeyUsage{x509.ExtKeyUsageServerAuth}, DNSNames: []string{"localhost"}}
	der := must(x509.CreateCertificate(rand.Reader, leaf, must(x509.ParseCertificate(root)), &own.PublicKey, key))
	if err := os.WriteFile("ca.crt", pem.EncodeToMemory(&pem.Block{Type: "CERTIFICATE", Bytes: root}), 0o644); err != nil {
		panic(err)
	}
	return tls.Certificate{Certificate: [][]byte{der, root}, PrivateKey: own}
}

const page = `<!doctype html><meta charset=utf-8><title>hiccup</title><p>Here<script>
var said = {}, got = {}, since = t => ((performance.now() - t) / 1000).toFixed(1) + ' s'
async function answer(mb) { const t = performance.now(); said.answer = ''; got.answer = 0
  try { const r = await fetch('/answer?mb=' + mb + '&' + Math.random(), { cache: 'no-store' }), b = r.body.getReader(); for (;;) { const { done, value } = await b.read(); if (done) break; got.answer += value.length }
    said.answer = (got.answer == mb * 1048576 ? 'all there' : 'ONLY ' + got.answer) + ' after ' + since(t) } catch (e) { said.answer = 'BROKEN after ' + since(t) + ' with ' + (got.answer / 1048576).toFixed(1) + ' MiB: ' + e } }
async function small() { const t = performance.now(); said.small = ''
  try { said.small = (await (await fetch('/small?' + Math.random(), { cache: 'no-store' })).text()) + ' after ' + since(t) } catch (e) { said.small = 'BROKEN after ' + since(t) + ': ' + e } }
async function upload(mb) { const t = performance.now(); said.upload = ''
  try { said.upload = (await (await fetch('/up?' + Math.random(), { method: 'POST', body: new Blob([new Uint8Array(mb * 1048576)]) })).text()) + ' after ' + since(t) } catch (e) { said.upload = 'BROKEN after ' + since(t) + ': ' + e } }
</script>`

func main() {
	http.HandleFunc("/page", func(w http.ResponseWriter, r *http.Request) {
		w.Header().Set("Content-Type", "text/html")
		w.Header().Set("Cache-Control", "no-store")
		io.WriteString(w, page)
	})
	http.HandleFunc("/small", func(w http.ResponseWriter, r *http.Request) { io.WriteString(w, "all there") })
	http.HandleFunc("/answer", func(w http.ResponseWriter, r *http.Request) {
		mb := must(strconv.Atoi(r.URL.Query().Get("mb")))
		w.Header().Set("Content-Length", strconv.Itoa(mb*mib))
		for i := 0; i < mb; i++ {
			if _, err := w.Write(make([]byte, mib)); err != nil {
				fmt.Println("  an answer broke off at", i, "MiB:", err)
				return
			}
			w.(http.Flusher).Flush()
			time.Sleep(beat)
		}
	})
	http.HandleFunc("/up", func(w http.ResponseWriter, r *http.Request) {
		n, b := 0, make([]byte, mib)
		for {
			k, err := io.ReadFull(r.Body, b)
			n += k
			if err == io.EOF || err == io.ErrUnexpectedEOF && n%mib == 0 {
				break
			}
			if err != nil {
				fmt.Println("  an upload broke off at", n/mib, "MiB:", err)
				return
			}
			time.Sleep(beat)
		}
		fmt.Fprintf(w, "%d MiB there", n/mib)
	})
	log := http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		fmt.Println(time.Now().Format("15:04:05.0"), r.Proto, r.Method, r.URL.Path, "from", r.RemoteAddr)
		http.DefaultServeMux.ServeHTTP(w, r)
	})
	s := &http.Server{Addr: "127.0.0.1:" + os.Args[1], Handler: log, TLSConfig: &tls.Config{Certificates: []tls.Certificate{certificate()}},
		ConnContext: func(ctx context.Context, c net.Conn) context.Context {
			raw := must(c.(*tls.Conn).NetConn().(*net.TCPConn).SyscallConn())
			raw.Control(func(fd uintptr) { syscall.SetsockoptInt(syscall.Handle(fd), syscall.IPPROTO_TCP, 5, -1) })
			return ctx
		}}
	if os.Args[2] == "h1" {
		s.TLSNextProto = map[string]func(*http.Server, *tls.Conn, http.Handler){}
	}
	fmt.Println(s.ListenAndServeTLS("", ""))
}
