// serve300.js LOG: a page of 300 small files that may be kept for a day, and what it says of itself with the time in front.
const http = require('http'), fs = require('fs'), log = process.argv[2], kinds = ['css', 'js', 'svg']
const many = Number(process.env.MANY || 300), fill = 'x'.repeat(8000)
const page = `<!doctype html><meta charset=utf-8><title>Many</title>${Array.from({ length: many }, (_, i) => [`<link rel=stylesheet href="/f/${i}.css">`, `<script src="/f/${i}.js"></script>`, `<img src="/f/${i}.svg" width=8 height=8>`][i % 3]).join('')}<h1>Many</h1>
<script>onload = () => setTimeout(() => { const n = performance.getEntriesByType('navigation')[0], all = performance.getEntriesByType('resource'); document.title = 'Loaded'
fetch('/said', { method: 'POST', body: JSON.stringify({ page: Math.round(n.loadEventStart), files: all.length, kept: all.filter(x => !x.transferSize).length, last: Math.round(Math.max(...all.map(x => x.responseEnd))) }) }) })</script>`
http.createServer((q, a) => {
  if (q.method === 'POST') { let s = ''; q.on('data', d => s += d); q.on('end', () => { fs.appendFileSync(log, `${Date.now()} ${s}\n`); a.writeHead(204); a.end() }); return }
  const m = /^\/f\/(\d+)\.(css|js|svg)/.exec(q.url)
  if (!m) { a.writeHead(200, { 'content-type': 'text/html' }); return a.end(page) }
  const body = { css: `.a${m[1]}{color:red}/*${fill}*/`, js: `window.n=(window.n||0)+1/*${fill}*/`, svg: `<svg xmlns="http://www.w3.org/2000/svg" width="8" height="8"><rect width="8" height="8" fill="green"/><!--${fill}--></svg>` }[m[2]]
  a.writeHead(200, { 'content-type': { css: 'text/css', js: 'text/javascript', svg: 'image/svg+xml' }[m[2]], 'cache-control': 'max-age=86400', 'content-length': body.length }); a.end(body)
}).listen(8766, '127.0.0.1')
